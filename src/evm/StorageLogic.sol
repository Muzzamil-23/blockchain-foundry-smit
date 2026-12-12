// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract StorageLogic {
    uint256 public number;

    function setNumber(uint256 newNumber) external {
        number = newNumber;
    }

    function getNumber() external view returns (uint256) {
        return number;
    }
}
