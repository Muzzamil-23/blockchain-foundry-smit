// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/basics/FundMe.sol";

contract FundMeTest is Test {
    FundMe private fundMe;
    address private owner;
    address private user;

    receive() external payable {}

    function setUp() external {
        owner = address(this);
        user = address(0x123);
        fundMe = new FundMe(0.01 ether);
    }

    function testDepositTracksIndividualAmount() external {
        vm.deal(user, 1 ether);
        vm.prank(user);
        fundMe.deposit{value: 0.1 ether}();
        assertEq(fundMe.deposits(user), 0.1 ether);
    }

    function testDepositBelowMinimumReverts() external {
        vm.deal(user, 1 ether);
        vm.prank(user);
        vm.expectRevert(FundMe.DepositTooLow.selector);
        fundMe.deposit{value: 0.001 ether}();
    }

    function testOwnerCanWithdraw() external {
        vm.deal(user, 1 ether);
        vm.prank(user);
        fundMe.deposit{value: 0.1 ether}();
        uint256 beforeBalance = owner.balance;
        fundMe.withdraw(0.1 ether);
        assertEq(owner.balance, beforeBalance + 0.1 ether);
    }

    function testUnauthorizedWithdrawalReverts() external {
        vm.prank(user);
        vm.expectRevert();
        fundMe.withdraw(1 ether);
    }
}
