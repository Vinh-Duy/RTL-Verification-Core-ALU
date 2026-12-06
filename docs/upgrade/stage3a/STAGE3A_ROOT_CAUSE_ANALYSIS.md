# Stage 3A — Root-Cause Analysis

## Finding STAGE2-F001

The parameterized 8/16/32-bit arithmetic core declared a 2*WIDTH result, but its SHL branch shifted a WIDTH-bit operand and only then zero-extended the truncated result:

`result = {{(WIDTH){1'b0}}, (a << (b % WIDTH))};`

SystemVerilog evaluates `(a << ...)` in the WIDTH-bit operand context; overflowed result bits are discarded before the concatenation can restore them. The exact WIDTH=8 pre-repair counterexample is `a=0x02`, `b=0x07`, opcode=SHL: expected `0x0100`, actual `0x0000`.

## Pre-repair reproduction

- WIDTH=8: 524,288 combinations; 49,216 mismatches; 475,072 matches. Historical 49,216/524,288 is reproduced.
- WIDTH=16: structured suite 2376 vectors; 119 mismatches (historical suite result).
- WIDTH=32: structured suite 2376 vectors; 114 mismatches (historical suite result).

Preserved raw Stage 2 logs and pre-repair snapshots are under `evidence/regression/` and `pre_repair/`.

## Repair

Only the SHL expression in `rtl/alu_parametric.sv` was changed to `result = a_extended << (shift_amount % WIDTH);`. `a_extended` is explicitly 2*WIDTH wide, so the result retains overflowed high bits. The expression preserves modulo-WIDTH shift semantics and unsigned known-binary behavior.

## Adjacent arithmetic audit

ADD, SUB, MUL, logic, and legacy behavior had no independently reproduced Stage 2 mismatch. DIV is intentionally specified in the execution-unit architecture as `{remainder, quotient}` and is not changed. It is not compatible one-for-one with the legacy DIV result, which discards remainder.
