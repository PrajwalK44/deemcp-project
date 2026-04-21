// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockToken is ERC20 {
    constructor() ERC20("AIM Token", "AIM") {
        // Mint 1 million tokens with proper decimals
        uint256 initialSupply = 1_000_000 * 10 ** uint256(decimals());
        _mint(msg.sender, initialSupply);
    }
}