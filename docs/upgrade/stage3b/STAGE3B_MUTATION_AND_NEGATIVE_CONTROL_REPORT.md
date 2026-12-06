# Stage 3B — Mutation and Negative-Control Report

## Semantic mutations

The repository simulation and formal-mutation infrastructure detected the targeted arithmetic and response mutants used in its campaign. Negative controls included a wrong-add, unknown-X and clean-after-mutation replay. The wrong-add and unknown-X controls failed as expected; clean-after-mutation passed.

Formal mutation audit passed tool-alias setup and produced semantic simulation mismatches for ADD, SUB, MUL, DIV, AND, and SHL mutations. Yosys formal backend execution was used to test the repository reference/negative-control campaign.

## Evidence handling controls

Failing/success markers, malformed vectors, stale outputs, and exit status are not claimed as killed mutations without a behavioral mismatch. The audit infrastructure is written to require simulator exit and literal status markers.

This is a targeted campaign, not the future comprehensive Stage 5 mutation campaign.
