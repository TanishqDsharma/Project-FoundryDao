# Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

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
        
~~~

## Interface notes

@notice Delegated ERC-20 balances are checkpointed by block. Proposals wait one block before a 100-block vote. Four percent quorum and a majority are required before the one-day timelock. The deployer relinquishes timelock administration.
contract Ballot is ERC20Votes {
@notice Self-governed execution queue with delegated voting power.
contract Assembly is Governor, GovernorCountingSimple, GovernorVotesQuorumFraction, GovernorTimelockControl {
@notice Delay before the snapshot in blocks.

- function votingDelay() public pure override returns (uint256) {
@notice Duration in blocks.

- function votingPeriod() public pure override returns (uint256) {
@inheritdoc Governor

- function state(uint256 id) public view override(Governor, GovernorTimelockControl) returns (ProposalState) {
@inheritdoc Governor

- function proposalNeedsQueuing(uint256 id) public view override(Governor, GovernorTimelockControl) returns (bool) {

- function _queueOperations(uint256 id, address[] memory t, uint256[] memory v, bytes[] memory d, bytes32 h)

- function _executeOperations(uint256 id, address[] memory t, uint256[] memory v, bytes[] memory d, bytes32 h)

- function _cancel(address[] memory t, uint256[] memory v, bytes[] memory d, bytes32 h)

- function _executor() internal view override(Governor, GovernorTimelockControl) returns (address) {

## Reproduce measurements

Run forge snapshot to refresh .gas-snapshot. Compare numbers only with the same compiler, optimizer and test inputs. Use forge test -vvvv for per-call event and balance traces.
