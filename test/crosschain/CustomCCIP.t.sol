// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {SourceChainSender, DestinationChainReceiver} from "../../src/crosschain/CustomCCIP.sol";

contract CustomCCIPTest is Test {
    SourceChainSender private source;
    DestinationChainReceiver private destination;
    uint64 private constant SOURCE_SELECTOR = 12_345;
    address private relayer;

    function setUp() external {
        source = new SourceChainSender(SOURCE_SELECTOR);
        destination = new DestinationChainReceiver(SOURCE_SELECTOR, address(source));
        relayer = address(0x123);
        destination.setRelayer(relayer, true);
    }

    function testLocalTwoChainMessageDelivery() external {
        bytes memory payload = abi.encode("hello");
        bytes32 messageId = source.sendMessage(payload);
        assertEq(source.nonce(), 1);

        vm.prank(relayer);
        destination.receiveMessage(messageId, address(source), SOURCE_SELECTOR, payload);
        assertTrue(destination.processedMessages(messageId));
    }

    function testReplayProtection() external {
        bytes memory payload = abi.encode("hello");
        bytes32 messageId = source.sendMessage(payload);
        vm.prank(relayer);
        destination.receiveMessage(messageId, address(source), SOURCE_SELECTOR, payload);

        vm.prank(relayer);
        vm.expectRevert(DestinationChainReceiver.MessageAlreadyProcessed.selector);
        destination.receiveMessage(messageId, address(source), SOURCE_SELECTOR, payload);
    }

    function testUnauthorizedRelayerReverts() external {
        bytes memory payload = abi.encode("hello");
        bytes32 messageId = source.sendMessage(payload);
        vm.prank(address(0x456));
        vm.expectRevert(DestinationChainReceiver.UnauthorizedRelayer.selector);
        destination.receiveMessage(messageId, address(source), SOURCE_SELECTOR, payload);
    }
}
