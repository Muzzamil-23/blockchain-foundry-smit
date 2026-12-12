// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {UsaidUSDV1, UsaidUSDV2} from "../../src/tokens/UsaidUSDV1.sol";

contract DeployUsaidUSDV1 is Script {
    function run() external {
        uint256 initialSupply = vm.envUint("INITIAL_SUPPLY");
        vm.startBroadcast();
        UsaidUSDV1 implementationV1 = new UsaidUSDV1();
        new ERC1967Proxy(address(implementationV1), abi.encodeCall(UsaidUSDV1.initialize, (initialSupply)));
        new UsaidUSDV2();
        vm.stopBroadcast();
    }
}
