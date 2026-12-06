# Ghost Transaction Model Audit

An independent handshake-derived ghost model is implemented in `formal/execution_unit/harnesses/ghost_transaction.sv`.

It tracks:

- Outstanding ownership
- Captured operands/opcode
- Request acceptance
- Response transfer
- Reset flush

It does not copy the DUT FSM. Arithmetic correctness is not assumed. It was compiled separately with Icarus and the production execution-unit source.

## Remaining limitation

The ghost model has not yet completed exhaustive SBY elaboration/property closure. It is readiness infrastructure, not a completed protocol proof.
