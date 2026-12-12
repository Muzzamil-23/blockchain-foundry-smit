// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {EIP3009Token} from "../../src/tokens/EIP3009Token.sol";

contract EIP3009Test is Test {
    EIP3009Token private token;
    uint256 private payerKey;
    address private payer;
    address private recipient;

    function setUp() external {
        token = new EIP3009Token();
        payerKey = 0xA11CE;
        payer = vm.addr(payerKey);
        recipient = address(0x123);
        token.mint(payer, 100 ether);
    }

    function testTokenMetadata() external view {
        assertEq(token.name(), "Muzzamil3009");
        assertEq(token.symbol(), "MU3009");
    }

    function testDomainSeparatorUsesMuzzamilDomain() external view {
        bytes32 domainTypeHash =
            keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");
        bytes32 expectedDomainSeparator = keccak256(
            abi.encode(
                domainTypeHash, keccak256(bytes("Muzzamil3009")), keccak256(bytes("1")), block.chainid, address(token)
            )
        );

        assertEq(token.domainSeparator(), expectedDomainSeparator);
    }

    function testTransferWithAuthorization() external {
        bytes32 nonce = keccak256("nonce");
        uint256 validBefore = block.timestamp + 100;
        bytes memory signature = _signTransfer(payer, recipient, 10 ether, 0, validBefore, nonce);

        token.transferWithAuthorization(payer, recipient, 10 ether, 0, validBefore, nonce, signature);
        assertEq(token.balanceOf(recipient), 10 ether);
    }

    function testReceiveWithAuthorizationRequiresRecipient() external {
        bytes32 nonce = keccak256("nonce");
        uint256 validBefore = block.timestamp + 100;
        bytes memory signature = _signTransfer(payer, recipient, 10 ether, 0, validBefore, nonce);

        vm.prank(address(0x456));
        vm.expectRevert(EIP3009Token.InvalidRecipient.selector);
        token.receiveWithAuthorization(payer, recipient, 10 ether, 0, validBefore, nonce, signature);
    }

    function testReplayProtection() external {
        bytes32 nonce = keccak256("nonce");
        uint256 validBefore = block.timestamp + 100;
        bytes memory signature = _signTransfer(payer, recipient, 10 ether, 0, validBefore, nonce);
        token.transferWithAuthorization(payer, recipient, 10 ether, 0, validBefore, nonce, signature);

        vm.expectRevert(EIP3009Token.AuthorizationUsed.selector);
        token.transferWithAuthorization(payer, recipient, 10 ether, 0, validBefore, nonce, signature);
    }

    function testCancelAuthorization() external {
        bytes32 nonce = keccak256("nonce");
        bytes32 structHash = keccak256(abi.encode(token.CANCEL_AUTHORIZATION_TYPEHASH(), payer, nonce));
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", token.domainSeparator(), structHash));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(payerKey, digest);
        token.cancelAuthorization(payer, nonce, abi.encodePacked(r, s, v));
        assertTrue(token.authorizationState(payer, nonce));
    }

    function _signTransfer(
        address from,
        address to,
        uint256 value,
        uint256 validAfter,
        uint256 validBefore,
        bytes32 nonce
    ) private view returns (bytes memory) {
        bytes32 structHash = keccak256(
            abi.encode(token.TRANSFER_WITH_AUTHORIZATION_TYPEHASH(), from, to, value, validAfter, validBefore, nonce)
        );
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", token.domainSeparator(), structHash));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(payerKey, digest);
        return abi.encodePacked(r, s, v);
    }
}
