# Decision Log

| ID | Decision | Rationale |
|---|---|---|
| D1 | Retain `alu_8bit.sv` unchanged | Preserve the legacy public interface and historical evidence. |
| D2 | Add parameterized core instead of modifying legacy DUT | Separates upgrade work and compatibility baselines. |
| D3 | Use a single outstanding transaction | Avoids reordering and simplifies protocol conservation. |
| D4 | Reset flushes outstanding requests and responses | Makes reset behavior deterministic and testable. |
| D5 | Keep request acceptance in IDLE only | Prevents busy-request capture and illegal simultaneous ownership. |
| D6 | Implement restoring division in the execution state | Avoids combinational `/` and `%` in the sequential datapath. |
| D7 | Report quotient low and remainder high in a 2*WIDTH response | Gives both division outputs while retaining a uniform response width. |
| D8 | Repair only parameterized SHL expression | The reproduced defect was operand-width truncation before zero extension; no adjacent production defect was independently demonstrated. |
| D9 | Preserve upgraded DIV `{remainder, quotient}` contract | Legacy DIV quotient-only behavior remains unchanged in legacy RTL, while the upgraded core and execution unit retain quotient/remainder payload layout. |
| D10 | Exclude upgraded DIV from legacy compatibility SAT proof | A full opcode miter found the intentional legacy/upgraded DIV representation difference; the repaired compatibility property proves all non-DIV opcodes. |

## Stage 3B — Independent acceptance (2026-12-05)

- STAGE2-F001 is closed; the preserved RTL reproduced 49,216 mismatches and the repair passes 524,288 WIDTH=8 cases.
- Historical bundles and pre/post source hashes were preserved and matched.
- Sequential and divider simulation campaigns passed in Icarus; SBY-style sequential formal verification remains blocked by toolchain availability.
- Overall Stage 3B verdict: **PASS** for repair scope.
- Stage 4 verdict: **CONDITIONAL GO** for combinational and simulation activities, with sequential proofs blocked until a backend is validated.

## Stage 4A — Formal toolchain and readiness (2026-12-05)

- D11: Recover SBY using YoWASP Yosys executable aliases plus the native Z3 executable; do not classify the unsupported `-s yowasp-yosys-smtbmc` spelling as a valid solver backend.
- D12: Qualify bounded and induction modes separately using positive and negative controls.
- D13: Retain Stage 4A as `CONDITIONAL GO`/`LIMITED FORMAL EXECUTION` because cover witnesses, complete production negative controls, 16/32 pilots, and replay remain incomplete.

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
