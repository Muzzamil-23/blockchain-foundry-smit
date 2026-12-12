// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract MultiSigWallet is ReentrancyGuard {
    error InvalidOwner();
    error InvalidRequiredConfirmations();
    error Unauthorized();
    error TransactionNotFound();
    error TransactionAlreadyExecuted();
    error AlreadyConfirmed();
    error NotConfirmed();
    error NotEnoughConfirmations();
    error ExecutionFailed();

    struct Transaction {
        address destination;
        uint256 value;
        bytes data;
        bool executed;
        uint256 confirmations;
    }

    address[] public owners;
    mapping(address => bool) public isOwner;
    uint256 public requiredConfirmations;
    uint256 public transactionCount;
    mapping(uint256 => Transaction) public transactions;
    mapping(uint256 => mapping(address => bool)) public confirmations;

    event TransactionSubmitted(uint256 indexed transactionId, address indexed destination, uint256 value);
    event TransactionConfirmed(uint256 indexed transactionId, address indexed owner);
    event ConfirmationRevoked(uint256 indexed transactionId, address indexed owner);
    event TransactionExecuted(uint256 indexed transactionId);

    constructor(address[] memory owners_, uint256 requiredConfirmations_) {
        if (owners_.length == 0) revert InvalidOwner();
        if (requiredConfirmations_ == 0 || requiredConfirmations_ > owners_.length) {
            revert InvalidRequiredConfirmations();
        }

        for (uint256 i = 0; i < owners_.length; i++) {
            address ownerAddress = owners_[i];
            if (ownerAddress == address(0) || isOwner[ownerAddress]) {
                revert InvalidOwner();
            }
            isOwner[ownerAddress] = true;
            owners.push(ownerAddress);
        }
        requiredConfirmations = requiredConfirmations_;
    }

    modifier onlyOwner() {
        if (!isOwner[msg.sender]) revert Unauthorized();
        _;
    }

    receive() external payable {}

    function submitTransaction(address destination, uint256 value, bytes calldata data)
        external
        onlyOwner
        returns (uint256 transactionId)
    {
        transactionId = transactionCount;
        transactions[transactionId] =
            Transaction({destination: destination, value: value, data: data, executed: false, confirmations: 0});
        transactionCount += 1;
        emit TransactionSubmitted(transactionId, destination, value);
    }

    function confirmTransaction(uint256 transactionId) external onlyOwner {
        Transaction storage transaction = _getTransaction(transactionId);
        if (transaction.executed) revert TransactionAlreadyExecuted();
        if (confirmations[transactionId][msg.sender]) revert AlreadyConfirmed();
        confirmations[transactionId][msg.sender] = true;
        transaction.confirmations += 1;
        emit TransactionConfirmed(transactionId, msg.sender);
    }

    function revokeConfirmation(uint256 transactionId) external onlyOwner {
        Transaction storage transaction = _getTransaction(transactionId);
        if (transaction.executed) revert TransactionAlreadyExecuted();
        if (!confirmations[transactionId][msg.sender]) revert NotConfirmed();
        confirmations[transactionId][msg.sender] = false;
        transaction.confirmations -= 1;
        emit ConfirmationRevoked(transactionId, msg.sender);
    }

    function executeTransaction(uint256 transactionId) external nonReentrant onlyOwner {
        Transaction storage transaction = _getTransaction(transactionId);
        if (transaction.executed) revert TransactionAlreadyExecuted();
        if (transaction.confirmations < requiredConfirmations) {
            revert NotEnoughConfirmations();
        }

        transaction.executed = true;
        (bool success,) = transaction.destination.call{value: transaction.value}(transaction.data);
        if (!success) revert ExecutionFailed();
        emit TransactionExecuted(transactionId);
    }

    function getOwners() external view returns (address[] memory) {
        return owners;
    }

    function getConfirmationCount(uint256 transactionId) external view returns (uint256) {
        return _getTransaction(transactionId).confirmations;
    }

    function _getTransaction(uint256 transactionId) private view returns (Transaction storage) {
        if (transactionId >= transactionCount) revert TransactionNotFound();
        return transactions[transactionId];
    }
}
