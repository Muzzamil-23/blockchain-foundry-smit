// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {EIP712Verifier} from "../../src/signatures/EIP712Verifier.sol";

contract DeployEIP712 is Script {
    function run() external {
        vm.startBroadcast();
        new EIP712Verifier();
        vm.stopBroadcast();
    }
}
