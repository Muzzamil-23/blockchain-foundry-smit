// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {MultiSigWallet} from "../../src/wallet/MultiSigWallet.sol";

contract DeployMultiSigWallet is Script {
    function run() external {
        address owner1 = vm.envAddress("OWNER1");
        address owner2 = vm.envAddress("OWNER2");
        uint256 requiredConfirmations = vm.envUint("REQUIRED_CONFIRMATIONS");
        address[] memory owners = new address[](2);
        owners[0] = owner1;
        owners[1] = owner2;

        vm.startBroadcast();
        new MultiSigWallet(owners, requiredConfirmations);
        vm.stopBroadcast();
    }
}
