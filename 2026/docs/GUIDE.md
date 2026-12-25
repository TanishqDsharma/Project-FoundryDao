# From proposal to execution

The timelock grants proposer, canceller and executor roles to the governor. The original deployer renounces timelock administration. Anyone with the necessary proposal rights can submit target, value and calldata arrays. Preserve their exact order and the original description.

Votes use the proposal snapshot. A yes majority and quorum lead to a queued operation. Voting delay and period count blocks, while the timelock counts seconds. The workflow changes the delay through a call from the timelock to itself.

## Local walkthrough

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

## Contract reference

### `votingDelay`

Delay before the snapshot in blocks.

~~~solidity
function votingDelay() public pure override returns (uint256)
~~~

### `votingPeriod`

Duration in blocks.

~~~solidity
function votingPeriod() public pure override returns (uint256)
~~~

## Reproduce verification

Use `forge test --match-contract Boundaries -vvvv` for edge cases and `forge test --match-contract Suite` for the complete workflow, fuzz cases and invariants. Run `forge coverage` and inspect the row for `src/Assembly.sol`. The combined total also includes dependency code. A passing invariant only checks the property written in the test over the generated calls.

Local verification used Forge 1.3.5 and Solidity 0.8.30 with the Cancun EVM and 200 optimizer runs. The configuration targets Solidity 0.8.39. Regenerate gas measurements with `forge snapshot` when changing the compiler.

## Continuous integration configuration

The following workflow is provided for review. It is inactive until installed at `.github/workflows/portfolio.yml` in the repository root.

~~~yaml
name: Portfolio checks
on: [push, pull_request]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: false
      - uses: foundry-rs/foundry-toolchain@v1
        with:
          version: v1.11.0
      - run: |
          if [ -d 2026 ]; then cd 2026; fi
          make deps check demo
          forge test --gas-report
          forge coverage
~~~
