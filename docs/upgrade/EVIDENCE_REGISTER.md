# Evidence Register

| Evidence | Location | Status |
|---|---|---|
| Unit tests | `make unit` console, 42 tests | PASS |
| Directed baseline | `results/directed/regression_summary.json` | PASS |
| Example baseline | `results/examples/regression_summary.json` | PASS |
| 8-bit sequential | `results/sequential/w8/sequential_summary.json` | PASS, 200/200 |
| 16-bit sequential | `results/sequential/w16/sequential_summary.json` | PASS, 200/200 |
| 32-bit sequential | `results/sequential/w32/sequential_summary.json` | PASS, 200/200 |
| Verilator/advanced | Not run locally | NOT RUN |
| Yosys synthesis | Stage 3A synthesis regression; see `docs/upgrade/stage3a/STAGE3A_SYNTHESIS_REGRESSION.md` | PASS, reported widths 8/16/32 |
| Z3 formal | Recovered with YoWASP Yosys 0.71 and Z3 5.4.2; see Stage 4 reports | Available; status is property-scoped |
| Stage 2 independent 8-bit arithmetic | `docs/upgrade/stage2/audit_results/arithmetic_w8_report.json` | FAIL — 49,216 SHL mismatches |
| Stage 2 16-bit arithmetic | `docs/upgrade/stage2/audit_results/arithmetic_w16_report.json` | FAIL — SHL mismatches |
| Stage 2 32-bit arithmetic | `docs/upgrade/stage2/audit_results/arithmetic_w32_report.json` | FAIL — SHL mismatches |
| Stage 2 exhaustive 8-bit divider | `docs/upgrade/stage2/audit_results/divider_w8_report.json` | PASS — 65,536/65,536 |
| Stage 2 10k sequential transactions | `results/sequential/w8`, `w16`, `w32` | PASS — 10,000/10,000 each |

Baseline source hashes are recorded in `docs/upgrade/RESEARCH_STATE.md` and session evidence. The upgrade RTL hashes are present in sequential reports.

## Stage 3A register

| Evidence | Location | Status |
|---|---|---|
| Pre-repair snapshots | `docs/upgrade/stage3a/pre_repair/` | PRESERVED |
| Pre/post arithmetic logs | `docs/upgrade/stage3a/evidence/regression/` | PASS/FAIL as labeled |
| Sequential SHL audit | `docs/upgrade/stage3a/evidence/sequential_shl/` | PASS |
| Formal SAT logs | `docs/upgrade/stage3a/evidence/formal/` | PROVEN / COUNTEREXAMPLE as labeled |
| Yosys synthesis logs | `docs/upgrade/stage3a/evidence/synthesis/` | PASS |
| Stage 3A bundle | `docs/upgrade/stage3a/STAGE3A_EVIDENCE_BUNDLE.zip` | TO BE HASHED |

## Stage 4A register

| Evidence | Location | Status |
|---|---|---|
| Production fingerprints | `docs/upgrade/stage4a/evidence/source_fingerprints.txt` | PASS |
| WIDTH=8 post-repair SAT | `docs/upgrade/stage4a/evidence/pilots/post_repair_width8_sat.log` | PROVEN |
| WIDTH=8 execution pilot | `docs/upgrade/stage4a/evidence/pilots/execution_unit_w8/run.log` | BOUNDED_PASS depth40 |
| BMC qualification | `docs/upgrade/stage4a/evidence/qualification/smtbmc_smoke/run.log` | PASS |
| K-induction positive | `docs/upgrade/stage4a/evidence/qualification/induction_pass/run.log` | PROVEN |
| K-induction negative | `docs/upgrade/stage4a/evidence/qualification/induction_fail/run.log` | COUNTEREXAMPLE induction only |
| Cover witness qualification | Not independently executed | NOT_RUN |
| 16/32 pilot | Not executed | NOT_RUN |
| Counterexample replay | Utility present; reachable replay pending | NOT_RUN |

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

## Later operation-level formal results

| Evidence | Location | Status |
|---|---|---|
| Nonzero divider operation | `docs/upgrade/stage4b5a_r6/DIVIDER_R6_CONSTRUCTIVE_PROOF.md` | PASS, scoped uninterrupted operation; widths 8/16/32 |
| Divider residual obligations | `docs/upgrade/stage4b5a_r6/DIVIDER_R6_RESIDUAL_OBLIGATIONS.md` | Reset/resume, complete DIV0, replay, mutation, and global protocol work remain |
| Multiplication response operation | `docs/upgrade/stage4b5b_r1/MULTIPLICATION_R1_FINAL_PROOF.md` | PASS, one accepted unsigned MUL request; widths 8/16/32 |
| Multiplication residual obligations | `docs/upgrade/stage4b5b_r1/MULTIPLICATION_R1_RESIDUAL_OBLIGATIONS.md` | Arbitrary sequencing and mixed-opcode protocol composition remain |
| Complete execution-unit protocol | `docs/upgrade/stage4b4/STAGE4B4_RESIDUAL_OBLIGATIONS.json` | NOT CLOSED; conservation UNKNOWN and end-to-end BLOCKED |
