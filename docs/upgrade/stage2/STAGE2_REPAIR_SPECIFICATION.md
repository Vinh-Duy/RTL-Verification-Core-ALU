# Stage 2 Repair Specification

## Repair STAGE2-F001 only

Target: `rtl/alu_parametric.sv`, SHL branch.

Repair expression so the shifted operand is 2*WIDTH-wide before shifting:

```systemverilog
result = {{(WIDTH){1'b0}}, a} << (b % WIDTH);
```

Do not simultaneously alter protocol or divider behavior.

## Required verification

1. Re-run independent exhaustive WIDTH=8 audit: 524,288/524,288.
2. Re-run structured WIDTH=16 and WIDTH=32 audits.
3. Add literal expected vectors for a=2,b=7 at 8 bits and equivalent boundary cases.
4. Run 10,000 transactions per width again.
5. Confirm the legacy 524,288 known-binary suite remains unchanged.
6. Preserve all pre-repair evidence without overwriting it.

Acceptance requires all arithmetic audits PASS and no production unrelated change.
