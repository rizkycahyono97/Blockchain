// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {Test} from "../lib/forge-std/src/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract MyTokenAllowanceTest is Test {
    MyToken internal token;

    address internal deployer = makeAddr("deployer");
    address internal spender = makeAddr("spender");
    address internal recipient = makeAddr("recipient");

    uint256 internal constant INITIAL_SUPPLY = 1000;

    function setUp() public {
        vm.prank(deployer);
        token = new MyToken(INITIAL_SUPPLY);
    }

    function test_ApprovalSetsAllowanceAndEmitsEvent() public {
        assertEq(token.allowance(deployer, spender), 0);

        vm.expectEmit(true, true, false, true);
        emit MyToken.Approval(deployer, spender, 400);

        vm.prank(deployer);
        bool ok = token.approve(spender, 400);

        assertTrue(ok);
        assertEq(token.allowance(deployer, spender), 400);
        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY); //saldo deployer tidak berubah

        //approve ulang menimpa sebelumnya bukan menambah
        vm.prank(deployer);
        token.approve(spender, 150);
        assertEq(token.allowance(deployer, spender), 150);
    }

    function test_RevertWhen_ApproveZeroAddress() public {
        vm.prank(deployer);
        vm.expectRevert(MyToken.InvalidAddress.selector);
        token.approve(address(0), 150);
    }

    function test_TransferFromUpdatesBalancesAndDecresesAllowance() public {
        uint256 approvedAmmount = 500;
        uint256 transferAmount = 200;

        vm.prank(deployer);
        token.approve(spender, approvedAmmount);

        vm.expectEmit(true, true, false, true);
        emit MyToken.Transfer(deployer, recipient, transferAmount);

        vm.prank(spender);
        bool ok = token.transferFrom(deployer, recipient, transferAmount);

        assertTrue(ok);
        assertEq(
            token.allowance(deployer, spender),
            approvedAmmount - transferAmount
        );
        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY - transferAmount);
        assertEq(token.balanceOf(recipient), transferAmount);
    }

    function test_RevertWhen_TransferFromExceedsAllowance() public {
        vm.prank(deployer);
        token.approve(spender, 100);

        vm.prank(spender);
        vm.expectRevert(MyToken.InsufficientAllowance.selector);
        token.transferFrom(deployer, recipient, 101);

        assertEq(token.allowance(deployer, spender), 100);
        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY);
        assertEq(token.balanceOf(recipient), 0);
    }

    function test_RevertWhen_TransferFromExceedsBalance() public {
        vm.prank(deployer);
        token.approve(spender, 5000);

        vm.prank(spender);
        vm.expectRevert(MyToken.InsufficientBalance.selector);
        token.transferFrom(deployer, recipient, 2000);

        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY);
        assertEq(token.balanceOf(recipient), 0);
    }

    function test_RevertWhen_TransferFromToZeroAddress() public {
        vm.prank(deployer);
        token.approve(spender, 200);

        vm.prank(spender);
        vm.expectRevert(MyToken.InvalidAddress.selector);
        token.transferFrom(deployer, address(0), 100);
    }
}
