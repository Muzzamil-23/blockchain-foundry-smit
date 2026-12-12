// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {ChainlinkCCIPSender} from "../../src/crosschain/ChainlinkCCIPSender.sol";
import {ChainlinkCCIPReceiver} from "../../src/crosschain/ChainlinkCCIPReceiver.sol";

contract DeployChainlinkCCIP is Script {
    function run() external {
        address router = vm.envAddress("CCIP_ROUTER");
        uint64 destinationChainSelector = uint64(vm.envUint("CCIP_DESTINATION_SELECTOR"));
        uint64 sourceChainSelector = uint64(vm.envUint("CCIP_SOURCE_SELECTOR"));
        address trustedSender = vm.envAddress("CCIP_TRUSTED_SENDER");

        vm.startBroadcast();
        new ChainlinkCCIPSender(router, destinationChainSelector);
        new ChainlinkCCIPReceiver(router, sourceChainSelector, trustedSender);
        vm.stopBroadcast();
    }
}
