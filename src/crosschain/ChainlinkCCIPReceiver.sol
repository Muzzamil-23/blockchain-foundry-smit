// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {CCIPReceiver} from "chainlink-ccip/chains/evm/contracts/applications/CCIPReceiver.sol";
import {Client} from "chainlink-ccip/chains/evm/contracts/libraries/Client.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract ChainlinkCCIPReceiver is CCIPReceiver, Ownable {
    error UnauthorizedSourceChain();
    error UnauthorizedSender();
    error InvalidTrustedSender();

    uint64 public trustedSourceSelector;
    address public trustedSender;
    bytes public lastMessage;
    mapping(bytes32 => bool) public receivedMessages;

    event MessageReceived(
        bytes32 indexed messageId, address indexed sender, uint64 indexed sourceChainSelector, bytes data
    );

    constructor(address router, uint64 trustedSourceSelector_, address trustedSender_)
        CCIPReceiver(router)
        Ownable(msg.sender)
    {
        if (trustedSender_ == address(0)) revert InvalidTrustedSender();
        trustedSourceSelector = trustedSourceSelector_;
        trustedSender = trustedSender_;
    }

    function setTrustedSource(uint64 newSourceSelector, address newTrustedSender) external onlyOwner {
        if (newTrustedSender == address(0)) revert InvalidTrustedSender();
        trustedSourceSelector = newSourceSelector;
        trustedSender = newTrustedSender;
    }

    function _ccipReceive(Client.Any2EVMMessage memory message) internal override {
        if (message.sourceChainSelector != trustedSourceSelector) {
            revert UnauthorizedSourceChain();
        }
        address sender = abi.decode(message.sender, (address));
        if (sender != trustedSender) revert UnauthorizedSender();

        receivedMessages[message.messageId] = true;
        lastMessage = message.data;
        emit MessageReceived(message.messageId, sender, message.sourceChainSelector, message.data);
    }
}
