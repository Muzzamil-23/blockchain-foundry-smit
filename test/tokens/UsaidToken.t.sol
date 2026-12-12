// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {UsaidToken} from "../../src/tokens/UsaidToken.sol";

contract UsaidTokenTest is Test {
    UsaidToken private token;
    address private owner;
    address private user;

    function setUp() external {
        owner = address(this);
        user = address(0x123);
        token = new UsaidToken(1_000 ether);
    }

    function testInitialSupply() external view {
        assertEq(token.balanceOf(owner), 1_000 ether);
    }

    function testOwnerCanMint() external {
        token.mint(user, 100 ether);
        assertEq(token.balanceOf(user), 100 ether);
    }

    function testUnauthorizedMintReverts() external {
        vm.prank(user);
        vm.expectRevert();
        token.mint(user, 1 ether);
    }

    function testBurn() external {
        token.burn(100 ether);
        assertEq(token.balanceOf(owner), 900 ether);
    }
}
