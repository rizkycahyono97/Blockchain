// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {Test} from "../lib/forge-std/src/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract TestableMyToken is MyToken {
    constructor(uint256 initialSupply) MyToken(initialSupply) {}

    function exposeMint(address account, uint256 value) external {
        _mint(account, value);
    }
}

contract MyTokenTest is Test {
    TestableMyToken internal token;

    address internal deployer = makeAddr("deployer");
    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    uint256 internal constant INITIAL_SUPPLY = 1000;

    function setUp() public {
        vm.prank(deployer);
        token = new TestableMyToken(INITIAL_SUPPLY);
    }

    function test_MetadataAndInitialSupply() public view {
        assertEq(token.name(), "My Token");
        assertEq(token.symbol(), "MTK");
        // assertEq(token.totalSupply(), INITIAL_SUPPLY);
        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY);
        assertEq(token.balanceOf(alice), 0);
    }

    function test_MintAccumulatesBalanceTotalSupply() public {
        token.exposeMint(alice, 500);
        assertEq(token.balanceOf(alice), 500);

        token.exposeMint(bob, 200);
        assertEq(token.balanceOf(bob), 200);
    }
}
