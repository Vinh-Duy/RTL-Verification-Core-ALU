# Stage 3A — Toolchain Status

| Tool | Status | Evidence |
|---|---|---|
| Icarus iverilog/vvp 13.0 | OPERATIONAL | Arithmetic, legacy, sequential, divider, and mutation simulation |
| YoWASP Yosys 0.71 | RECOVERED | SAT proofs and synthesis |
| Z3 5.4.2 CLI | OPERATIONAL | Formal solvers; command reports 5.4.2 |
| Python Z3 5.4.2 | OPERATIONAL | Installed package |
| SymbiYosys | NOT_REPRODUCED | PyPI wrapper unavailable; user-level YoWASP package provides yowasp-sby entry point but no complete solver environment was validated |
| Verilator | NOT_REPRODUCED | Not present initially; official Homebrew source-install attempt remained an environment setup action and no repository-required Verilator validation was completed |

Yosys and Z3 recovery were independently validated with passing and failing SAT properties. Verilator remains an unresolved project-level toolchain blocker.
