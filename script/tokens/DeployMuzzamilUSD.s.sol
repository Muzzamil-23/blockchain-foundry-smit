// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {MuzzamilUSD} from "../../src/tokens/MuzzamilUSD.sol";

contract DeployMuzzamilUSD is Script {
    function run() external {
        uint256 initialSupply = vm.envUint("INITIAL_SUPPLY");
        vm.startBroadcast();
        new MuzzamilUSD(initialSupply);
        vm.stopBroadcast();
    }
}
