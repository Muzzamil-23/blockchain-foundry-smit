// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {Bank} from "../../src/evm/Bank.sol";

contract ReentrantBank {
    Bank public bank;

    constructor(Bank bank_) {
        bank = bank_;
    }

    function attack() external payable {
        bank.deposit{value: msg.value}();
        bank.withdraw(msg.value);
    }

    receive() external payable {
        bank.withdraw(1 ether);
    }
}

contract BankTest is Test {
    Bank private bank;
    address private user;

    function setUp() external {
        bank = new Bank();
        user = address(0x123);
    }

    function testDepositAndWithdraw() external {
        vm.deal(user, 2 ether);
        vm.prank(user);
        bank.deposit{value: 1 ether}();
        assertEq(bank.balances(user), 1 ether);

        vm.prank(user);
        bank.withdraw(0.5 ether);
        assertEq(bank.balances(user), 0.5 ether);
        assertEq(user.balance, 1.5 ether);
    }

    function testZeroDepositReverts() external {
        vm.expectRevert(Bank.DepositRequired.selector);
        bank.deposit();
    }

    function testInsufficientBalanceReverts() external {
        vm.expectRevert(Bank.InsufficientBalance.selector);
        bank.withdraw(1 ether);
    }

    function testReentrancyProtection() external {
        ReentrantBank attacker = new ReentrantBank(bank);
        vm.deal(address(attacker), 1 ether);
        vm.expectRevert(Bank.TransferFailed.selector);
        attacker.attack{value: 1 ether}();
    }
}
