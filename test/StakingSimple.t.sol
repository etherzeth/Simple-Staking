// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";
import {SimpleStaking} from "../src/StakingSimple.sol";

import {MockERC20} from "./mocks/MockERC20.sol";


contract StakingSimpleTest is Test {
    /* ========== CONTRACT ========== */
    
    SimpleStaking staking;
    MockERC20 stakeToken;
    MockERC20 rewardToken;

    address user = address(1);

    /* ========== SetUP ========== */

    function setUp() public {
        stakeToken = new MockERC20();
        rewardToken = new MockERC20();

        stakeToken.mint(user, 1000 ether);
        rewardToken.mint(address(this), 1000 ether);

        staking = new SimpleStaking(
            address(stakeToken),
            address(rewardToken),
            1 ether // rewardRate = 1 token per second
        );

        vm.prank(user);
        stakeToken.approve(address(staking), type(uint256).max);

        rewardToken.transfer(address(staking), 500 ether);
    }

    /* ========== Test Contract ========== */

    function test_StakeAndReward() public {
        vm.prank(user);
        staking.stake(100 ether);
        
        vm.warp(block.timestamp + 11);

        uint256 pending = staking.pendingReward(user);
        console.log("Pending reward after 10 seconds:", pending);
        
        assertEq(pending, 11 ether);
    }

    function test_totalRewardPool() public {
        vm.prank(user);
        staking.stake(50 ether);

        vm.warp(block.timestamp + 50);

        vm.prank(user);
        staking.claim();

        uint256 poolBalance = rewardToken.balanceOf(address(staking));
        uint256 BalanceUser = rewardToken.balanceOf(address(user));
        console.log("Balance user in pool:", BalanceUser);
        console.log("Pool Balance:", poolBalance);
        
        assertEq(BalanceUser, 50 ether);
        assertEq(poolBalance, 450 ether);
    }

    function test_rewardPoolAfterClaim() public {
        vm.prank(user);
        staking.stake(100 ether);

        uint256 userBeforeReward = rewardToken.balanceOf(user);
        console.log("User before get reward:", userBeforeReward);
        assertEq(userBeforeReward, 0);

        vm.warp(block.timestamp + 20);

        vm.prank(user);
        staking.claim();
        
        uint256 poolBalance = rewardToken.balanceOf(address(staking));
        console.log("Pool balance after claim:", poolBalance);

        assertEq(poolBalance, 480 ether);

        uint256 userAfterReward = rewardToken.balanceOf(user);
        console.log("User get reward:", userAfterReward);
        assertEq(userAfterReward, 20 ether);
    }

    function test_withdrawPool() public {
        // USER STAKE
        vm.prank(user);
        staking.stake(100);

        // TOTAL POOL BEFORE WITHDRAW
        uint256 poolBeforeWithdraw = stakeToken.balanceOf(address(staking));
        console.log("Pool before withdraw:", poolBeforeWithdraw);

        assertEq(poolBeforeWithdraw, 100);

        // USER WITHDRAW
        vm.prank(user);
        staking.withdraw(50);
        
        // TOTAL POOL AFTER WITHDRAW
        uint256 poolAfterWithdraw = stakeToken.balanceOf(address(staking));
        console.log("Pool after withdraw:", poolAfterWithdraw);

        assertEq(poolAfterWithdraw, 50);
    }
}