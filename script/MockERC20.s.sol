// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {MockERC20} from "../test/mocks/MockERC20.sol";

contract DeployMockERC20 is Script {
    function run() external {
        vm.startBroadcast();

        MockERC20 stake = new MockERC20();
        MockERC20 reward = new MockERC20();

        console.log("Stake token:", address(stake));
        console.log("Reward token:", address(reward));

        vm.stopBroadcast();
    }
    
}