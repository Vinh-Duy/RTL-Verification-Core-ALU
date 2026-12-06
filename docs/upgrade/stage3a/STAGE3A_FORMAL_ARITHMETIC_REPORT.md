# Stage 3A — Formal Arithmetic Report

## Toolchain

YoWASP Yosys 0.71 was recovered from the user Python environment and used for SAT. Z3 5.4.2 CLI was also present. SymbiYosys remained a project-level blocker for PSS/SBY workflows, and Verilator was still unavailable at initial formal validation.

## Legacy and parameterized SHL compatibility

- Pre-repair: a compatible-miter counterexample was found for `a=0x10`, `b=0xac`, opcode=SHL. The legacy result is `0x0100`; the pre-repair parameterized result is `0x0000`.
- Post-repair: Yosys SAT reported `no model found: SUCCESS!` for the miter that compares legacy and parameterized cores for all opcodes except the upgraded DIV contract. This is a bounded? No: it is an exhaustive 19-bit two-state combinational SAT proof for the modeled property.

Exact status: `PROVEN` for non-DIV compatibility under the documented 8-bit known-binary compatibility scope.

## DIV contract note

A full 8-opcode legacy/parameterized miter produced a non-SHL counterexample because the legacy DIV returns quotient only, while the parameterized/execution architecture returns `{remainder, quotient}`. This is the documented upgraded contract, not an unintended repair defect. It is excluded from the compatibility proof and remains a separate formal model assumption.

## Legacy formal campaign

Existing 8-bit legacy equivalence: PROVED. Existing deliberate faulty ALU: EXPECTED_COUNTEREXAMPLE.

## 16-bit and 32-bit SHL

The 16-bit and 32-bit properties were validated by executable independent boundary suites and exhaustive legal shift-amount coverage, not by formal proofs.

## Simulated vs formal results

Simulation results are not presented as formal proofs. The compatible-miter proof is a Yosys SAT proof over all 2^19 binary input combinations for the exact modeled property.
