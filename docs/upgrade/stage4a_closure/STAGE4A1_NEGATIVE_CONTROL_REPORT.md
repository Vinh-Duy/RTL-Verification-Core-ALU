# Negative Control Report

The isolated formal campaign contains eleven requested mutation classes:

- dropped response
- duplicate response
- corrupted payload
- wrong operand capture
- incorrect reset flush
- early divider completion
- late divider completion
- incorrect quotient update
- divide-by-zero corruption
- standalone SHL truncation
- sequential SHL truncation

Each variant compiled. All reported `DONE (FAIL, rc=2)` variants produced BMC traces; traces and source mutants are preserved externally. `dropped_response` and `late_divider` required corrected depth/reachability and were rerun. These controls qualify sensitivity; they are not a comprehensive mutation campaign.
