# Stage 4B Frozen Execution Protocol

## Universal obligations

P01-P12, R01-R07, T01-T08, A-ADD/SUB/MUL/DIV/AND/OR/XOR/SHL/div-zero, and D01-D12 remain mandatory at widths 8/16/32.

## Permitted with conditional readiness

- Bounded BMC pilots
- Arithmetic SAT pilots
- Reachable cover witnesses
- Negative-control sensitivity runs
- Icarus replay of reachable traces

## Blocked until Stage 4B readiness is restored

- Comprehensive unbounded production proof claims
- Full proof composition based on unexecuted lemmas
- Verilator advanced verification readiness

## Proof dependencies

Environment consistency → ghost reachability → protocol/reset → timing → arithmetic → divider invariant → top-level composition → independent replay.

Timeout policy and source/result hashing remain fail-closed.
