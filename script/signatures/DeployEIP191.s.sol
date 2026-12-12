// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {EIP191Verifier} from "../../src/signatures/EIP191Verifier.sol";

contract DeployEIP191 is Script {
    function run() external {
        vm.startBroadcast();
        new EIP191Verifier();
        vm.stopBroadcast();
    }
}
