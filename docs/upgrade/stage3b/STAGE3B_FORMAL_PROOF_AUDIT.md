# Stage 3B — Formal Proof Audit

## Exact scope

The WIDTH=8 compatible miter compares the legacy 8-bit ALU and parameterized core for every binary input and opcode except DIV. It uses 8-bit `a`, `b`, 3-bit opcode, and 16-bit outputs. DIV is excluded because the upgraded architecture reports `{remainder, quotient}` while the legacy architecture returns quotient only.

## Independent Yosys results

Using a newly isolated YoWASP Yosys 0.71 environment:

- Preserved defective RTL: **COUNTEREXAMPLE**, `a=0x10`, `b=0x14`, opcode=SHL, mismatch=1.
- Repaired RTL: **PROVEN**, no model found for non-DIV mismatch across the exact 19-bit binary input domain.
- Legacy repository formal workflow: reference **PASS/PROVED**; negative control **EXPECTED_COUNTEREXAMPLE**.

This is a combinational SAT proof, not comprehensive sequential formal verification. WIDTH=16/32 formal equivalence was not proven; executable structured and boundary suites were used instead.
