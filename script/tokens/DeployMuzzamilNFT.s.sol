// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {MuzzamilNFT} from "../../src/tokens/MuzzamilNFT.sol";

contract DeployMuzzamilNFT is Script {
    function run() external {
        string memory baseURI = vm.envString("NFT_BASE_URI");
        vm.startBroadcast();
        new MuzzamilNFT(baseURI);
        vm.stopBroadcast();
    }
}
