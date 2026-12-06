# Stage 4B.5B Multiplication Residual Obligations

- WIDTH=16 and WIDTH=32 production sequential local transition proofs are BMC depth 2, not universal k-induction claims.
- Universal production sequential multiplication is supported compositionally by the historical standalone 24/24 Yosys-SAT MUL component, but not by an unbounded execution-unit theorem.
- Global transaction ownership/conservation, arbitrary mixed-opcode composition, and unconditional end-to-end protocol correctness remain unresolved.
- Witness replay for WIDTH=16/32 is exact with the actual formal witness operands and race-free Icarus stimulus, but no additional oracle log is included beyond the replay and independent product values.
- The suite does not claim a full arbitrary-backpressure transaction proof.
