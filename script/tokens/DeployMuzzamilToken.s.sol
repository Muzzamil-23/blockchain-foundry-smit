// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {MuzzamilToken} from "../../src/tokens/MuzzamilToken.sol";

contract DeployMuzzamilToken is Script {
    function run() external {
        uint256 initialSupply = vm.envUint("INITIAL_SUPPLY");
        vm.startBroadcast();
        new MuzzamilToken(initialSupply);
        vm.stopBroadcast();
    }
}
