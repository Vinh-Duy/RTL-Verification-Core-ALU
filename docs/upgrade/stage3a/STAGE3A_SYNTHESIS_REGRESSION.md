# Stage 3A — Synthesis Regression

## Post-repair synthesis

YoWASP Yosys 0.71 successfully synthesized `rtl/alu_parametric.sv` and `rtl/execution_unit.sv` at WIDTH=8, 16, and 32.

- Parameterized core: no latch inferred; $div=1 and $mod=1 remain in each standalone arithmetic core, from required DIV/remainder functionality.
- Execution unit: no latch inferred and no `$div` or `$mod` cells in the synthesized reachable execution-unit hierarchy.
- Full hierarchical logs are preserved in `evidence/synthesis/`.

## Interpretation

Standalone parameterized DIV and MOD operators are required for its arithmetic contract and remain visible. The execution unit's iterative divider avoids combinational `/` and `%` operations in its reachable datapath. Generic Yosys cell statistics are not claimed as silicon area measurements.
