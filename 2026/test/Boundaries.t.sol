// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/Assembly.sol";
import "forge-std/Test.sol";

contract Boundaries is Test {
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

    function testCancel() public {
        vm.startPrank(actor);
        address[] memory t = new address[](1);
        t[0] = address(delay);
        uint256[] memory v = new uint256[](1);
        bytes[] memory d = new bytes[](1);
        d[0] = abi.encodeCall(delay.updateDelay, (2 days));
        uint256 id = gov.propose(t, v, d, "Increase delay");
        assertTrue(gov.proposalNeedsQueuing(id));
        gov.cancel(t, v, d, keccak256("Increase delay"));
        assertEq(uint256(gov.state(id)), uint256(IGovernor.ProposalState.Canceled));
        vm.expectRevert();
        gov.relay(actor, 0, "");
    }

    function testClock() public view {
        assertEq(gov.votingDelay(), 1);
        assertEq(gov.votingPeriod(), 100);
        assertEq(gov.timelock(), address(delay));
    }
}
