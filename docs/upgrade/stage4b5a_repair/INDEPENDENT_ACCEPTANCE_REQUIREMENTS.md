# Independent Acceptance Requirements — Stage 4B.5A-R

## Required verdict gate

Independent acceptance requires the following evidence to be available and independently reproduced.

1. Historical invalid claims must remain quarantined in `CORRECTED_PROOF_LEDGER.json` and must not be relabeled as repaired by hash alone.
2. Every accepted PROVEN record must include: executed solver command, raw result, RTL correspondence method, witness path, and relevant negative control.
3. WIDTH=8, 16 and 32 production lemmas must be generated from the verified source fingerprint `794d2b735a26b4048b9577313578f4824ea411c1bce6599ea1a262bc7ba241a0`.
4. A comparison mutation must invalidate a production-width proof associated with that expression.
5. Icarus replay must demonstrate accepted-request accounting and race-free sampling. Directed replay is not witness replay.
6. SBY replay must use a real observed witness, with raw logs, return code, VCD and replayed result.
7. The setup-failure campaign must remain distinct from the assertion-failure campaign.
8. Candidate mutant assertion failures must be semantically replayed before a kill count is accepted.
9. Protocol covers must reference real elaborated signals. The repaired observation ports must be mechanically checked as output-only additions.
10. The final ZIP manifest must hash payload files and exclude itself; the external checksum file must contain only the final ZIP hash.

## Remaining unresolved obligations

- Initialization from an accepted divide request.
- Exact final-iteration quotient and remainder forwarding.
- Complete transaction conservation and exact execution deadline.
- Representative historical mutant witness replay.
- A complete elaborated assertion/assumption/cover inventory for the repaired protocol.

Until these items have passing evidence, the valid verdict is **PARTIAL REPAIR — EXPLICIT BLOCKERS REMAIN**.
