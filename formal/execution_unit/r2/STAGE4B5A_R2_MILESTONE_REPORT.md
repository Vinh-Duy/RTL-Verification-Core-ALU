# Stage 4B.5A-R2 — WIDTH=8 Quotient-Transition Milestone

## Required answer
**Did an assertion compare the actual elaborated production RTL transition against an independent expected transition, and did the same assertion detect a genuine RTL mutation?**

**Yes.** The assertion in `quotient_transition_w8.sv` compares `quotient_dbg` after a `DIVIDE` clock transition with an expected update derived from the previous real `remainder_dbg`, `dividend_dbg[7]`, `op_b_dbg`, and `quotient_dbg`. The production observed RTL passed BMC and k-induction. An isolated observed-RTL mutant changing `trial >= op_b` to `trial > op_b` reached a real SAT counterexample at step 4 under the same property.

## Results

| Property | Width | Production BMC | Production proof | Mutant BMC |
|---|---:|---|---|---|
| QT-W8-QUPDATE | 8 | PASS, depth 12 | PASS, depth 20 k-induction | COUNTEREXAMPLE, depth 12, step 4 |

The production proof is a genuine elaborated-RTL k-induction result, not a Python model. The first negative control failed the property in a reachable transition and produced VCD, Yosys witness, SMT witness, and generated Verilog witness artifacts.

## Witness replay
A race-free Icarus replay of `128 / 1` distinguishes the RTLs:

- Production observed RTL: final quotient `128`, remainder `0`, response `0x0080`.
- `>=` → `>` mutant: final quotient `127`, remainder `1`, response `0x017f`.

This demonstrates the missed equality-at-divisor case.

## Scope
This establishes a production-connected local quotient-transition lemma at WIDTH=8. It does not establish operation-level divider correctness, transaction closure, widths 16/32, or protocol closure.

## Integrity regressions
Independent tests now reproduce and reject F010, F011, and F012. The empty ledger is not ready, fabricated solvers are blocked, and UNSAT with a negative control remains a proof rather than a counterexample.
