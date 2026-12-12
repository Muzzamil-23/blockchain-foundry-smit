// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {HelloWorld} from "../../src/basics/HelloWorld.sol";

contract HelloWorldTest is Test {
    HelloWorld private helloWorld;

    function setUp() external {
        helloWorld = new HelloWorld("Hello");
    }

    function testInitialMessage() external view {
        assertEq(helloWorld.getMessage(), "Hello");
    }

    function testSetMessage() external {
        helloWorld.setMessage("Foundry");
        assertEq(helloWorld.getMessage(), "Foundry");
    }
}
