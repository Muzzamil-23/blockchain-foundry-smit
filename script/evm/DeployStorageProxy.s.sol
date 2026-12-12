// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {StorageLogic} from "../../src/evm/StorageLogic.sol";
import {StorageProxy} from "../../src/evm/StorageProxy.sol";

contract DeployStorageProxy is Script {
    function run() external {
        vm.startBroadcast();
        StorageLogic logic = new StorageLogic();
        new StorageProxy(address(logic));
        vm.stopBroadcast();
    }
}
