# Stage 3A — Sequential Discrepancy Investigation

## Finding

The Stage 2 arithmetic failures and passing sequential transactions are not contradictory evidence of the same RTL datapath. The parameterized core and execution unit are separate implementations.

The execution unit accepts an operand and separately computes SHL in a response expression whose left operand is zero-extended to 2*WIDTH before the shift. The exact reported values were correct in direct WIDTH=8/16/32 execution-unit tests. The execution unit is therefore unaffected for this defect.

## Executed evidence

- Pre-repair WIDTH=8 `0x02 << 7`: expected `0x0100`, observed `0x0100` immediately under the response interface.
- Pre-repair WIDTH=16 `0x0002 << 15`: expected `0x00010000`, observed `0x00010000`.
- Pre-repair WIDTH=32 `0x00000002 << 31`: expected `0x0000000100000000`, observed `0x0000000100000000`.

At every width the response remained stable under the bench's backpressure pulse. The corrected directed audit also passed 65,536 WIDTH=8 pairs and boundary matrices at WIDTH=16/32.

## Why random transactions passed

The sequential suite used the independent Python model, but the 10,000 transaction distribution only sampled shift amounts and operands and did not guarantee the overflow boundary. Random SHL production remained a small subset of all combinations. The 32 first vectors similarly were not specifically constructed to preserve overflow examples. This is inadequate directed coverage, not a shared oracle truncation: the Python model independently computes `a << (b % width)` at 2*WIDTH precision.

## Status

No sequential checker defect or arithmetic datapath defect was demonstrated for STAGE2-F001. Coverage infrastructure was strengthened with literal and exhaustive SHL vectors. The original random suite remains a passing smoke suite, not an exhaustive oracle for overflow SHL behavior.
