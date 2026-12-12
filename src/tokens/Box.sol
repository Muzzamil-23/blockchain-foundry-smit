// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

contract BoxV1 is Initializable, OwnableUpgradeable, UUPSUpgradeable {
    uint256 internal value;

    function initialize(uint256 initialValue) external initializer {
        __Ownable_init(msg.sender);
        value = initialValue;
    }

    function getValue() external view returns (uint256) {
        return value;
    }

    function setValue(uint256 newValue) external onlyOwner {
        value = newValue;
    }

    function _authorizeUpgrade(address) internal override onlyOwner {}
}

contract BoxV2 is BoxV1 {
    function increment() external onlyOwner {
        value += 1;
    }

    function version() external pure returns (uint256) {
        return 2;
    }
}
