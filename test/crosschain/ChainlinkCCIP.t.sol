// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Client} from "chainlink-ccip/chains/evm/contracts/libraries/Client.sol";
import {ChainlinkCCIPSender} from "../../src/crosschain/ChainlinkCCIPSender.sol";
import {ChainlinkCCIPReceiver} from "../../src/crosschain/ChainlinkCCIPReceiver.sol";
import {MockCCIPRouter} from "../mocks/MockCCIPRouter.sol";

contract ChainlinkCCIPTest is Test {
    MockCCIPRouter private router;
    ChainlinkCCIPSender private sender;
    ChainlinkCCIPReceiver private receiver;
    uint64 private constant DEST_SELECTOR = 500;
    uint64 private constant SOURCE_SELECTOR = 400;

    function setUp() external {
        router = new MockCCIPRouter(0.1 ether);
        sender = new ChainlinkCCIPSender(address(router), DEST_SELECTOR);
        receiver = new ChainlinkCCIPReceiver(address(router), SOURCE_SELECTOR, address(sender));
    }

    function testSendAndReceiveWithMockRouter() external {
        bytes memory payload = abi.encode("hello");
        vm.deal(address(this), 1 ether);
        bytes32 messageId = sender.sendMessage{value: 0.1 ether}(address(receiver), payload);

        Client.EVMTokenAmount[] memory empty = new Client.EVMTokenAmount[](0);
        Client.Any2EVMMessage memory message = Client.Any2EVMMessage({
            messageId: messageId,
            sourceChainSelector: SOURCE_SELECTOR,
            sender: abi.encode(address(sender)),
            data: payload,
            destTokenAmounts: empty
        });
        router.mockReceive(address(receiver), message);

        assertTrue(receiver.receivedMessages(messageId));
        assertEq(receiver.lastMessage(), payload);
    }

    function testInsufficientFeeReverts() external {
        vm.expectRevert(ChainlinkCCIPSender.InsufficientFee.selector);
        sender.sendMessage{value: 0.05 ether}(address(receiver), abi.encode("hello"));
    }

    function testUnauthorizedSourceChainReverts() external {
        bytes memory payload = abi.encode("hello");
        Client.EVMTokenAmount[] memory empty = new Client.EVMTokenAmount[](0);
        Client.Any2EVMMessage memory message = Client.Any2EVMMessage({
            messageId: keccak256("message"),
            sourceChainSelector: 999,
            sender: abi.encode(address(sender)),
            data: payload,
            destTokenAmounts: empty
        });

        vm.expectRevert(ChainlinkCCIPReceiver.UnauthorizedSourceChain.selector);
        router.mockReceive(address(receiver), message);
    }
}
