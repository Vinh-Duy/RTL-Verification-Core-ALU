# Standalone Arithmetic Proofs

Yosys SAT compared `alu_parametric` against an independent two-state reference for each width/opcode with arbitrary known-binary operands. All 24 tasks proved no mismatch:

- 8-bit: ADD/SUB/MUL/DIV/AND/OR/XOR/SHL all PROVEN.
- 16-bit: ADD/SUB/MUL/DIV/AND/OR/XOR/SHL all PROVEN.
- 32-bit: ADD/SUB/MUL/DIV/AND/OR/XOR/SHL all PROVEN.

DIV is divided by a separate zero/nonzero reference rule. This standalone proof is combinational and does not prove execution-unit sequencing.
