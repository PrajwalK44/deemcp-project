// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DeMCPEscrow {
    IERC20 public paymentToken;

    struct Job {
        address requesterAgent;
        address mcpProvider;
        uint256 amountLocked;
        uint256 expirationTime;
        bool isCompleted;
    }

    mapping(uint256 => Job) public jobs;
    uint256 public jobCounter;

    event JobCreated(uint256 indexed jobId, address requester, address provider, uint256 amount);
    event JobCompleted(uint256 indexed jobId, string dataHash);
    event JobRefunded(uint256 indexed jobId);

    constructor(address _tokenAddress) {
        paymentToken = IERC20(_tokenAddress);
    }

    // 1. AI Agent locks funds in Escrow BEFORE sending the MCP HTTP request
    function lockFunds(address _mcpProvider, uint256 _amount) public returns (uint256) {
        // Transfer tokens from the AI Agent's wallet to this Smart Contract
        require(paymentToken.transferFrom(msg.sender, address(this), _amount), "Payment failed");

        jobCounter++;
        jobs[jobCounter] = Job({
            requesterAgent: msg.sender,
            mcpProvider: _mcpProvider,
            amountLocked: _amount,
            expirationTime: block.timestamp + 5 minutes, // Provider has 5 mins to respond
            isCompleted: false
        });

        emit JobCreated(jobCounter, msg.sender, _mcpProvider, _amount);
        return jobCounter;
    }

    // 2. The AI Agent receives the data, verifies it, and releases the funds to the Provider
    function releaseFunds(uint256 _jobId, string memory _dataHash) public {
        Job storage job = jobs[_jobId];
        require(msg.sender == job.requesterAgent, "Only requester can release funds");
        require(!job.isCompleted, "Job already completed");

        job.isCompleted = true;
        
        // Send the locked tokens to the MCP Server Provider
        require(paymentToken.transfer(job.mcpProvider, job.amountLocked), "Transfer failed");

        emit JobCompleted(_jobId, _dataHash);
    }

    // 3. If the MCP Server crashes or gives bad data, the AI Agent reclaims its funds after timeout
    function claimRefund(uint256 _jobId) public {
        Job storage job = jobs[_jobId];
        require(msg.sender == job.requesterAgent, "Only requester can refund");
        require(!job.isCompleted, "Job already completed");
        require(block.timestamp > job.expirationTime, "Timeout not reached yet");

        job.isCompleted = true;
        
        // Return tokens to the AI Agent
        require(paymentToken.transfer(job.requesterAgent, job.amountLocked), "Refund failed");

        emit JobRefunded(_jobId);
    }
}
