// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {WETH} from "../../src/tokens/WETH.sol";

contract DeployWETH is Script {
    function run() external {
        vm.startBroadcast();
        new WETH();
        vm.stopBroadcast();
    }
}
