// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IRouterClient} from "chainlink-ccip/chains/evm/contracts/interfaces/IRouterClient.sol";
import {Client} from "chainlink-ccip/chains/evm/contracts/libraries/Client.sol";
import {CCIPReceiver} from "chainlink-ccip/chains/evm/contracts/applications/CCIPReceiver.sol";

contract MockCCIPRouter is IRouterClient {
    uint256 public fee;
    bytes32 public lastMessageId;
    uint64 public lastDestinationChainSelector;
    bytes public lastReceiver;
    bytes public lastData;

    constructor(uint256 fee_) {
        fee = fee_;
    }

    function setFee(uint256 newFee) external {
        fee = newFee;
    }

    function isChainSupported(uint64) external pure returns (bool supported) {
        return true;
    }

    function getFee(uint64, Client.EVM2AnyMessage memory) external view returns (uint256) {
        return fee;
    }

    function ccipSend(uint64 destinationChainSelector, Client.EVM2AnyMessage calldata message)
        external
        payable
        returns (bytes32 messageId)
    {
        if (msg.value < fee) revert InsufficientFeeTokenAmount();
        lastDestinationChainSelector = destinationChainSelector;
        lastReceiver = message.receiver;
        lastData = message.data;
        messageId = keccak256(abi.encode(destinationChainSelector, message.receiver, message.data, block.timestamp));
        lastMessageId = messageId;
    }

    function mockReceive(address receiver, Client.Any2EVMMessage memory message) external {
        CCIPReceiver(receiver).ccipReceive(message);
    }
}
