# Stage 4B.5C-R5 — Final Protocol Acceptance

## Overall verdict

**PARTIAL — SAMPLED-MODEL UNBOUNDED PROTOCOL AND CONSERVATION ESTABLISHED, WITH CAPTURE-MUTATION/REPLAY VALIDATION DEBT.**

This acceptance is scoped to sampled formal reset/model behavior and directed mixed-opcode/asynchronous Icarus validation. It is not a claim of arbitrary asynchronous hardware timing correctness or of unresolved Stage 4B.5D arithmetic composition.

## Inherited R4 evidence

- Independent audit archive SHA-256: `65613b4c82fded...4e41b978b8c7e`
- Verified payload manifest: 57/57 hashes pass.
- Reproduced SMT2 queries: 27/27 successful under Z3 5.5.0.
- Per width antecedents: 8/8 SAT.
- Fixed division witnesses: 3/3 SAT with 3/3 negated expected paths UNSAT.
- Constructive conservation: established by the independently verified ownership identity and mathematical induction.
- Mixed-opcode active-divider independence: established by independent active-input and stale-payload SMT premises.
- R3 reset-release harness: repaired by removing the ineffective sampling-valid-gated release assertion. Reset asserted/cleared register behavior passed SBY depth 8 at all widths; reset release is established by the independent SMT reset-release theorem, not by the removed assertion.
- Directed asynchronous reset: PASS at WIDTH=8,16,32.

## Mutation matrix

All 30 width-mutant combinations elaborated successfully. Baseline passed all three widths. Across the matrix:

- Genuine semantic violations: 24/27 mutant-width cases (8 mutants at each width).
- Survivors: wrong-opcode-capture and wrong-operand-capture, 2 mutants at each width, because the selected external replay did not expose the captured-register mutation.
- Compilation/setup errors: 0/30.
- Timeout: 0/30.

Killed mutants:

- incorrect ready while busy
- duplicate response
- payload corruption under backpressure
- dropped response
- incorrect reset flushing
- premature division completion
- delayed division completion
- unexpected response

For wrong-operand-capture and wrong-opcode-capture, the replay matrix reached a surviving/insufficient-trigger classification. These require observed-debug or dedicated capture-register properties to make the mutation externally visible; no production or formal defect is inferred.

## Witness replay

Killed mutations were replayed against the matching baseline and mutant under the directed matrix. They are witness-derived simulation replays, not exact external-SMT witness replay.

## Mixed-opcode simulation

PASS at WIDTH=8,16,32:

- all eight opcodes
- MUL/DIV and DIV/MUL
- divide-by-zero
- maximum operands
- long backpressure
- changing inputs while stalled
- early/intermediate/final-style resets
- reset during stalled response
- repeated reset and recovery

## Acceptance table

| Obligation | Verdict |
|---|---|
| Sampled-model universal local transitions | PASS |
| Constructive sampled-model conservation | PASS |
| Mixed-opcode applicability | PASS (independent SMT + Icarus simulation) |
| Exact internal progress | PASS from transition and R6 composition |
| Indefinite backpressure | PASS |
| Reset and release | PASS sampled; directed async PASS |
| Mutation sensitivity | PARTIAL; 24/27 genuine matrix kills, 6 width-survivors |
| Witness replay | PARTIAL; directed replay only |
| Functional mixed-opcode simulation | PASS |
| Arbitrary asynchronous timing | NOT CLAIMED |

## Final protocol acceptance status

**The sampled-model protocol theorem and constructive conservation are established. Mutation and replay obligations are not completely closed: capture mutants need dedicated observed-register properties, and replay remains witness-derived rather than exact formal witness replay.**
