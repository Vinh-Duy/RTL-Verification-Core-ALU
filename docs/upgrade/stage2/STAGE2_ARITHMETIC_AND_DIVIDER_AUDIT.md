# Arithmetic and Divider Audit

## Parameterized arithmetic

An independent 8-bit exhaustive comparison ran all 524,288 operand/opcode combinations against a separately reconstructed Python specification.

- WIDTH=8: FAIL, 49216 mismatches, all in SHL.
- Example: `a=0x02, b=0x07`, expected `0x0100`, actual `0x0000`.
- WIDTH=16 structured audit: FAIL, 119 mismatches shown; all first mismatches are SHL.
- WIDTH=32 structured audit: FAIL, 114 mismatches shown; all first mismatches are SHL.

Root cause: `a << (b % WIDTH)` is calculated in WIDTH-bit operand width before concatenation to 2*WIDTH.

## Divider

After correcting replay-vector formatting, independent Icarus checks passed:

- WIDTH=8 exhaustive: 65,536/65,536 PASS.
- WIDTH=16 boundary: 2,209/2,209 PASS.
- WIDTH=32 boundary: 9,025/9,025 PASS.

All passed cases agree on quotient/remainder layout and identity. No divider counterexample was found.
