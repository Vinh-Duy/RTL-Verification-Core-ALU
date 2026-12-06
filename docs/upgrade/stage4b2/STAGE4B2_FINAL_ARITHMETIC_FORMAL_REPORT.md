# Stage 4B.2 Final Arithmetic Formal Report

## Verdict

**CONDITIONAL GO — PARTIAL ARITHMETIC FORMAL CLOSURE**

Standalone arithmetic formal equivalence is proven at every supported width and opcode: 24/24 universal Yosys-SAT proofs pass. WIDTH=8/16/32 execution-unit bounded arithmetic checks passed for ADD, SUB, AND, OR, XOR, SHL and divide-by-zero; multiplier sequential checks were not completed, with explicit TIMEOUT classifications. No end-to-end unbounded arithmetic transaction proof is claimed.

## Scope

- Standalone `alu_parametric`: 24 PROVEN.
- Sequential fast/datapath: bounded PASS for ADD/SUB/AND/OR/XOR/SHL and DIV0 at 8/16/32.
- MUL sequential: TIMEOUT, standalone formal multiplication remains PROVEN.
- Nonzero iterative divider: deferred to Stage 4B.3.
