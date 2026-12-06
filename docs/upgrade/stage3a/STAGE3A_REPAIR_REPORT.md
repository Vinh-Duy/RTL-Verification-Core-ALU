# Stage 3A — Repair Report

## Production change

File: `rtl/alu_parametric.sv`

Before: `result = {{(WIDTH){1'b0}}, (a << (shift_amount % WIDTH))};`

After: `result = a_extended << (shift_amount % WIDTH);`

This is a one-expression, width-safe repair. It preserves:

- WIDTH=8 legacy arithmetic values for SHL;
- 2*WIDTH result width;
- `b % WIDTH` shift-amount interpretation;
- unsigned known-binary behavior;
- all non-SHL opcodes;
- execution-unit latency and ready/valid behavior.

No legacy RTL file was modified.

## Source hashes

- Pre-repair parameterized RTL: `f99e53c6a6a5418bb89fe864b147e300666ae9d765a5cdf2ff59f6d9f83630ea`
- Post-repair parameterized RTL: `48d8b149d3aadac90d1b36578c70f140014e3275af0c2b0ddffb9423303b8a26`
- Execution unit: `794d2b735a26b4048b9577313578f4824ea411c1bce6599ea1a262bc7ba241a0`

## Additional repair

No additional production defect was independently reproduced. DIV, MUL, ADD, SUB, AND, OR, and XOR remain unchanged because the Stage 2 and formal audit evidence did not demonstrate a repair-scope defect in those parameterized expressions. DIV intentionally retains `{remainder, quotient}` in the upgraded architecture, which differs from legacy DIV quotient-only output.
