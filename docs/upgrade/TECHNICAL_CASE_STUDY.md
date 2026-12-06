# Technical Case Study

The core engineering problem is extending arithmetic capability without compromising the legacy interface or introducing protocol defects. The implementation uses a small FSM, registered operands, a restoring divider, and a uniform two-word response. Width correctness, no-loss/no-duplication behavior, backpressure stability, and reset flushing are tested independently of the RTL implementation.

The main trade-off is latency: fast operations complete in the response state, while division consumes WIDTH cycles. This is slower than combinational division but avoids a combinational divider in the execution datapath and provides explicit completion state.
