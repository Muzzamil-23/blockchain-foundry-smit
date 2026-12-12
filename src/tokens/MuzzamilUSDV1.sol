// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {
    ERC20PausableUpgradeable
} from "@openzeppelin/contracts-upgradeable/token/ERC20/extensions/ERC20PausableUpgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

contract MuzzamilUSDV1 is Initializable, ERC20PausableUpgradeable, OwnableUpgradeable, UUPSUpgradeable {
    uint256[49] private __gap;

    function initialize(uint256 initialSupply) external initializer {
        __ERC20_init("MuzzamilUSD", "MUSD");
        __ERC20Pausable_init();
        __Ownable_init(msg.sender);
        _mint(msg.sender, initialSupply);
    }

    function mint(address to, uint256 amount) external virtual onlyOwner {
        _mint(to, amount);
    }

    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    function _authorizeUpgrade(address) internal override onlyOwner {}
}

contract MuzzamilUSDV2 is MuzzamilUSDV1 {
    uint256 public mintLimit;

    function initializeV2(uint256 mintLimit_) external reinitializer(2) {
        mintLimit = mintLimit_;
    }

    function setMintLimit(uint256 newMintLimit) external onlyOwner {
        mintLimit = newMintLimit;
    }

    function mint(address to, uint256 amount) external override onlyOwner {
        if (totalSupply() + amount > mintLimit) revert("Mint limit exceeded");
        _mint(to, amount);
    }

    function version() external pure returns (uint256) {
        return 2;
    }
}
