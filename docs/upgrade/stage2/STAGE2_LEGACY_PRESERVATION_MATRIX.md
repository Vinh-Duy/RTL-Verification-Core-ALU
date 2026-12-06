# Stage 2 Legacy Preservation Matrix

| Acceptance requirement | Evidence | Verdict |
|---|---|---|
| 45 Python/unit tests | `make unit` | PASS |
| Directed regression | `make test`, 116 checks, seed 202608 | PASS |
| Example regressions | adder, flat ALU, four-state | PASS |
| Exhaustive known-binary | 524,288/524,288, 142/142 coverage | PASS |
| Legacy source unchanged | `rtl/alu_8bit.sv` not modified by Stage 2 | PASS |
| Historical evidence source snapshot | HEAD remains dc5c792; no historical evidence overwritten | PASS |
| Original formal/mutation/advanced campaigns | Yosys/Verilator recovery in progress | BLOCKED/NOT RUN locally |
