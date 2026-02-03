// SPDX-License-Identifier: MIT

pragma solidity 0.8.30;

contract CryptoBank {
    mapping(address => uint256) userBalance;

    event Deposit(address indexed user, uint256 amount);
    event Withdraw(address indexed user, uint256 amount);

    constructor() {

    }

    function deposit() public payable {
        userBalance[msg.sender] += msg.value;

        emit Deposit(msg.sender, msg.value);
    }

    function withdrawVulnerable() public {
        require(userBalance[msg.sender] > 0, "Insufficient balance");
        require(address(this).balance >= 0, "Bank is REKT");

        uint256 _amountToWithdraw = userBalance[msg.sender];
        // To fix the reentrancy the assign of userBalance must be here instead after the transfer.
        // userBalance[msg.sender] = 0;
        
        (bool success, ) = msg.sender.call{value: _amountToWithdraw}("");
        require(success, "Transfer failed");

        userBalance[msg.sender] = 0;
        emit Withdraw(msg.sender, _amountToWithdraw);
    }

    function withdrawFixed() external {
        require(userBalance[msg.sender] >= 0, "Insufficient balance");
        require(address(this).balance >= 0, "Bank is REKT");

        uint256 _amountToWithdraw = userBalance[msg.sender];
        userBalance[msg.sender] = 0;

        (bool success, ) = msg.sender.call{value: _amountToWithdraw}("");
        require(success, "Transfer failed");

        emit Withdraw(msg.sender, _amountToWithdraw);
    }

}