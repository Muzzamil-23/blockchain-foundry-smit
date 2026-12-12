// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface ICustomCCIPSender {
    event MessageSent(bytes32 indexed messageId, uint64 indexed sourceChainSelector, bytes payload);

    function sendMessage(bytes calldata payload) external returns (bytes32 messageId);
}

interface ICustomCCIPReceiver {
    event MessageReceived(
        bytes32 indexed messageId, address indexed sender, uint64 indexed sourceChainSelector, bytes payload
    );

    function receiveMessage(bytes32 messageId, address sender, uint64 sourceChainSelector, bytes calldata payload)
        external;
}
