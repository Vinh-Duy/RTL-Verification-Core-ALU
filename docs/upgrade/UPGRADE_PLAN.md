# Upgrade Plan

Status: implementation in progress.

## Scope

1. Preserve the legacy 8-bit ALU and adder.
2. Add validated parameterized arithmetic at widths 8, 16, and 32.
3. Add a single-outstanding ready/valid execution unit with a restoring divider.
4. Add transaction, protocol, reset, backpressure, formal, mutation, synthesis, and documentation flows.

## Dependency order

- Baseline audit and reproduction.
- Parameterized arithmetic core.
- Sequential execution unit.
- Sequential simulation and independent scoring.
- Formal properties and counterexample review.
- Mutation and synthesis campaigns.
- Adversarial acceptance and handoff.
