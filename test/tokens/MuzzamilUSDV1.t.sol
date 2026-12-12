// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {MuzzamilUSDV1, MuzzamilUSDV2} from "../../src/tokens/MuzzamilUSDV1.sol";

contract MuzzamilUSDV1Test is Test {
    MuzzamilUSDV1 private token;
    address private owner;

    function setUp() external {
        owner = address(this);
        MuzzamilUSDV1 implementation = new MuzzamilUSDV1();
        ERC1967Proxy proxy =
            new ERC1967Proxy(address(implementation), abi.encodeCall(MuzzamilUSDV1.initialize, (100 ether)));
        token = MuzzamilUSDV1(address(proxy));
    }

    function testTokenMetadata() external view {
        assertEq(token.name(), "MuzzamilUSD");
        assertEq(token.symbol(), "MUSD");
    }

    function testUpgradePreservesBalanceAndAddsMintLimit() external {
        MuzzamilUSDV2 implementationV2 = new MuzzamilUSDV2();
        token.upgradeToAndCall(address(implementationV2), abi.encodeCall(MuzzamilUSDV2.initializeV2, (1_000 ether)));

        MuzzamilUSDV2 upgradedToken = MuzzamilUSDV2(address(token));
        assertEq(upgradedToken.balanceOf(owner), 100 ether);
        upgradedToken.mint(owner, 100 ether);
        assertEq(upgradedToken.balanceOf(owner), 200 ether);
        assertEq(upgradedToken.version(), 2);
    }

    function testV2MintLimitReverts() external {
        MuzzamilUSDV2 implementationV2 = new MuzzamilUSDV2();
        token.upgradeToAndCall(address(implementationV2), abi.encodeCall(MuzzamilUSDV2.initializeV2, (100 ether)));
        MuzzamilUSDV2 upgradedToken = MuzzamilUSDV2(address(token));
        vm.expectRevert("Mint limit exceeded");
        upgradedToken.mint(owner, 1 ether);
    }
}
