# Stage 4B.5A-R4 — Corrected Divider Formal Closure

## Final verdict

**PARTIAL — VALID ACTUAL-WIDTH LOCAL PRODUCTION-CONNECTED PROOFS; OPERATION-LEVEL CLOSURE REMAINS UNRESOLVED.**

## Width/elaboration matrix

| Obligation | Requested/Actual WIDTH 8 | Requested/Actual WIDTH 16 | Requested/Actual WIDTH 32 |
|---|---|---|---|
| Quotient transition | PASS BMC + k-induction | PASS BMC + k-induction | PASS BMC + k-induction |
| Combined transition | PASS BMC + k-induction | PASS BMC + k-induction | BMC PASS depth36; induction UNKNOWN/unfinished |
| Dividend representation | NOT ESTABLISHED | NOT ESTABLISHED | NOT ESTABLISHED |
| Initialization/capture | PASS transition | PASS transition | PASS transition |
| Range preservation | NOT ESTABLISHED | NOT ESTABLISHED | NOT ESTABLISHED |
| Width safety | PARTIAL transition only | PARTIAL transition only | PARTIAL transition only |
| Exact termination | NOT ESTABLISHED | NOT ESTABLISHED | NOT ESTABLISHED |
| Final quotient/remainder forwarding | PASS transition | PASS transition | PASS BMC depth36 |
| Euclidean correctness | NOT ESTABLISHED | NOT ESTABLISHED | NOT ESTABLISHED |
| Divide-by-zero/reset | PASS BMC | PASS BMC | PASS BMC |
| `>=`→`>` mutation | Reachable counterexample step4 | Reachable counterexample step4 | Reachable counterexample step4 |
| Witness replay | Directed Icarus only | Directed Icarus only | Directed Icarus only |

## Mandatory parameter correction

The R3 defect was corrected using `chparam -set WIDTH` and explicit top parameter override. Independent validation confirms:

- WIDTH=8: req_a 8, resp_result 16
- WIDTH=16: req_a 16, resp_result 32
- WIDTH=32: req_a 32, resp_result 64

The WIDTH=32 RTLIL log explicitly contains `$paramod...WIDTH=32` and SMT2 declarations for 32-bit req_a/req_b and 64-bit resp_result.

## Negative controls

Three synthetic F016 controls are rejected by the elaboration validator:
1. Requested WIDTH=32 with an 8-bit model.
2. An actual WIDTH=8 model labelled WIDTH=16.
3. An inconsistent response width.

## Mutation and replay status

The isolated actual-RTL `>=`→`>` mutant elaborated and produced genuine reachable step-4 counterexamples at 8, 16 and 32. Race-free Icarus tests reproduce production/mutant differences but are explicitly directed reproduction, not formal-witness replay.

The remaining R4 unresolved obligations are listed separately. No operation-level correctness, Euclidean uniqueness, or exact termination claim is made.
