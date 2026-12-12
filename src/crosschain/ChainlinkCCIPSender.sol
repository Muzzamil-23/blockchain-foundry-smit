// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IRouterClient} from "chainlink-ccip/chains/evm/contracts/interfaces/IRouterClient.sol";
import {Client} from "chainlink-ccip/chains/evm/contracts/libraries/Client.sol";

contract ChainlinkCCIPSender {
    error InvalidRouter();
    error InsufficientFee();

    IRouterClient public immutable router;
    uint64 public immutable destinationChainSelector;

    event MessageSent(bytes32 indexed messageId, address indexed receiver, bytes data);

    constructor(address router_, uint64 destinationChainSelector_) {
        if (router_ == address(0)) revert InvalidRouter();
        router = IRouterClient(router_);
        destinationChainSelector = destinationChainSelector_;
    }

    function getFee(address receiver, bytes calldata data) external view returns (uint256) {
        return router.getFee(destinationChainSelector, _buildMessage(receiver, data));
    }

    function sendMessage(address receiver, bytes calldata data) external payable returns (bytes32 messageId) {
        Client.EVM2AnyMessage memory message = _buildMessage(receiver, data);
        uint256 fee = router.getFee(destinationChainSelector, message);
        if (msg.value < fee) revert InsufficientFee();

        messageId = router.ccipSend{value: msg.value}(destinationChainSelector, message);
        emit MessageSent(messageId, receiver, data);
    }

    function _buildMessage(address receiver, bytes calldata data) internal pure returns (Client.EVM2AnyMessage memory) {
        Client.EVMTokenAmount[] memory tokenAmounts = new Client.EVMTokenAmount[](0);
        return Client.EVM2AnyMessage({
            receiver: abi.encode(receiver),
            data: data,
            tokenAmounts: tokenAmounts,
            feeToken: address(0),
            extraArgs: Client._argsToBytes(
                Client.GenericExtraArgsV2({gasLimit: 200_000, allowOutOfOrderExecution: true})
            )
        });
    }
}
