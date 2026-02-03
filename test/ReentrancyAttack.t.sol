// SPDX-License-Identifier: MIT

pragma solidity 0.8.30;

import {Test} from "../lib/forge-std/src/Test.sol";
import {ReentrancyAttack} from "../src/ReentrancyAttack.sol";
import {CryptoBank} from "../src/CryptoBank.sol";
import {console} from "../lib/forge-std/src/console.sol";

contract TestReentrancyAttack is Test {
    ReentrancyAttack reentrancy;
    CryptoBank bank;

    address deployerAttacker = vm.addr(1);

    function depositUsers() internal {
        vm.deal(vm.addr(2), 10 ether);
        vm.deal(vm.addr(3), 10 ether);
        vm.deal(vm.addr(4), 10 ether);
        vm.deal(vm.addr(5), 10 ether);
        vm.deal(vm.addr(6), 10 ether);
        vm.startPrank(vm.addr(2));
        bank.deposit{value: 10 ether}();
        vm.stopPrank();
        vm.startPrank(vm.addr(3));
        bank.deposit{value: 10 ether}();
        vm.stopPrank();
        vm.startPrank(vm.addr(4));
        bank.deposit{value: 10 ether}();
        vm.stopPrank();
        vm.startPrank(vm.addr(5));
        bank.deposit{value: 10 ether}();
        vm.stopPrank();
        vm.startPrank(vm.addr(6));
        bank.deposit{value: 10 ether}();
        vm.stopPrank();
    }

    function setUp() external {
        vm.deal(deployerAttacker, 100 ether);
        bank = new CryptoBank();
        vm.startPrank(deployerAttacker);
        reentrancy = new ReentrancyAttack(address(bank));
        vm.stopPrank();
    }

    function testSetUpSuccess() external view {
        assert(address(reentrancy) != address(0));
        assert(address(bank) != address(0));
    }

    function testdepositBankVulnerable() external {
        depositUsers();
        assert(address(bank).balance == 50 ether);

        vm.startPrank(deployerAttacker);
        reentrancy.depositBankVulnerable{value: 1 ether}(false);
        assert(address(bank).balance == 51 ether);

        vm.stopPrank();
    }

    function testAttack() external {
        depositUsers();
        assert(address(bank).balance == 50 ether);

        vm.startPrank(deployerAttacker);
        reentrancy.depositBankVulnerable{value: 1 ether}(false);
        assert(address(bank).balance == 51 ether);

        uint256 _bankFundsBeforeAttack = address(bank).balance;
        uint256 _deployerFundsBeforeAttack = deployerAttacker.balance;
        assert(_deployerFundsBeforeAttack == 99 ether);

        reentrancy.depositBankVulnerable{value: 1 ether}(true);
        reentrancy.withdrawContract();

        uint256 _bankFundsAfterAttack = address(bank).balance;
        uint256 _deployerFundsAfterAttack = deployerAttacker.balance;
        console.log(_bankFundsAfterAttack);
        console.log(_deployerFundsAfterAttack);
        assert(_bankFundsAfterAttack == 0 ether);
        assert(_deployerFundsAfterAttack == _deployerFundsBeforeAttack + _bankFundsBeforeAttack);

        vm.stopPrank();
    }


}