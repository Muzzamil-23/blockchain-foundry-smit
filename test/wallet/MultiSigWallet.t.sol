// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MultiSigWallet} from "../../src/wallet/MultiSigWallet.sol";

contract RevertingReceiver {
    receive() external payable {
        revert("rejected");
    }
}

contract MultiSigWalletTest is Test {
    MultiSigWallet private wallet;
    address private owner1;
    address private owner2;
    address private recipient;

    function setUp() external {
        owner1 = address(0x111);
        owner2 = address(0x222);
        recipient = address(0x333);
        address[] memory owners = new address[](2);
        owners[0] = owner1;
        owners[1] = owner2;
        wallet = new MultiSigWallet(owners, 2);
    }

    function testSubmitConfirmAndExecute() external {
        vm.deal(address(wallet), 2 ether);
        vm.prank(owner1);
        uint256 transactionId = wallet.submitTransaction(recipient, 1 ether, "");
        vm.prank(owner1);
        wallet.confirmTransaction(transactionId);
        vm.prank(owner2);
        wallet.confirmTransaction(transactionId);
        vm.prank(owner1);
        wallet.executeTransaction(transactionId);

        assertEq(recipient.balance, 1 ether);
        assertEq(wallet.getConfirmationCount(transactionId), 2);
    }

    function testUnauthorizedSubmitReverts() external {
        vm.prank(address(0x999));
        vm.expectRevert(MultiSigWallet.Unauthorized.selector);
        wallet.submitTransaction(recipient, 0, "");
    }

    function testExecuteRequiresConfirmations() external {
        vm.deal(address(wallet), 1 ether);
        vm.prank(owner1);
        uint256 transactionId = wallet.submitTransaction(recipient, 1 ether, "");
        vm.prank(owner1);
        wallet.confirmTransaction(transactionId);
        vm.prank(owner1);
        vm.expectRevert(MultiSigWallet.NotEnoughConfirmations.selector);
        wallet.executeTransaction(transactionId);
    }

    function testRevokeConfirmation() external {
        vm.prank(owner1);
        uint256 transactionId = wallet.submitTransaction(recipient, 0, "");
        vm.prank(owner1);
        wallet.confirmTransaction(transactionId);
        vm.prank(owner1);
        wallet.revokeConfirmation(transactionId);
        assertEq(wallet.getConfirmationCount(transactionId), 0);
    }

    function testExecutionFailureReverts() external {
        RevertingReceiver receiver = new RevertingReceiver();
        vm.prank(owner1);
        uint256 transactionId = wallet.submitTransaction(address(receiver), 0, "");
        vm.prank(owner1);
        wallet.confirmTransaction(transactionId);
        vm.prank(owner2);
        wallet.confirmTransaction(transactionId);
        vm.prank(owner1);
        vm.expectRevert(MultiSigWallet.ExecutionFailed.selector);
        wallet.executeTransaction(transactionId);
    }
}
