// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";
import {UsaidUSD} from "../../src/tokens/UsaidUSD.sol";

contract UsaidUSDTest is Test {
    UsaidUSD private token;
    address private owner;
    address private user;

    function setUp() external {
        owner = address(this);
        user = address(0x123);
        token = new UsaidUSD(100 ether);
    }

    function testMintBurnAndPause() external {
        token.mint(user, 50 ether);
        assertEq(token.balanceOf(user), 50 ether);

        vm.prank(user);
        token.burn(10 ether);
        assertEq(token.balanceOf(user), 40 ether);

        token.pause();
        vm.prank(user);
        vm.expectRevert(Pausable.EnforcedPause.selector);
        token.transfer(address(0x456), 1 ether);

        token.unpause();
        vm.prank(user);
        token.transfer(address(0x456), 1 ether);
    }

    function testUnauthorizedMintReverts() external {
        vm.prank(user);
        vm.expectRevert();
        token.mint(user, 1 ether);
    }
}
