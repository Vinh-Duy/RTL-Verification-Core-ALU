# Stage 3B — Final Independent RTL Repair Acceptance

## Verdict

**STAGE3B_ACCEPTANCE: PASS** for repair scope, arithmetic, sequential simulation, divider simulation, evidence preservation, and independent simulation; **CONDITIONAL GO** for Stage 4 formal execution only after a complete SBY or equivalent sequential proof backend is validated.

## Repair closure

STAGE2-F001 is **CLOSED**. The preserved pre-repair RTL reproduced the exact `A=0x02, B=0x07, SHL` failure and 49,216/524,288 mismatches. The post-repair RTL passed all 524,288 binary combinations. Independent Yosys SAT found a pre-repair counterexample and no post-repair counterexample in the non-DIV compatibility miter.

## Gate summary

| Gate | Result |
|---|---|
| STAGE2-F001 repair closure | PASS |
| Arithmetic correctness | PASS |
| Sequential protocol | PASS (Icarus simulation) |
| Divider regression | PASS (Icarus simulation) |
| Sequential discrepancy closure | PASS |
| Verification infrastructure integrity | PASS |
| Formal arithmetic proof scope | PASS (combinational WIDTH=8 non-DIV) |
| Synthesis regression | PASS (elaboration/check/synthesis) |
| Historical evidence preservation | PASS |
| Toolchain readiness | CONDITIONAL/BLOCKED for SBY sequential formal |
| Overall Stage 3B | PASS |
| Stage 4 execution readiness | CONDITIONAL GO |

## Scope boundaries

The result proves the repair and executable behavior in this environment. It does not prove sequential temporal properties or a full-domain WIDTH=16/32 formal equivalence. DIV remains excluded from legacy compatibility proofs because the upgraded response is `{remainder, quotient}` rather than legacy quotient-only output.
