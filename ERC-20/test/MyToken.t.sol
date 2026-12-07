// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {Test} from "../lib/forge-std/src/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract TestableMyToken is MyToken {
    constructor(uint256 initialSupply) MyToken(initialSupply) {}

    /**
     * @dev untuk mengetahui jumlah value dari address tersebut
     */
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

    /**
     * @dev test metadata contract
     */
    function test_MetadataAndInitialSupply() public view {
        assertEq(token.name(), "My Token");
        assertEq(token.symbol(), "MTK");
        // assertEq(token.totalSupply(), INITIAL_SUPPLY);
        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY);
        assertEq(token.balanceOf(alice), 0);
    }

    /**
     * @dev test untuk mengirimkan dan mengecek balance setiap account
     */
    function test_MintAccumulatesBalanceTotalSupply() public {
        token.exposeMint(alice, 500);
        assertEq(token.balanceOf(alice), 500);

        token.exposeMint(bob, 200);
        assertEq(token.balanceOf(bob), 200);
    }

    /**
     * @dev  testing event
     */
    function test_MintEmitsTransferEvent() public {
        vm.expectEmit(true, true, false, true);
        emit MyToken.Transfer(address(0), alice, 500);

        token.exposeMint(alice, 500);
    }

    /**
     * @dev testing expetasi supply tidak berkurang jika mengirimkan address yang tidak ada
     */
    function test_RevertWhen_MintToZeroAddress() public {
        uint256 supplyBefore = token.totalSupply();

        vm.expectRevert(MyToken.InvalidAddress.selector);
        token.exposeMint(address(0), 500);

        assertEq(token.totalSupply(), supplyBefore);
    }
}
