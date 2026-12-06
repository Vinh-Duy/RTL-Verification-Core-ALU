# Stage 4B.5A-R3 Direct RTL Divider Verification

## Explicit proof matrix

| Obligation | WIDTH=8 | WIDTH=16 | WIDTH=32 |
|---|---|---|---|
| Quotient transition | PASS BMC depth 12; PASS k-induction depth 20 | PASS BMC depth 12; PASS k-induction depth 20 | PASS BMC depth 12; PASS k-induction depth 20 |
| Remainder/dividend/counter transition | PASS BMC depth 12; PASS k-induction depth 20 | PASS BMC depth 12; PASS k-induction depth 20 | PASS BMC depth 12; PASS k-induction depth 20 |
| Initialization and operand capture | PASS in direct transition harness | PASS in direct transition harness | PASS in direct transition harness |
| Width safety/trial sufficient width | PARTIAL; asserted during BMC/k-induction | PARTIAL; asserted during BMC/k-induction | PARTIAL; asserted during BMC/k-induction |
| Range preservation R<D | NOT MACHINE-PROVEN | NOT MACHINE-PROVEN | NOT MACHINE-PROVEN |
| Counter progression/termination | TRANSITION-PASS; exact sequence unresolved | TRANSITION-PASS; exact sequence unresolved | TRANSITION-PASS; exact sequence unresolved |
| Final quotient/remainder forwarding | PASS transition assertions | PASS transition assertions | PASS transition assertions |
| Euclidean correctness | BLOCKED by invariant/composition | BLOCKED by invariant/composition | BLOCKED by invariant/composition |
| Divide-by-zero | PASS BMC depth 12 | PASS BMC depth 12 | PASS BMC depth 12 |
| Reset recovery | PASS reset-to-IDLE/divzero BMC depth 12 | PASS reset-to-IDLE/divzero BMC depth 12 | PASS reset-to-IDLE/divzero BMC depth 12 |
| `>=` → `>` mutation | COUNTEREXAMPLE step 4 | COUNTEREXAMPLE step 4 | COUNTEREXAMPLE step 4 |
| Witness replay | Production/mutant differentiated | Production/mutant differentiated | Production/mutant differentiated |

## Evidence significance

The quotient and combined divider-transition properties compare `state_dbg`, `op_*_dbg`, `remainder_dbg`, `dividend_dbg`, `quotient_dbg`, and `division_count_dbg` from the mechanically observed production RTL copy against independently calculated previous-state expressions. These are machine checks of the elaborated RTL, not Python transition models.

The same quotient property and equivalent assumptions are used on both the production observed source and the isolated `>=` → `>` mutant. Production k-induction passes and mutant BMC produces genuine witnesses at step 4 for all three widths.

Icarus replay for `2^(W-1) / 1` gives:

- W=8: production quotient 128/remainder 0, mutant quotient 127/remainder 1.
- W=16: production quotient 32768/remainder 0, mutant quotient 32767/remainder 1.
- W=32: production quotient 2147483648/remainder 0, mutant quotient 2147483647/remainder 1.

## Final verdict

**PARTIAL — VALID PRODUCTION-CONNECTED PROOF PROGRESS.**

The direct quotient, combined divider transition, initialization/capture, and divide-by-zero/reset obligations have machine evidence at all three widths. Full Euclidean operation correctness is not claimed because range preservation, exact count termination, and Euclidean composition remain unresolved.
