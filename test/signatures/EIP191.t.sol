// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {EIP191Verifier} from "../../src/signatures/EIP191Verifier.sol";

contract EIP191Test is Test {
    EIP191Verifier private verifier;

    function setUp() external {
        verifier = new EIP191Verifier();
    }

    function testPersonalSignVerification() external view {
        uint256 privateKey = 0xA11CE;
        address signer = vm.addr(privateKey);
        string memory message = "hello foundry";
        bytes32 digest = verifier.getMessageHash(message);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(privateKey, digest);
        bytes memory signature = abi.encodePacked(r, s, v);

        assertTrue(verifier.verify(signer, message, signature));
        assertFalse(verifier.verify(address(0x123), message, signature));
    }

    function testInvalidSignatureLengthReverts() external {
        vm.expectRevert(EIP191Verifier.InvalidSignature.selector);
        verifier.recoverSigner("hello", hex"1234");
    }
}
