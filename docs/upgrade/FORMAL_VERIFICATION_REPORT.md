# Formal Verification Report

> Historical initial toolchain snapshot. Its local “not run” status below predates the recovered Stage 4A–4B.5 campaigns.

At that snapshot, Yosys and Z3 executables were unavailable and no formal proof status was claimed for the planned transaction-conservation, response-stability, reset, divider, divide-by-zero, and arithmetic properties.

## Later scoped results

- Standalone combinational arithmetic equivalence: Yosys SAT reports 24/24 opcode/width checks passing for widths 8, 16, and 32.
- Nonzero divider operation: Stage 4B.5A-R6 reports BMC and k-induction passes at widths 8, 16, and 32 for the uninterrupted accepted-operation scope.
- Multiplication response: Stage 4B.5B-R1 reports a scoped result for one accepted unsigned MUL request at widths 8, 16, and 32; its reset-based checks are bounded to depth 4.
- These results do not prove arbitrary multi-transaction protocol correctness, reset/resume, complete divide-by-zero behavior, or hosted CI. Transaction conservation remains UNKNOWN in the Stage 4B.4 report.

See the linked stage reports and residual-obligation documents in [HANDOFF.md](HANDOFF.md) for exact assumptions and proof boundaries.
