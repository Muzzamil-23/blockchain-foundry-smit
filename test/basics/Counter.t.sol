// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Counter} from "../../src/basics/Counter.sol";

contract CounterTest is Test {
    Counter private counter;

    function setUp() external {
        counter = new Counter();
    }

    function testSetNumber() external {
        counter.setNumber(42);
        assertEq(counter.number(), 42);
    }

    function testIncrement() external {
        counter.increment();
        assertEq(counter.number(), 1);
    }

    function testFuzzSetNumber(uint256 value) external {
        counter.setNumber(value);
        assertEq(counter.number(), value);
    }

    function testFuzzIncrement(uint8 incrementCount) external {
        for (uint256 i = 0; i < incrementCount; i++) {
            counter.increment();
        }
        assertEq(counter.number(), incrementCount);
    }
}

contract CounterHandler is Test {
    Counter public counter;
    uint256 public expectedNumber;

    constructor(Counter counter_) {
        counter = counter_;
    }

    function setNumber(uint256 value) external {
        counter.setNumber(value);
        expectedNumber = value;
    }

    function increment() external {
        if (expectedNumber < type(uint256).max) {
            counter.increment();
            expectedNumber += 1;
        }
    }
}

contract CounterInvariantTest is Test {
    Counter private counter;
    CounterHandler private handler;

    function setUp() external {
        counter = new Counter();
        handler = new CounterHandler(counter);
        targetContract(address(handler));
    }

    function invariantNumberMatchesHandler() external view {
        assertEq(counter.number(), handler.expectedNumber());
    }
}
