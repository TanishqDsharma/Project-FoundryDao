// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/Assembly.sol";
import "forge-std/Test.sol";

contract Suite is Test {
    address actor = address(0xA11CE);
    Ballot token;
    TimelockController delay;
    Assembly gov;

    function setUp() public {
        vm.deal(actor, 100 ether);
        vm.startPrank(actor);
        token = new Ballot();
        delay = new TimelockController(1 days, new address[](0), new address[](0), actor);
        gov = new Assembly(token, delay);
        delay.grantRole(delay.PROPOSER_ROLE(), address(gov));
        delay.grantRole(delay.CANCELLER_ROLE(), address(gov));
        delay.grantRole(delay.EXECUTOR_ROLE(), address(gov));
        delay.renounceRole(delay.DEFAULT_ADMIN_ROLE(), actor);
        token.delegate(actor);
        vm.stopPrank();
    }

    function testWorkflow() public {
        vm.startPrank(actor);
        address[] memory t = new address[](1);
        t[0] = address(delay);
        uint256[] memory v = new uint256[](1);
        bytes[] memory d = new bytes[](1);
        d[0] = abi.encodeCall(delay.updateDelay, (2 days));
        uint256 id = gov.propose(t, v, d, "Increase delay");
        vm.roll(block.number + 2);
        gov.castVote(id, 1);
        vm.roll(block.number + 101);
        bytes32 h = keccak256("Increase delay");
        gov.queue(t, v, d, h);
        vm.expectRevert();
        gov.execute(t, v, d, h);
        vm.warp(block.timestamp + 1 days);
        gov.execute(t, v, d, h);
        assertEq(delay.getMinDelay(), 2 days);
        vm.stopPrank();
    }

    function testFuzzDelegate(address to) public {
        vm.startPrank(actor);
        vm.assume(to != address(0));
        token.delegate(to);
        assertEq(token.getVotes(to), 1e24);
    }

    function invariantAccounting() public view {
        assertTrue(token.totalSupply() == 1e24);
    }
}
