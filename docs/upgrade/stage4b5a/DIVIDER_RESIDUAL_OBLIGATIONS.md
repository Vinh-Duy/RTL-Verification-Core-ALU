# Stage 4B.5A — Residual Obligations

## Remaining dependencies

1. Direct Yosys elaboration/netlist extraction of `execution_unit.sv` for WIDTH=8, 16, and 32. Yosys was not present and the source-build attempt was stopped due to unavailable macOS formula support/build duration.
2. SBY or Yosys-SAT unbounded induction of the four-state/invariant transition. The Z3 checks discharge local recurrence relations but do not discharge the complete clock-by-clock production induction.
3. A production initialization-to-final-state composition at exact count WIDTH-1, including final quotient/remainder forwarding and Euclidean uniqueness.
4. Reset interruption and recovery from arbitrary divider state.
5. An independent semantic mutant campaign that produces genuine VCD or Icarus witness files. The archived 15-mutant campaign consists of SBY setup/source-path failures and is not a kill set.
6. Existing unrelated obligations remain: sequential multiplier forwarding, end-to-end transaction composition, protocol depth32 closure, and historical width8 protocol conservation induction.

## Explicitly not claimed

- No unconditional production operation theorem.
- No end-to-end division transaction correctness theorem.
- No claim that historical bounded checks prove unbounded correctness.
- No claim that the Icarus replay examples prove all operand values.
