# Stage 3A — Mutation and Negative Controls

## Semantic mutation campaign

The recovered Yosys/Icarus campaign ran seven legacy-ALU semantic mutants: ADD truncation, SUB truncation, MUL truncation, DIV guard error, DIV rounding, AND sign extension, and wrong SHL amount. All seven were compiled, generated SAT counterexamples, and were rejected by simulation replay.

Status: 7 killed, 0 equivalent, 0 fail, 0 unknown, 0 timeout.

## Stage 3A SHL controls

- Pre-repair parameterized RTL rejected the exact `0x02 << 7` vector and 49,216 WIDTH=8 combinations.
- Post-repair RTL passes the exhaustive arithmetic and sequential SHL suites.
- A pre-repair compatible-miter SAT counterexample was found and independently validated.
- Post-repair compatible-miter SAT proof succeeds for non-DIV opcodes.

## Negative controls

Rejected controls include wrong expected arithmetic, malformed vectors, stale/missing response files, wrong ADD, and unknown-X ADD behavior. Missing transactions and duplicate response counts are detected as report failures by the sequential harness.

## Limitation

This campaign does not claim that future comprehensive mutation campaigns, every possible fault, or full sequential formal correctness have been achieved.
