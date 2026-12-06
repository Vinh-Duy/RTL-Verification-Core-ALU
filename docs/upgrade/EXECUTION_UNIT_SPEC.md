# Execution Unit Specification

## Interface

- `clk`, active-low asynchronous `rst_n`.
- Request: `req_valid`, `req_ready`, `req_a`, `req_b`, `req_opcode`.
- Response: `resp_valid`, `resp_ready`, `resp_result[2*WIDTH-1:0]`.
- Supported widths: 8, 16, and 32.

## Transaction protocol

A request is accepted on a rising edge where `req_valid && req_ready`. Ready is high only in `IDLE`. A response is transferred on a rising edge where `resp_valid && resp_ready`. The response payload remains stable while valid and stalled.

Fast operations enter `RESPONSE` in the acceptance cycle. Divide by zero also enters `RESPONSE` in the acceptance cycle. Nonzero division enters `DIVIDE` and requires WIDTH restoring iterations. Reset flushes the unit and invalidates any accepted outstanding transaction.

A new request must not be sent until a busy transaction has produced a response; no queue is implemented.

## Arithmetic

Unsigned ADD is 2*WIDTH-wide and retains carry. SUB is unsigned modulo 2*WIDTH. MUL is full 2*WIDTH. DIV output is `{remainder, quotient}`. A zero divisor produces zero. AND/OR/XOR are zero extended to 2*WIDTH. SHL shifts left by `b % WIDTH` and stores the 2*WIDTH result.
