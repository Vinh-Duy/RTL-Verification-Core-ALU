# Stage 4A Formal Contract

## Cycle sampling

Formal clock edges are sampled as pre-edge inputs and post-edge state. A request is accepted when `req_valid && req_ready` immediately before a rising edge. Reset state is evaluated after the asynchronous reset edge.

## Interface contract

- `req_ready` is high exactly when state is IDLE.
- `resp_valid` is high in RESPONSE while `rst_n` is high.
- A fast operation or divide-by-zero stores a response and enters RESPONSE on the acceptance edge.
- A nonzero divide enters DIVIDE on the acceptance edge and performs WIDTH iterations.
- A response transfers when `resp_valid && resp_ready`; the unit returns to IDLE on the transfer edge.
- While stalled, `resp_valid` and `resp_result` remain stable.

## Reset

Asynchronous assertion of `rst_n=0` sets state to IDLE and clears all transaction-bearing and response state. Reset wins over handshake behavior.

## Width support

The production module intentionally supports WIDTH=8, 16, and 32 and raises `$fatal` for unsupported widths.
