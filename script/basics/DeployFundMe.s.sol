// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../../src/basics/FundMe.sol";

contract DeployFundMe is Script {
    function run() external {
        uint256 minimumDeposit = vm.envUint("MINIMUM_DEPOSIT");
        vm.startBroadcast();
        new FundMe(minimumDeposit);
        vm.stopBroadcast();
    }
}
