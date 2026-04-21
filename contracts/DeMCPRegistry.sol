// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract DeMCPRegistry {
    
    struct MCPServer {
        address providerWallet;
        string endpointURL;     // e.g., "https://weather-mcp.network"
        string toolSchema;      // e.g., "get_weather, get_forecast"
        uint256 pricePerCall;   // Cost in ERC-20 tokens
        uint256 totalTasksCompleted;
        bool isActive;
    }

    // Maps a unique Server ID to the MCPServer details
    mapping(uint256 => MCPServer) public servers;
    uint256 public serverCount;

    event ServerRegistered(uint256 indexed serverId, address indexed provider, string toolSchema, uint256 price);
    event ServerUpdated(uint256 indexed serverId, uint256 newPrice, bool isActive);

    // 1. Provider registers their MCP Server on the blockchain
    function registerServer(string memory _endpointURL, string memory _toolSchema, uint256 _pricePerCall) public returns (uint256) {
        serverCount++;
        servers[serverCount] = MCPServer({
            providerWallet: msg.sender,
            endpointURL: _endpointURL,
            toolSchema: _toolSchema,
            pricePerCall: _pricePerCall,
            totalTasksCompleted: 0,
            isActive: true
        });

        emit ServerRegistered(serverCount, msg.sender, _toolSchema, _pricePerCall);
        return serverCount;
    }

    // 2. AI Agents call this function to discover services
    function getServerDetails(uint256 _serverId) public view returns (string memory, string memory, uint256, bool) {
        MCPServer memory s = servers[_serverId];
        return (s.endpointURL, s.toolSchema, s.pricePerCall, s.isActive);
    }

    // 3. Called by Escrow contract to increase reputation after a successful AI job
    function recordSuccessfulTask(uint256 _serverId) public {
        // In production, add access control so only the Escrow contract can call this
        servers[_serverId].totalTasksCompleted++;
    }
}
