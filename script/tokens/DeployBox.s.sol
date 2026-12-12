// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {BoxV1, BoxV2} from "../../src/tokens/Box.sol";

contract DeployBox is Script {
    function run() external {
        uint256 initialValue = vm.envUint("INITIAL_BOX_VALUE");
        vm.startBroadcast();
        BoxV1 implementationV1 = new BoxV1();
        new ERC1967Proxy(address(implementationV1), abi.encodeCall(BoxV1.initialize, (initialValue)));
        new BoxV2();
        vm.stopBroadcast();
    }
}
