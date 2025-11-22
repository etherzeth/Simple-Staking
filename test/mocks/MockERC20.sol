// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

contract MockERC20 {
    /* ========== STATE VARIABLES ========== */
    string public name = "MockERC20";
    string public symbol = "MOCK";
    uint8 public decimals = 18;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    /* ========== EVENT ========== */
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    /* ========== INTERNAL MINT FUNCTION ========== */
    function _mint(address to, uint256 amount) internal {
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    /* ========== CONSTRUCTOR ========== */
    constructor() {
        _mint(msg.sender, 1000 ether);
    }

    /* ========== PUBLIC MINT (for testing) ========== */
    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }

    /* ========== APPROVE ========== */
    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    /* ========== TRANSFER ========== */
    function transfer(address to, uint256 amount) external returns (bool) {
        require(balanceOf[msg.sender] >= amount, "Insufficient balance");
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }

    /* ========== TRANSFER FROM ========== */
    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        require(balanceOf[from] >= amount, "Insufficient balance");
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
        return true;
    }
}
