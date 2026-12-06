# Stage 3B — Independent Acceptance Requirements

Stage 3A is not final independent acceptance. Stage 3B reviewers should independently repeat the archive and verify:

1. Historical ZIP SHA-256 and source fingerprints.
2. Pre-repair 49,216 mismatch reproduction and post-repair 524,288/524,288 pass.
3. Independent 16-bit and 32-bit arithmetic models and all shift amounts.
4. 10,000 accepted sequential transactions plus exhaustive/directed SHL at every width.
5. Legacy exhaustive and formal/mutation campaigns.
6. Quotient/remainder DIV contract without weakening it to legacy quotient-only semantics.
7. Complete SBY property coverage and Verilator lint/simulation if recovered.
8. No new RTL, protocol, or architectural features.

Do not claim independent acceptance from local Stage 3A evidence alone.
