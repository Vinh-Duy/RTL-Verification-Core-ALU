# Stage 3B — Independent Arithmetic Audit

## Production diff

The repaired expression is at [rtl/alu_parametric.sv](rtl/alu_parametric.sv:52):

`result = a_extended << (shift_amount % WIDTH);`

`a_extended` is declared and assigned at [rtl/alu_parametric.sv](rtl/alu_parametric.sv:21) and [rtl/alu_parametric.sv](rtl/alu_parametric.sv:26) as `{WIDTH'b0, a}`, producing a `2*WIDTH` left operand. The shift amount is `b % WIDTH`, so SystemVerilog performs the shift on the widened operand and retains all mathematical low and high result bits in the 2*WIDTH result.

The defective snapshot was:

`result = {{(WIDTH){1'b0}}, (a << (shift_amount % WIDTH))};`

Because `a << amount` occurs first on a WIDTH-bit left operand, overflow beyond WIDTH-1 is lost before the concatenation.

## Adjacent expressions

At [rtl/alu_parametric.sv](rtl/alu_parametric.sv:33), ADD is widened operands plus. SUB at line 35 is correctly width-extended. MUL at line 37 uses WIDTH operands and assigns to 2*WIDTH result, retaining the mathematical product. DIV at lines 38-45 writes quotient to low WIDTH and remainder to upper WIDTH. AND/OR/XOR are explicitly zero-extended. No adjacent independent defect was found in this scope.

## Independent results

| Test | Pre-repair | Post-repair |
|---|---:|---:|
| WIDTH=8 524,288 combinations | 49,216 mismatches | 0 mismatches |
| WIDTH=16 structured 2,376 combinations | Not independently rerun; historical snapshot applicable | 0 mismatches |
| WIDTH=32 structured 2,376 combinations | Not independently rerun; historical snapshot applicable | 0 mismatches |

Post-repair exhaustive WIDTH=8: 524,288 checked, 0 failed. Exhaustive SHL: 65,536 checked, 0 failed. Mismatches are exclusively SHL in the reproduced exhaustive run.

The exact counterexample was reproduced: `a=02`, `b=07`, opcode=7: expected `0100`, actual `0000` before repair.

Independent held-out WIDTH=16 and WIDTH=32 structured suites passed 2,376/2,376 each. Additional high-bit and boundary SHL vectors passed through the execution unit.
