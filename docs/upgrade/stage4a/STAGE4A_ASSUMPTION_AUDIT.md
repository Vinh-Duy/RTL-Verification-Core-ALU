# Stage 4A Assumption Audit

## Initial reset

The bounded execution-unit pilot initially assumes `rst_n=0` and then releases reset through arbitrary subsequent cycles. It does not permanently disable reset. This is a valid initialization assumption for the DUT's asynchronous reset contract.

## Opcode and operand assumptions

The pilot assumes `req_opcode <= 7`; every implemented opcode is in this range. No operand range assumption is needed. A raised request is left unconstrained while busy unless the request changes; stability is not assumed globally.

## Backpressure

The pilot allows arbitrary `resp_ready`. It is not permanently asserted or deasserted.

## Response stability

The stability assertion holds whenever prior-cycle `resp_valid && !resp_ready`. It observes payload stability without assuming eventual transfer.

## Reset

Reset is not permanently deasserted. Assertions guard reset by checking `resp_valid=0` and the reset state only while `rst_n=0`. Reset interruption of divider state is not proven by the initial pilot.

## Proof limitation

No assumption is allowed to imply that a production response is correct or that an execution terminates. Arithmetic and divider correctness remain separate proof obligations.
