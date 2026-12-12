// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {UsaidNFT} from "../../src/tokens/UsaidNFT.sol";

contract DeployUsaidNFT is Script {
    function run() external {
        string memory baseURI = vm.envString("NFT_BASE_URI");
        vm.startBroadcast();
        new UsaidNFT(baseURI);
        vm.stopBroadcast();
    }
}
