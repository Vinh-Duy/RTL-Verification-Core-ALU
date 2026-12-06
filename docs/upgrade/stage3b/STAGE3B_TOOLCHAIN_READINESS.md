# Stage 3B — Toolchain Readiness

## Environment

- OS: Darwin
- CPU: x86_64
- Icarus iverilog/vvp: operational.
- Isolated Python venv: YoWASP Yosys 0.71 operational.
- Z3 Python package: z3-solver 5.5.0 operational install; no CLI executable `z3` was present in base PATH.
- Verilator: unavailable.
- SymbiYosys/SBY: unavailable in base environment; not part of the isolated Yosys recovery.

## Formal readiness

Positive and negative Yosys SAT properties were recovered and passed. Combinational WIDTH=8 arithmetic equivalence is executable. Comprehensive sequential formal verification is **BLOCKED** until SBY or another validated sequential proof backend is operational with positive and negative controls.
