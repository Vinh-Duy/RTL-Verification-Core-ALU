# Proof Classification Report

The induction-negative qualification is corrected from an earlier implicit `COUNTEREXAMPLE` label:

- Base case: PASS
- Induction step: FAIL
- Final trace: induction-step witness only
- Reachability from legal initialized state: NOT DEMONSTRATED
- Overall result: `UNKNOWN`
- Diagnostic: `INDUCTION_STEP_FAILURE`

This distinction prevents an artificial safe-state counterexample from becoming a production violation claim.

The classifier supports bounded pass, reachable counterexample, induction-step failure, unknown, cover reached/not reached, timeout, tool error, blocked, and not run. Stale evidence and malformed fingerprints fail closed.
