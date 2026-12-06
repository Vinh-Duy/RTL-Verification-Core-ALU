# Stage 4B.5B — Production-Connected Sequential Multiplication

## Verdict

**PARTIAL — VALID LOCAL MULTIPLICATION PROOF PROGRESS.**

## Milestone

The WIDTH=8 registered multiplication response property passes both BMC depth 12 and k-induction depth 20 against the observed production execution unit.

The isolated upper-truncation mutant is applied to the registered `3'd2` response assignment. The same property produces genuine step-3 counterexamples at WIDTH=8, 16 and 32.

Race-free Icarus replay:

- 8: production 15984, mutant 112.
- 16: witness operands `0xc540 * 0x437d`; independent product `0x34001040`, low 16 `0x1040`.
- 32: witness operands `0x71db682c * 0x01200005`; independent product `0x8016d76ac908dc`, full 64-bit result has low 32 `0x6ac908dc`.

## Actual-width matrix

| Result | WIDTH=8 | WIDTH=16 | WIDTH=32 |
|---|---|---|---|
| Actual elaboration req_a/resp_result | 8 / 16 | 16 / 32 | 32 / 64 |
| Accepted registered result | PASS BMC + k-induction | PASS depth-2 BMC; k-induction not claimed | PASS depth-2 BMC; k-induction not claimed |
| Response availability | PASS local transition | PASS depth-2 local transition | PASS depth-2 local transition |
| Backpressure stability | PASS WIDTH=8 | local harness included; BMC horizon 2 | local harness included; BMC horizon 2 |
| Standalone multiplier component | 24/24 historical Yosys-SAT context; MUL proven | MUL proven | MUL proven |
| Upper truncation mutant | Counterexample step3 | Counterexample step3 | Counterexample step3 |
| Witness replay | Exact 222*72 reproduction | Actual witness operand replay | Actual witness operand replay |
| Full universal local transition | PASS WIDTH=8 | NOT ESTABLISHED as unbounded proof | NOT ESTABLISHED as unbounded proof |

## Scope

The production source hash is `794d2b735a26b4048b9577313578f4824ea411c1bce6599ea1a262bc7ba241a0`. The registered response path is the actual `req_a * req_b` multiplication assignment in the IDLE-to-RESPONSE branch. The observed copy changes only output instrumentation and does not alter control or datapath.

The historical standalone `alu_parametric` Stage 4B.2 MUL proofs are retained as a separate trusted component, but not relabeled as a direct execution-unit operation proof.

Global mixed-opcode transactions, arbitrary response backpressure termination, and protocol conservation remain separate obligations.
