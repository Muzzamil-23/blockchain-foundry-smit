// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {HelloWorld} from "../../src/basics/HelloWorld.sol";

contract DeployHelloWorld is Script {
    function run() external {
        string memory initialMessage = vm.envString("HELLO_MESSAGE");
        vm.startBroadcast();
        new HelloWorld(initialMessage);
        vm.stopBroadcast();
    }
}
