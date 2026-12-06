# Stage 3B — Protocol and Divider Acceptance

## Protocol

[rtl/execution_unit.sv](rtl/execution_unit.sv:39) makes `req_ready` true only in IDLE. Response valid is reset-qualified while in RESPONSE. Operand capture occurs on accepted request in IDLE. Fast operations complete in one state transition and enter RESPONSE; nonzero division enters DIVIDE; divide-by-zero also enters RESPONSE immediately.

The sequential testbenches replay actual vectors and require stable response payload/valid behavior. Independent 10,000-transaction campaigns passed at widths 8, 16, and 32.

## Divider

The divider in [rtl/execution_unit.sv](rtl/execution_unit.sv:114) uses `remainder << 1` plus the next dividend MSB, compares against divisor, and updates quotient MSB-first. At the final count it writes quotient and remainder in the upper/lower fields of the 2*WIDTH response.

Simulation acceptance:

- WIDTH=8: 65,536/65,536.
- WIDTH=16: 2,209/2,209 boundary cases.
- WIDTH=32: 9,025/9,025 boundary cases.

Divide-by-zero returns zero and completes immediately in the RESPONSE state. Nonzero division takes WIDTH iterations plus one state transition to RESPONSE, with downstream backpressure separating internal completion from response transfer.
