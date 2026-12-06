# Stage 3A — Regression Report

## Arithmetic

| Width | Test | Pre-repair | Post-repair |
|---|---|---:|---:|
| 8 | exhaustive known-binary SHL/arithmetic | FAIL, 49,216 mismatches / 524,288 | PASS, 524,288/524,288 |
| 16 | structured arithmetic | FAIL, 119 mismatches in historical suite | PASS, 2376/2376 |
| 32 | structured arithmetic | FAIL, 114 mismatches in historical suite | PASS, 2376/2376 |

Post-repair SHL is 65,536/65,536 for all WIDTH=8 operand pairs.

## Legacy

Legacy unit, random, regression, exhaustive, and negative-control suites were run after repair. The legacy exhaustive suite passed 524,288/524,288. Legacy source stayed at HEAD and was not modified.

## Sequential

- WIDTH=8: 10,000/10,000 PASS.
- WIDTH=16: 10,000/10,000 PASS.
- WIDTH=32: 10,000/10,000 PASS.
- Sequential exhaustive WIDTH=8 SHL: 65,536/65,536 PASS.
- Sequential WIDTH=16 SHL boundaries: 310/310 PASS.
- Sequential WIDTH=32 SHL boundaries: 566/566 PASS.
- Backpressure pulses and reset interruption were exercised by the transaction bench.

## Divider

- WIDTH=8: 65,536/65,536 PASS.
- WIDTH=16: 2209/2209 PASS.
- WIDTH=32: 9025/9025 PASS.

## Negative controls

Existing wrong-add and unknown-add mutations were rejected. The Stage 2 malformed-vector, stale-result, and wrong-arithmetic controls were also rejected.
