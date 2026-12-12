// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {SourceChainSender, DestinationChainReceiver} from "../../src/crosschain/CustomCCIP.sol";

contract DeployCustomCCIP is Script {
    function run() external {
        uint64 sourceChainSelector = uint64(vm.envUint("CUSTOM_SOURCE_CHAIN_SELECTOR"));
        address relayer = vm.envAddress("CUSTOM_RELAYER");

        vm.startBroadcast();
        SourceChainSender sender = new SourceChainSender(sourceChainSelector);
        DestinationChainReceiver receiver = new DestinationChainReceiver(sourceChainSelector, address(sender));
        receiver.setRelayer(relayer, true);
        vm.stopBroadcast();
    }
}
