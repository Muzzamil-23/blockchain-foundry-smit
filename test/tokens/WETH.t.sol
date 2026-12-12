// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {WETH} from "../../src/tokens/WETH.sol";

contract WETHTest is Test {
    WETH private weth;
    address private user;

    function setUp() external {
        weth = new WETH();
        user = address(0x123);
    }

    function testDepositAndWithdraw() external {
        vm.deal(user, 2 ether);
        vm.prank(user);
        weth.deposit{value: 1 ether}();
        assertEq(weth.balanceOf(user), 1 ether);

        vm.prank(user);
        weth.withdraw(1 ether);
        assertEq(weth.balanceOf(user), 0);
        assertEq(user.balance, 2 ether);
    }

    function testReceiveDepositsETH() external {
        vm.deal(user, 1 ether);
        vm.prank(user);
        (bool success,) = address(weth).call{value: 0.5 ether}("");
        assertTrue(success);
        assertEq(weth.balanceOf(user), 0.5 ether);
    }

    function testInsufficientWETHReverts() external {
        vm.expectRevert(WETH.InsufficientWETH.selector);
        weth.withdraw(1 ether);
    }
}
