// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract FundMe is Ownable, ReentrancyGuard {
    error DepositTooLow();
    error InsufficientContractBalance();
    error WithdrawalFailed();

    uint256 public immutable minimumDeposit;
    mapping(address => uint256) public deposits;

    event Deposited(address indexed depositor, uint256 amount);
    event Withdrawn(address indexed owner, uint256 amount);

    constructor(uint256 minimumDeposit_) Ownable(msg.sender) {
        if (minimumDeposit_ == 0) revert DepositTooLow();
        minimumDeposit = minimumDeposit_;
    }

    receive() external payable {
        deposit();
    }

    function deposit() public payable {
        if (msg.value < minimumDeposit) revert DepositTooLow();
        deposits[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external nonReentrant onlyOwner {
        if (amount > address(this).balance) revert InsufficientContractBalance();
        (bool success,) = payable(owner()).call{value: amount}("");
        if (!success) revert WithdrawalFailed();
        emit Withdrawn(owner(), amount);
    }
}
