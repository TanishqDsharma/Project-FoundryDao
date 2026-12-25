// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/governance/extensions/GovernorCountingSimple.sol";
import "@openzeppelin/contracts/governance/extensions/GovernorVotesQuorumFraction.sol";
import "@openzeppelin/contracts/governance/extensions/GovernorTimelockControl.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Votes.sol";
import "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import "@openzeppelin/contracts/governance/utils/IVotes.sol";
import "@openzeppelin/contracts/governance/TimelockController.sol";
import "@openzeppelin/contracts/governance/extensions/GovernorVotes.sol";
import "@openzeppelin/contracts/governance/Governor.sol";
/// @notice Delegated ERC-20 balances are checkpointed by block. Proposals wait one block before a 100-block vote. Four percent quorum and a majority are required before the one-day timelock. The deployer relinquishes timelock administration.

contract Ballot is ERC20Votes {
    constructor() ERC20("Ballot", "VOTE") EIP712("Ballot", "1") {
        _mint(msg.sender, 1000000 ether);
    }
}
/// @notice Self-governed execution queue with delegated voting power.

contract Assembly is Governor, GovernorCountingSimple, GovernorVotesQuorumFraction, GovernorTimelockControl {
    constructor(IVotes votes_, TimelockController queue_)
        Governor("Assembly")
        GovernorVotes(votes_)
        GovernorVotesQuorumFraction(4)
        GovernorTimelockControl(queue_)
    {}
    /// @notice Delay before the snapshot in blocks.

    function votingDelay() public pure override returns (uint256) {
        return 1;
    }
    /// @notice Duration in blocks.

    function votingPeriod() public pure override returns (uint256) {
        return 100;
    }
    /// @inheritdoc Governor

    function state(uint256 id) public view override(Governor, GovernorTimelockControl) returns (ProposalState) {
        return super.state(id);
    }
    /// @inheritdoc Governor

    function proposalNeedsQueuing(uint256 id) public view override(Governor, GovernorTimelockControl) returns (bool) {
        return super.proposalNeedsQueuing(id);
    }

    function _queueOperations(uint256 id, address[] memory t, uint256[] memory v, bytes[] memory d, bytes32 h)
        internal
        override(Governor, GovernorTimelockControl)
        returns (uint48)
    {
        return super._queueOperations(id, t, v, d, h);
    }

    function _executeOperations(uint256 id, address[] memory t, uint256[] memory v, bytes[] memory d, bytes32 h)
        internal
        override(Governor, GovernorTimelockControl)
    {
        super._executeOperations(id, t, v, d, h);
    }

    function _cancel(address[] memory t, uint256[] memory v, bytes[] memory d, bytes32 h)
        internal
        override(Governor, GovernorTimelockControl)
        returns (uint256)
    {
        return super._cancel(t, v, d, h);
    }

    function _executor() internal view override(Governor, GovernorTimelockControl) returns (address) {
        return super._executor();
    }
}
