# Handoff

## State

The parameterized core and sequential execution unit are implemented. The latest recorded local Icarus campaigns pass 200/200 transactions at widths 8, 16, and 32. Formal evidence now includes scoped arithmetic, divider-operation, and multiplication-operation results; it does not establish complete multi-transaction protocol correctness.

## Changed upgrade files

- `rtl/alu_parametric.sv`
- `rtl/execution_unit.sv`
- `tb/tb_execution_unit.sv`
- `verification/sequential_model.py`
- `scripts/run_sequential.py`
- `Makefile`
- `docs/upgrade/*.md`

## Run locally

```sh
make unit
python3 scripts/run_sequential.py --width 8 --count 200 --seed 2026
python3 scripts/run_sequential.py --width 16 --count 200 --seed 2026
python3 scripts/run_sequential.py --width 32 --count 200 --seed 2026
```

## Stage 2 independent audit

- Finding STAGE2-F001: parameterized SHL truncates overflowed result bits.
- Divider exhaustive audit passes; 30,000 sequential transactions pass; legacy suite passes.
- No production repair was applied.
- Formal/synthesis/toolchain recovery remains blocked if tools are not yet operational.

## Outstanding

- Complete formal proof of arbitrary multi-transaction sequencing, transaction conservation, reset recovery, and mixed-opcode protocol composition.
- Complete formal divide-by-zero acceptance and reset/resume witnesses; current divide-by-zero evidence is bounded.
- Finish remaining real-RTL mutation campaigns and historical witness replays.
- Add hosted CI coverage for the new sequential and formal targets; the local reports do not establish a hosted run.
- Run the legacy exhaustive target for final compatibility evidence.

## Stage 3A handoff

- Verdict: REPAIR COMPLETE — READY FOR INDEPENDENT ACCEPTANCE, with formal and Verilator limitations reported separately.
- Production change: only the parameterized SHL branch in `rtl/alu_parametric.sv` was repaired.
- STAGE2-F001 is closed locally; it has not been independently accepted.
- Verilator and complete SBY remain unresolved project-level blockers.
- Independent acceptance requirements are recorded in `docs/upgrade/stage3a/STAGE3B_INDEPENDENT_ACCEPTANCE_REQUIREMENTS.md`.

## Stage 3B handoff

Deliverables and evidence are under `docs/upgrade/stage3b/`. No production RTL was modified by the independent audit. The acceptance verdict is repair-scope PASS and formal sequential readiness CONDITIONAL GO.

## Stage 4A handoff

- SBY/BMC and k-induction are operational with Yosys 0.71, executable aliases, and Z3 5.4.2.
- WIDTH=8 arithmetic SAT and bounded execution-unit pilot artifacts are preserved under `docs/upgrade/stage4a/`.
- The final verdict is CONDITIONAL GO for limited formal execution, not authorization for comprehensive Stage 4B proof.
- Remaining blockers are cover witness qualification, complete ghost transaction model, 16/32 pilots, production mutation controls, and reachable counterexample replay.

## Stage 4A.1 — Formal readiness closure

- Production pilot BMC passed at widths 8, 16, and 32.
- Cover reachability and reachable BMC replay were demonstrated.
- The negative k-induction result was corrected to INDUCTION_STEP_FAILURE with UNKNOWN overall, not a reachable DUT defect.
- Eleven isolated negative controls were generated and executed.
- Comprehensive Stage 4B remains conditional pending complete production property/ghost/cover closure.
- Deliverables are under `docs/upgrade/stage4a_closure/`.

## Stage 4B.1 — Protocol formal verification

- Repaired ghost-model elaboration root cause and executed width 8/16/32 BMC at depth 40.
- Production cover campaigns passed at all widths.
- WIDTH=8 conservation k-induction failed after base-case PASS and remains UNKNOWN.
- Final verdict is CONDITIONAL GO; comprehensive unbounded protocol closure is not authorized.
- Reports and evidence manifest are under `docs/upgrade/stage4b1/`.

## Stage 4B.2 — Arithmetic formal verification

- Standalone Yosys-SAT arithmetic proofs passed for 8/16/32 opcodes ADD/SUB/MUL/DIV/AND/OR/XOR/SHL: 24/24.
- Sequential bounded arithmetic checks passed for ADD/SUB/AND/OR/XOR/SHL and DIV0 at all widths.
- Sequential multiplier checks timed out at all widths.
- Nonzero iterative-divider proof remains deferred to Stage4B3.

## Stage 4B.3 — Restoring-divider verification

- WIDTH8 observed-divider invariant BMC passed depth16.
- WIDTH16 reached step15 and was resource-stopped; no result beyond step15 is claimed.
- WIDTH32 divider proof was not run.
- WIDTH8 divider cover witnesses reached first/intermediate/final/response states.
- 11/15 isolated divider mutants generated reachable BMC violations.
- Unbounded Euclidean quotient/remainder correctness remains unresolved.

## Stage 4B.5 operation-level results

- Stage 4B.5A-R6 reports BMC and k-induction passes for the uninterrupted, accepted, nonzero divider operation at widths 8/16/32. This is not arbitrary protocol or reset/resume closure.
- Stage 4B.5B-R1 reports multiplication response correctness for one accepted unsigned MUL request at widths 8/16/32. Its reset-based depth-4 runs are bounded; the local transition result does not prove arbitrary multi-opcode protocol composition.
- The Stage 4B.4 transaction-conservation result remains UNKNOWN, and its depth-40 protocol checks remain bounded. Overall protocol acceptance is still open.
- Detailed proof boundaries and remaining obligations are in `stage4b5a_r6/` and `stage4b5b_r1/`.
