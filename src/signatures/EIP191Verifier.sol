// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";

contract EIP191Verifier {
    error InvalidSignature();

    uint256 private constant SECP256K1_HALF_N = 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF5D576E7357A4501DDFE92F46681B20A0;

    function getMessageHash(string calldata message) external pure returns (bytes32) {
        return _hashMessage(message);
    }

    function recoverSigner(string calldata message, bytes calldata signature) external pure returns (address) {
        return _recoverSigner(message, signature);
    }

    function verify(address expectedSigner, string calldata message, bytes calldata signature)
        external
        pure
        returns (bool)
    {
        return _recoverSigner(message, signature) == expectedSigner;
    }

    function _hashMessage(string calldata message) private pure returns (bytes32) {
        bytes memory messageBytes = bytes(message);
        return keccak256(
            abi.encodePacked("\x19Ethereum Signed Message:\n", Strings.toString(messageBytes.length), messageBytes)
        );
    }

    function _recoverSigner(string calldata message, bytes calldata signature) private pure returns (address) {
        bytes32 messageHash = _hashMessage(message);
        if (signature.length != 65) revert InvalidSignature();

        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := calldataload(signature.offset)
            s := calldataload(add(signature.offset, 32))
            v := byte(0, calldataload(add(signature.offset, 64)))
        }
        if (uint256(s) > SECP256K1_HALF_N) revert InvalidSignature();
        if (v < 27) v += 27;
        if (v != 27 && v != 28) revert InvalidSignature();

        address signer = ecrecover(messageHash, v, r, s);
        if (signer == address(0)) revert InvalidSignature();
        return signer;
    }
}
