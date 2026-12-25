# Assembly

Delegated ERC-20 balances are checkpointed by block. Proposals wait one block before a 100-block vote. Four percent quorum and a majority are required before the one-day timelock. The deployer relinquishes timelock administration.

**Unaudited educational build. Use a disposable Anvil chain only.**

## Run locally

Use Bash with Git, Make and Foundry. The CI target is Foundry 1.11.0 and solc 0.8.39. Run these commands from the directory containing this README.

```sh
make deps
make check
make demo
forge test --gas-report
forge coverage
```

Run `anvil` in a second terminal on its default port. Use `make local` to send the demonstration transactions from its first unlocked account. The demo creates a fresh deployment on each run. Never point it at a public endpoint.

## Architecture

```mermaid
flowchart LR
  User --> Assembly
  Assembly --> Accounting["Snapshot votes"]
  Accounting --> Result["Queued operations"]
```

A million voting units require 40,000 units for quorum. Queue by description hash after voting closes and execute after the delay.

## Verification

The workflow test executes the scripted scenario and checks resulting balances or state transitions. The fuzz suite runs 1,000 cases. The invariant suite checks the following property after randomized calls.

```solidity
token.totalSupply()==1e24
```

See [the walkthrough](docs/GUIDE.md) for call order and the generated interface reference. [Review trust assumptions](SECURITY.md) before adapting any contract.
