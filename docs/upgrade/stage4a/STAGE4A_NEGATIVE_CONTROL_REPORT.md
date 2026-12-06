# Stage 4A Negative-Control Report

## Executed controls

- `inv_fail`: deliberately increments a 3-bit counter through 7 and asserts count != 7. Base case passed depth 4. K-induction failed and wrote an induction trace. This demonstrates an induction-step negative-control, not yet replayed as a reachable production failure.
- Historical pre-repair SHL: preserved pre-repair miter and simulation evidence. A full 524,288-case mismatch result is historical, while the Stage 4A production pilot independently reran the post-repair compatible miter.

## Control variants not implemented as Stage 4A production mutations

- Dropped response under backpressure
- Corrupted stalled payload
- Duplicate response
- Wrong operand capture
- Incorrect reset flush
- Early/late divider completion
- Incorrect divider quotient/remainder update
- Divide-by-zero result

These are retained as mandatory Stage 4B sensitivity controls. They were not silently counted as detected because no compilable counterexample was produced for them in Stage 4A.
