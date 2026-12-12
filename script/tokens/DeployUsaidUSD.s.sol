// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {UsaidUSD} from "../../src/tokens/UsaidUSD.sol";

contract DeployUsaidUSD is Script {
    function run() external {
        uint256 initialSupply = vm.envUint("INITIAL_SUPPLY");
        vm.startBroadcast();
        new UsaidUSD(initialSupply);
        vm.stopBroadcast();
    }
}
