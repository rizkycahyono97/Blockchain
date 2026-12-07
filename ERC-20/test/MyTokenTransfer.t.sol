// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {Test} from "../lib/forge-std/src/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract TestableMyTokenTransfer is MyToken {
    constructor(uint256 initialSupply) MyToken(initialSupply) {}

    function exposedTransfer(address from, address to, uint256 value) external {
        _transfer(from, to, value);
    }
}

contract MyTokenTransferTest is Test {
    TestableMyTokenTransfer internal token;

    address internal deployer = makeAddr("deployer");
    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    uint256 internal constant INITIAL_SUPPLY = 1000;

    function setUp() public {
        vm.prank(deployer);
        token = new TestableMyTokenTransfer(INITIAL_SUPPLY);
    }

    function test_BalanceOfReturnsExpectedValues() public {
        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY);
        assertEq(token.balanceOf(alice), 0);

        vm.prank(deployer);
        token.transfer(alice, 250);

        assertEq(token.balanceOf(deployer), 750);
        assertEq(token.balanceOf(alice), 250);
    }

    function test_TransferSuccessUpdateBalancesAndEmitsEvent() public {
        uint256 amount = 300;
        uint256 supplyBefore = token.totalSupply();

        vm.expectEmit(true, true, false, true);
        emit MyToken.Transfer(deployer, alice, amount);

        vm.prank(deployer);
        bool ok = token.transfer(alice, amount);

        assertTrue(ok);
        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY - amount);
        assertEq(token.balanceOf(alice), amount);
        assertEq(token.totalSupply(), supplyBefore);
    }

    function test_TransferBetweenTwoNonDeployerAccounts() public {
        vm.prank(deployer);
        token.transfer(alice, 400);

        vm.prank(alice);
        bool ok = token.transfer(bob, 150);

        assertTrue(ok);
        assertEq(token.balanceOf(deployer), 600);
        assertEq(token.balanceOf(alice), 250);
        assertEq(token.balanceOf(bob), 150);
    }

    function test_RevertWhen_TransferInsufficientBalance() public {
        // alice punya saldo 0, mau tf ke bob
        vm.prank(alice);
        vm.expectRevert(MyToken.InsufficientBalance.selector);
        token.transfer(bob, 1);

        assertEq(token.balanceOf(alice), 0);
        assertEq(token.balanceOf(bob), 0);
    }

    function test_RevertWhen_TransferToZeroAddress() public {
        vm.prank(deployer);
        vm.expectRevert(MyToken.InvalidAddress.selector);
        token.transfer(address(0), 0);

        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY);
    }

    function test_RevertWhen_InternalTransferFromZeroAddress() public {
        vm.expectRevert(MyToken.InvalidAddress.selector);
        token.exposedTransfer(address(0), alice, 1000);
    }
}
