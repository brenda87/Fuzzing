// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test} from "forge-std/Test.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";
import {HandlerStatefulFuzzCatches} from "../../../src/invariant-break/HandlerStatefulFuzzCatches.sol";
import {MockUSDC} from "../../mocks/MockUSDC.sol";
import {YieldERC20} from "../../mocks/YieldERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract AttemptedBreakTest is StdInvariant, Test {
    HandlerStatefulFuzzCatches handler;
    MockUSDC mockUSDC;
    YieldERC20 yieldToken;
    IERC20[] supportedTokens;
    uint256 startingAmount;

    address user = makeAddr("user");

    function setUp() public {
        vm.startPrank(user);
        yieldToken = new YieldERC20();
        mockUSDC = new MockUSDC();
        mockUSDC.mint(user, yieldToken.INITIAL_SUPPLY());
        startingAmount = yieldToken.INITIAL_SUPPLY();
        vm.stopPrank();

        supportedTokens.push(mockUSDC);
        supportedTokens.push(yieldToken);
        handler = new HandlerStatefulFuzzCatches(supportedTokens);

        targetContract(address(handler));
    }

    function testStartingAmountTheSame() public view {
        assert(startingAmount == yieldToken.balanceOf(user));
        assert(startingAmount == mockUSDC.balanceOf(user));
    }

    function statefulFuzz_testInvariantBreaks() public {
        vm.startPrank(user);
        handler.withdrawToken(mockUSDC);
        handler.withdrawToken(yieldToken);
        vm.stopPrank();

        assert(mockUSDC.balanceOf(address(handler)) == 0);
        assert(yieldToken.balanceOf(address(handler)) == 0);

        assert(mockUSDC.balanceOf(user) == startingAmount);
        assert(yieldToken.balanceOf(user) == startingAmount);
    }
}
