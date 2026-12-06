# Stage 4B.5A-R5 — Divider Final Proof Status

## Final verdict

**PARTIAL — VALID PRODUCTION-CONNECTED LOCAL AND INVARIANT PROGRESS; EUCLIDEAN OPERATIONAL CLOSURE NOT ESTABLISHED.**

## WIDTH=32 proof recovery

The R4 WIDTH=32 combined proof is now reconciled as a composed k-induction result:

- Separate BMC: PASS through step 35, depth 36.
- Induction log: `Temporal induction successful`, `Status: passed`.
- BMC and prove SMT2 hashes are identical: `ef6a049f8...bfb`.
- The corresponding design.il and design_prep.il artifacts are byte-identical.

This establishes the existing 25 assertion scope with compatible model and assumption semantics. It does not establish additional range or representation invariants outside that assertion scope.

## Evidence matrix

| Result | WIDTH=8 | WIDTH=16 | WIDTH=32 |
|---|---|---|---|
| Production quotient transition | PASS BMC/k-induction | PASS BMC/k-induction | PASS BMC/k-induction |
| Active-state invariant | PASS BMC/k-induction | PASS BMC/k-induction | BLOCKED/unfinished |
| Range/trial local assertions | PASS BMC | PASS BMC | NOT COMPLETED |
| Dividend/quotient representation | NOT COMPLETED | NOT COMPLETED | NOT COMPLETED |
| Exact termination | PASS transition premises | PASS transition premises | Composed BMC/induction scope |
| Final forwarding | PASS | PASS | PASS |
| Euclidean correctness | NOT ESTABLISHED | NOT ESTABLISHED | NOT ESTABLISHED |
| Divide-by-zero/reset | PASS BMC | PASS BMC | PASS BMC |
| Mutation sensitivity | Five real mutant kills at WIDTH=8 | Comparison mutant step4 | Comparison mutant step4 |
| Witness replay | Directed Icarus only | Directed Icarus only | Directed Icarus only |

The mathematical recurrence is sound only as a composed argument conditional on the discharged RTL premises; it is not represented as a solver-executed nonlinear proof.
