// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC20 {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
}

contract RouterBridgeExample {
    address public admin;
    IERC20 public token;

    event TokensLocked(address indexed user, uint256 amount, string targetChain, address targetAddress);
    event TokensReleased(address indexed user, uint256 amount);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Not admin");
        _;
    }

    constructor(address _token) {
        admin = msg.sender;
        token = IERC20(_token);
    }

    // User locks tokens to bridge to another chain
    function lockTokens(uint256 amount, string calldata targetChain, address targetAddress) external {
        require(token.transferFrom(msg.sender, address(this), amount), "Transfer failed");
        emit TokensLocked(msg.sender, amount, targetChain, targetAddress);
    }

    // Admin releases tokens to user (after verifying off-chain proof)
    function releaseTokens(address user, uint256 amount) external onlyAdmin {
        require(token.transfer(user, amount), "Transfer failed");
        emit TokensReleased(user, amount);
    }
}