// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {UsaidToken} from "../../src/tokens/UsaidToken.sol";

contract DeployUsaidToken is Script {
    function run() external {
        uint256 initialSupply = vm.envUint("INITIAL_SUPPLY");
        vm.startBroadcast();
        new UsaidToken(initialSupply);
        vm.stopBroadcast();
    }
}
