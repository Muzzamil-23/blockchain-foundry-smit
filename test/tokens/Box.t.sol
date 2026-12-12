// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {BoxV1, BoxV2} from "../../src/tokens/Box.sol";

contract BoxTest is Test {
    BoxV1 private box;
    address private owner;

    function setUp() external {
        owner = address(this);
        BoxV1 implementation = new BoxV1();
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), abi.encodeCall(BoxV1.initialize, (42)));
        box = BoxV1(address(proxy));
    }

    function testInitializeAndSetValue() external view {
        assertEq(box.getValue(), 42);
    }

    function testUpgradePreservesStorage() external {
        box.setValue(99);
        BoxV2 implementationV2 = new BoxV2();
        box.upgradeToAndCall(address(implementationV2), "");
        BoxV2 upgradedBox = BoxV2(address(box));
        assertEq(upgradedBox.getValue(), 99);
        upgradedBox.increment();
        assertEq(upgradedBox.getValue(), 100);
        assertEq(upgradedBox.version(), 2);
    }

    function testUnauthorizedSetReverts() external {
        address user = address(0x123);
        vm.prank(user);
        vm.expectRevert();
        box.setValue(1);
    }
}
