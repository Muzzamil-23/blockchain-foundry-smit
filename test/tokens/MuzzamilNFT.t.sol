// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MuzzamilNFT} from "../../src/tokens/MuzzamilNFT.sol";

contract MuzzamilNFTTest is Test {
    MuzzamilNFT private nft;
    address private owner;
    address private user;

    function setUp() external {
        owner = address(this);
        user = address(0x123);
        nft = new MuzzamilNFT("ipfs://base/");
    }

    function testTokenMetadata() external view {
        assertEq(nft.name(), "MuzzamilNFT");
        assertEq(nft.symbol(), "MNFT");
    }

    function testMintAndTokenURI() external {
        nft.mint(user, 7);
        assertEq(nft.ownerOf(7), user);
        assertEq(nft.tokenURI(7), "ipfs://base/7");
    }

    function testDuplicateTokenReverts() external {
        nft.mint(user, 7);
        vm.expectRevert();
        nft.mint(user, 7);
    }

    function testUnauthorizedMintReverts() external {
        vm.prank(user);
        vm.expectRevert();
        nft.mint(user, 1);
    }

    function testTokenURIForMissingTokenReverts() external {
        vm.expectRevert();
        nft.tokenURI(99);
    }
}
