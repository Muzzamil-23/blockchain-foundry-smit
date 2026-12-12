// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {UsaidUSDV1, UsaidUSDV2} from "../../src/tokens/UsaidUSDV1.sol";

contract UsaidUSDV1Test is Test {
    UsaidUSDV1 private token;
    address private owner;

    function setUp() external {
        owner = address(this);
        UsaidUSDV1 implementation = new UsaidUSDV1();
        ERC1967Proxy proxy =
            new ERC1967Proxy(address(implementation), abi.encodeCall(UsaidUSDV1.initialize, (100 ether)));
        token = UsaidUSDV1(address(proxy));
    }

    function testUpgradePreservesBalanceAndAddsMintLimit() external {
        UsaidUSDV2 implementationV2 = new UsaidUSDV2();
        token.upgradeToAndCall(address(implementationV2), abi.encodeCall(UsaidUSDV2.initializeV2, (1_000 ether)));

        UsaidUSDV2 upgradedToken = UsaidUSDV2(address(token));
        assertEq(upgradedToken.balanceOf(owner), 100 ether);
        upgradedToken.mint(owner, 100 ether);
        assertEq(upgradedToken.balanceOf(owner), 200 ether);
        assertEq(upgradedToken.version(), 2);
    }

    function testV2MintLimitReverts() external {
        UsaidUSDV2 implementationV2 = new UsaidUSDV2();
        token.upgradeToAndCall(address(implementationV2), abi.encodeCall(UsaidUSDV2.initializeV2, (100 ether)));
        UsaidUSDV2 upgradedToken = UsaidUSDV2(address(token));
        vm.expectRevert("Mint limit exceeded");
        upgradedToken.mint(owner, 1 ether);
    }
}
