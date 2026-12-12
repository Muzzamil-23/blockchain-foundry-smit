// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {StorageLogic} from "../../src/evm/StorageLogic.sol";
import {StorageProxy} from "../../src/evm/StorageProxy.sol";

contract StorageLogicV2 is StorageLogic {
    function increment() external {
        number += 1;
    }
}

contract StorageProxyTest is Test {
    StorageProxy private proxy;
    StorageLogic private logic;

    function setUp() external {
        logic = new StorageLogic();
        proxy = new StorageProxy(address(logic));
    }

    function testDelegateCallStoresNumberInProxy() external {
        StorageLogic(address(proxy)).setNumber(42);
        assertEq(StorageLogic(address(proxy)).getNumber(), 42);
        assertEq(logic.number(), 0);
    }

    function testOwnerCanUpgradeAndPreserveStorage() external {
        StorageLogic(address(proxy)).setNumber(42);
        StorageLogicV2 logicV2 = new StorageLogicV2();
        proxy.upgrade(address(logicV2));
        assertEq(StorageLogic(address(proxy)).getNumber(), 42);
        StorageLogicV2(address(proxy)).increment();
        assertEq(StorageLogic(address(proxy)).getNumber(), 43);
    }

    function testUnauthorizedUpgradeReverts() external {
        address user = address(0x123);
        vm.prank(user);
        vm.expectRevert(StorageProxy.Unauthorized.selector);
        proxy.upgrade(address(logic));
    }
}
