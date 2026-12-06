# Verification Plan

## Checks

- Independent Python arithmetic oracle for 8/16/32 widths.
- Directed corner vectors and seeded randomized transactions.
- Consecutive single-outstanding transactions.
- Response backpressure stability.
- Reset interruption of a divider transaction.
- Zero-divisor and all opcodes.
- Compile/lint and fail-closed unit tests.

## Temporal model

Accepted requests are not reordered. One response is produced per accepted request except an explicitly documented reset flush. Response transfer requires `resp_valid && resp_ready`.

## Formal plan

Because Yosys/Z3 are unavailable locally, formal checks are NOT RUN in this environment. In CI, properties should cover request acceptance, response transfer, busy backpressure, reset flush, divider completion, and arithmetic corner cases.
