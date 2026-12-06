# Stage 4A Non-Vacuity Report

Stage 4A is not a complete reachability campaign. It has one qualified BMC pilot and three unrelated qualification scenarios.

## Verified reachability infrastructure

- Unrelated BMC positive assertion passes and cover is present.
- Unrelated cover syntax is implemented in the SBY config.
- Induction positive and negative traces are present.
- Execution-unit BMC elaboration reached depth 39.

## Cover deficiencies

- Execution-unit cover reachability was configured as `cover(req_valid && req_ready)`, `cover(resp_valid && resp_ready)`, but this pilot pass did not independently validate and report a witness for each cover in machine-readable form.
- Divider intermediate/final, reset interruption, stalled response, and consecutive transaction covers are NOT RUN in Stage 4A.
- No claim is made that a passing assertion proves an antecedent was reachable.
