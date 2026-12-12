// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {MuzzamilUSDV1, MuzzamilUSDV2} from "../../src/tokens/MuzzamilUSDV1.sol";

contract DeployMuzzamilUSDV1 is Script {
    function run() external {
        uint256 initialSupply = vm.envUint("INITIAL_SUPPLY");
        vm.startBroadcast();
        MuzzamilUSDV1 implementationV1 = new MuzzamilUSDV1();
        new ERC1967Proxy(address(implementationV1), abi.encodeCall(MuzzamilUSDV1.initialize, (initialSupply)));
        new MuzzamilUSDV2();
        vm.stopBroadcast();
    }
}
