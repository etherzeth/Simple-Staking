// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {SimpleStaking} from "../src/StakingSimple.sol";


contract StakingDeploy is Script {
    function run() external {
        vm.startBroadcast();
        address stakeToken = 0x3CdCD514F6AC92feaF90FBb2260817ed5ca719D3;
        address rewardToken = 0x41F3ac224d8AB94bE1D0dbBf002E682Ea96cbc39;

        SimpleStaking staking = new SimpleStaking(
            stakeToken,
            rewardToken,
            1 ether
        );

        console.log("Staking contract deployed at:", address(staking));
        vm.stopBroadcast();
    }
}