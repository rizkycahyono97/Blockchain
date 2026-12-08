// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "../lib/forge-std/src/Script.sol";
import {MyToken} from "../src/MyToken.sol";

contract DeployMyToken is Script {
    uint256 internal constant DEFAULT_INITIAL_SUPPLY = 1000;

    function run() external returns (MyToken token) {
        uint256 initialSupply = vm.envOr(
            "INITIAL_SUPPLY",
            DEFAULT_INITIAL_SUPPLY
        );

        vm.startBroadcast();
        token = new MyToken(initialSupply);
        vm.stopBroadcast();

        console.log("MyToken deployed to:", address(token));
        console.log("Initial supply:", initialSupply);
        console.log("Deployer balance:", token.balanceOf(msg.sender));
    }
}
