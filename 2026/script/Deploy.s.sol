// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/Assembly.sol";
import "forge-std/Script.sol";

contract Deploy is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        Ballot token = new Ballot();
        TimelockController delay = new TimelockController(1 days, new address[](0), new address[](0), actor);
        Assembly gov = new Assembly(token, delay);
        delay.grantRole(delay.PROPOSER_ROLE(), address(gov));
        delay.grantRole(delay.CANCELLER_ROLE(), address(gov));
        delay.grantRole(delay.EXECUTOR_ROLE(), address(gov));
        delay.renounceRole(delay.DEFAULT_ADMIN_ROLE(), actor);
        token.delegate(actor);
        vm.stopBroadcast();
    }
}

contract LocalDemo is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        Ballot token = new Ballot();
        TimelockController delay = new TimelockController(1 days, new address[](0), new address[](0), actor);
        Assembly gov = new Assembly(token, delay);
        delay.grantRole(delay.PROPOSER_ROLE(), address(gov));
        delay.grantRole(delay.CANCELLER_ROLE(), address(gov));
        delay.grantRole(delay.EXECUTOR_ROLE(), address(gov));
        delay.renounceRole(delay.DEFAULT_ADMIN_ROLE(), actor);
        token.delegate(actor);
        address[] memory t = new address[](1);
        t[0] = address(delay);
        uint256[] memory v = new uint256[](1);
        bytes[] memory d = new bytes[](1);
        d[0] = abi.encodeCall(delay.updateDelay, (2 days));
        uint256 id = gov.propose(t, v, d, "Increase delay");
        vm.stopBroadcast();
    }
}
