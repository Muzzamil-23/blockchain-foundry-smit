// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

contract EIP712Verifier is EIP712 {
    bytes32 public constant TRANSFER_TYPEHASH =
        keccak256("Transfer(bytes32 transactionId,address recipient,uint256 amount)");

    constructor() EIP712("MuzzamilTypedData", "1") {}

    function domainSeparator() external view returns (bytes32) {
        return _domainSeparatorV4();
    }

    function structHash(bytes32 transactionId, address recipient, uint256 amount) public pure returns (bytes32) {
        return keccak256(abi.encode(TRANSFER_TYPEHASH, transactionId, recipient, amount));
    }

    function hashTypedData(bytes32 transactionId, address recipient, uint256 amount) public view returns (bytes32) {
        return _hashTypedDataV4(structHash(transactionId, recipient, amount));
    }

    function recoverSigner(bytes32 transactionId, address recipient, uint256 amount, bytes calldata signature)
        external
        view
        returns (address)
    {
        return ECDSA.recover(hashTypedData(transactionId, recipient, amount), signature);
    }

    function verify(
        address expectedSigner,
        bytes32 transactionId,
        address recipient,
        uint256 amount,
        bytes calldata signature
    ) external view returns (bool) {
        return ECDSA.recover(hashTypedData(transactionId, recipient, amount), signature) == expectedSigner;
    }
}
