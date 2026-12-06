# Stage 4B.5B-R1 — Residual Obligations

The R1 PASS is a local, universal one-step transition result for an accepted
MUL request. It is not an end-to-end protocol proof. The following remain
outside the claim:

- Arbitrary multi-transaction sequencing, global transaction conservation,
  and liveness across unlimited requests.
- Correctness for arbitrary mixtures of MUL and other opcodes, including
  cross-opcode state interactions and request/response composition.
- System-level reset sequencing and environment protocol obligations beyond
  the uninterrupted transition assumed by the local proof.
- Exceptional division behavior, which remains governed by the separately
  accepted divider operation-level theorem and its existing unresolved
  obligations. This stage neither reruns nor expands that theorem.
- Any other arithmetic or protocol obligations not directly covered by the
  MUL transition assertions and cover witnesses.

The earlier WIDTH=16/32 depth-2 PASS results are retained as historical
artifacts only. Because their checked frames stop before acceptance and the
associated response, they are not evidence for any item in the multiplication
correctness claim.
