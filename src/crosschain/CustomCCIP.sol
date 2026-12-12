// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ICustomCCIPSender, ICustomCCIPReceiver} from "../interfaces/ICustomCCIP.sol";

contract SourceChainSender is ICustomCCIPSender {
    error MessageAlreadySent();

    uint64 public immutable sourceChainSelector;
    uint256 public nonce;
    mapping(bytes32 => bool) public sentMessages;

    constructor(uint64 sourceChainSelector_) {
        sourceChainSelector = sourceChainSelector_;
    }

    function sendMessage(bytes calldata payload) external returns (bytes32 messageId) {
        nonce += 1;
        messageId = keccak256(abi.encode(sourceChainSelector, address(this), nonce, payload));
        if (sentMessages[messageId]) revert MessageAlreadySent();
        sentMessages[messageId] = true;
        emit MessageSent(messageId, sourceChainSelector, payload);
    }
}

contract DestinationChainReceiver is ICustomCCIPReceiver, Ownable {
    error UnauthorizedRelayer();
    error UnauthorizedSender();
    error UnauthorizedSourceChain();
    error MessageAlreadyProcessed();
    error InvalidSourceSender();

    uint64 public immutable sourceChainSelector;
    address public immutable trustedSourceSender;
    mapping(address => bool) public relayers;
    mapping(bytes32 => bool) public processedMessages;

    event RelayerUpdated(address indexed relayer, bool allowed);

    constructor(uint64 sourceChainSelector_, address trustedSourceSender_) Ownable(msg.sender) {
        if (trustedSourceSender_ == address(0)) revert InvalidSourceSender();
        sourceChainSelector = sourceChainSelector_;
        trustedSourceSender = trustedSourceSender_;
    }

    function setRelayer(address relayer, bool allowed) external onlyOwner {
        relayers[relayer] = allowed;
        emit RelayerUpdated(relayer, allowed);
    }

    function receiveMessage(bytes32 messageId, address sender, uint64 sourceChainSelector_, bytes calldata payload)
        external
    {
        if (!relayers[msg.sender]) revert UnauthorizedRelayer();
        if (sender != trustedSourceSender) revert UnauthorizedSender();
        if (sourceChainSelector_ != sourceChainSelector) {
            revert UnauthorizedSourceChain();
        }
        if (processedMessages[messageId]) revert MessageAlreadyProcessed();

        processedMessages[messageId] = true;
        emit MessageReceived(messageId, sender, sourceChainSelector_, payload);
    }
}
