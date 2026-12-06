# Stage 3B — Sequential Discrepancy Closure

## Conclusion

The discrepancy was between two separate datapaths, not between a shared arithmetic core and an incorrect oracle. The pre-repair execution-unit SHL response expression at [rtl/execution_unit.sv](rtl/execution_unit.sv:105) zero-extends `req_a` before shifting, so overflowed low/result bits remain. The defective parameterized combinational core at [rtl/alu_parametric.sv](rtl/alu_parametric.sv:52) is separate and was used only by arithmetic-core tests, not the execution unit's fast-response assignment.

## Executable evidence

- Pre-repair core: exact `02 << 7` counterexample reproduced, as well as 49,216 mismatches.
- Pre-repair execution unit: the exact SHL vector was already zero-extended in the response expression and is not defective.
- Post-repair core: 524,288/524,288 PASS at WIDTH=8.
- Post-repair execution unit: 10,000/10,000 PASS at each width.
- WIDTH=8 exhaustive sequential SHL: 65,536/65,536 PASS.
- WIDTH=16 structured SHL: 310/310 PASS.
- WIDTH=32 structured SHL: 566/566 PASS.

## Seeded campaigns

Independent seed `20260314` was used for 10,000 accepted-transaction campaigns at widths 8, 16, and 32. All produced 0 mismatches. Random coverage alone did not generate enough overflow boundary pressure to explain the 49,216 arithmetic-core defects.
