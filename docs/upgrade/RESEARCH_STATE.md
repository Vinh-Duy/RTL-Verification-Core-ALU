# Research State

## Baseline

- Repository HEAD was `dc5c792` on `main`, with a clean working tree before this upgrade.
- Icarus Verilog 13.0 and Python 3.10.11 are available locally.
- Verilator, Yosys, and Z3 are not currently available locally.
- 42 unit tests pass.
- Directed regression passed 116/116 checks with 130/142 custom coverage bins.
- Example regressions passed for adder, flat ALU, and four-state ALU benches.

## Implemented upgrade

- `rtl/alu_parametric.sv`: parameterized arithmetic core for WIDTH=8,16,32.
- `rtl/execution_unit.sv`: single-outstanding ready/valid unit with iterative restoring division.
- `tb/tb_execution_unit.sv`: transaction-level reset and backpressure bench.
- `verification/sequential_model.py`: independent arithmetic oracle.
- `scripts/run_sequential.py`: Icarus transaction runner for 8/16/32-bit widths.

## Stage 2 independent audit

- 524,288 exhaustive 8-bit parameterized arithmetic combinations found SHL defects in `alu_parametric.sv`.
- 65,536 8-bit division pairs and 16/32 boundary suites passed.
- 10,000 transaction regressions per width passed.
- Legacy 524,288-case exhaustive suite passed unchanged.
- Production RTL was not modified during Stage 2.
- Overall audit status: FAIL due to STAGE2-F001.

## Next

- Complete formal reports and mutation/synthesis status classification.
- Extend CI with sequential regression and width matrix where tools are available.
- Perform final adversarial audit and preserve evidence.

## Stage 3A repair state

- Initial HEAD: `dc5c792b602c7b476c98d3b6678ae47405d81c37`.
- Historical Stage 2 ZIP verified intact and SHA-256 matched `47f98499e4284e8f9743738213423c9b2abd662697b06e4bd1114f242a880873`.
- STAGE2-F001 reproduced before repair: 49,216/524,288 WIDTH=8 mismatches; 16/32 structured suites also failed only in SHL.
- Minimal repair applied to `rtl/alu_parametric.sv`: shift a 2*WIDTH-extended operand.
- Post-repair WIDTH=8 exhaustive arithmetic: 524,288/524,288 PASS.
- Sequential 10,000/10,000 passed at 8/16/32; directed exhaustive SHL passed 65,536 at 8 and boundary matrices passed at 16/32.
- Divider regressions remained PASS.
- Yosys 0.71 and Z3 5.4.2 were recovered for SAT and synthesis. Verilator remains unresolved.

## Stage 4A formal-toolchain recovery state

- Recovered SBY/BMC and k-induction execution using YoWASP Yosys 0.71, conventional executable aliases, and Z3 5.4.2.
- Positive BMC, positive k-induction, negative k-induction, and post-repair WIDTH=8 Yosys SAT controls executed.
- WIDTH=8 execution-unit bounded pilot passed depth 40 (through step 39).
- WIDTH=16/32 pilots, complete ghost model, cover witness qualification, negative control suite, and counterexample replay remain incomplete.
- No production RTL was modified during Stage 4A.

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

- Stage 4B.5A-R6 reports BMC and k-induction passes for the uninterrupted nonzero divider operation at widths 8, 16, and 32. The report composes production-connected transition premises with the arithmetic range and Euclidean recurrence argument; it explicitly excludes arbitrary protocol sequencing, reset/resume, and complete divide-by-zero acceptance.
- Stage 4B.5B-R1 reports multiplication response correctness for one accepted unsigned MUL request at widths 8, 16, and 32. Reset-based checks are depth 4; the local transition result is scoped to the MUL response assignment and hold behavior.
- These operation-level results do not discharge the Stage 4B.4 transaction-conservation UNKNOWN or establish complete execution-unit protocol correctness. See the final proof and residual-obligation reports under `stage4b5a_r6/` and `stage4b5b_r1/`.
- Formal tools were recovered earlier in Stage 4A: YoWASP Yosys 0.71, SBY/BMC, and Z3 5.4.2. Verilator and hosted CI results remain separate and are not inferred from these local runs.
