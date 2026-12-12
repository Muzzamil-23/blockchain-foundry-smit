// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {EIP712Verifier} from "../../src/signatures/EIP712Verifier.sol";

contract EIP712Test is Test {
    EIP712Verifier private verifier;

    function setUp() external {
        verifier = new EIP712Verifier();
    }

    function testTypedDataSignatureVerification() external view {
        uint256 privateKey = 0xA11CE;
        address signer = vm.addr(privateKey);
        bytes32 transactionId = keccak256("transaction");
        address recipient = address(0x123);
        uint256 amount = 100;
        bytes32 digest = verifier.hashTypedData(transactionId, recipient, amount);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(privateKey, digest);
        bytes memory signature = abi.encodePacked(r, s, v);

        assertTrue(verifier.verify(signer, transactionId, recipient, amount, signature));
        assertFalse(verifier.verify(address(0x456), transactionId, recipient, amount, signature));
    }

    function testDomainSeparatorIsNotZero() external view {
        assertTrue(verifier.domainSeparator() != bytes32(0));
    }

    function testDomainSeparatorUsesMuzzamilDomain() external view {
        bytes32 domainTypeHash =
            keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");
        bytes32 expectedDomainSeparator = keccak256(
            abi.encode(
                domainTypeHash,
                keccak256(bytes("MuzzamilTypedData")),
                keccak256(bytes("1")),
                block.chainid,
                address(verifier)
            )
        );

        assertEq(verifier.domainSeparator(), expectedDomainSeparator);
    }
}
