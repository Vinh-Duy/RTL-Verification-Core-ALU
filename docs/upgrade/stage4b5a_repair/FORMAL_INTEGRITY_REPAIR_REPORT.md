# Stage 4B.5A-R — Formal Evidence Integrity Repair

## Verdict

**PARTIAL REPAIR — EXPLICIT BLOCKERS REMAIN.**

No unsupported historical **PROVEN** claim is retained as newly valid evidence. The repair adds corrected quarantine, fail-closed classification, race-free replay, a recovered toolchain, and the first production-transition lemma set. Full protocol closure and all independent mutant replay remain blocked.

## Reproduced findings

- F001: the historical Z3 script contains self-comparisons and tautologies at all three widths. Those claims are withdrawn.
- F002: initialization was returned `PROVEN` without a solver query establishing the obligation.
- F003: counter progression was reduced to membership in `(8,16,32)` and was not a proof.
- F004: `negative/` had 15 setup failures; `negative_observed/` separately had 12 assertion failures and 3 passes. Raw assertion failures are candidate kills, not automatically semantic kills.
- F005: `dut.state` was implicitly undeclared and undriven in the old protocol harness. The repaired protocol uses only mechanically observed outputs.
- F006: existing protocol scope was incomplete for operand, deadline and complete transaction proofs.
- F007: historical outer archive SHA-256 is `370b34c16a487a45df05e5b1f8b180e42049d4d87d03cd1dd079eae75050c355`; historical internal ledgers/self-manifests were inconsistent.
- F008: the old replay was only three directed pairs and had sampling ambiguity. Repaired race-free replay drives at the negative clock edge and samples after the positive edge.
- F009: tool aliases and SBY helper paths were transient or missing. The existing YoWASP venv was recovered rather than rebuilt.

## Actual source

The production source hash was verified as:

`794d2b735a26b4048b9577313578f4824ea411c1bce6599ea1a262bc7ba241a0`

The production RTL was not modified. An observation-only mechanically generated copy adds only debug output ports and continuous assignments to internal state.

## Toolchain

The existing YoWASP Yosys/SBY/Z3 environment was copied to:

`/Users/vinhduy/Documents/RTL-Verification-Toolchain`

Activate it with:

```bash
source /Users/vinhduy/Documents/RTL-Verification-Toolchain/activate.sh
```

Verified controls:

- Yosys 0.71 elaborated and checked execution_unit at WIDTH=8.
- SBY smtbmc/Z3 bounded smoke passed.
- SBY k-induction pass returned PASS.
- SBY k-induction fail control returned expected failure/induction counterexample.
- Z3 5.5.0 command line accepted and returned SAT on a real formula.
- Icarus replay passed at WIDTH=8, 16 and 32 for directed pairs and divide-by-zero.

## Proof infrastructure

A fail-closed classifier rejects missing executables, missing RTL correspondence, missing witnesses, hardcoded success, self-comparison, stale evidence, contradictory assumptions and tool errors. Plain Python regression tests are in `tests/test_stage4b5a_repair_classifier.py` and passed.

## Production-connected Z3 lemmas

The corrected script is `formal/stage4b5a_repair/production_divider_lemmas.py`. It uses the actual production source hash and models the actual WIDTH-dependent trial, comparison, remainder, dividend, quotient and count expressions against independent specifications.

The WIDTH=8 isolated semantic fault changed `trial >= op_b` to `trial > op_b`. The quotient decision, remainder update and quotient update results changed to `COUNTEREXAMPLE`; this demonstrates the model is sensitive to the comparison mutation.

Initialization and exact final-output forwarding remain `BLOCKED_PENDING_PRODUCTION_CONNECTED_STEP`; they are not claimed as PROVEN.

## Mutation reconciliation

The setup-failure and observed assertion campaigns are reconciled independently. The setup-failure campaign has 15 setup errors and does not invalidate the observed campaign's 12 SBY assertion failures and 3 bounded passes. The reconciliation inventory is `results/stage4b5a_repair/mutation_reconciliation.json`.

The observed failures are candidate semantic kills. Representative Icarus replay of their SBY VCD witnesses has not been established for all fifteen mutants. No semantic-kill count is claimed until witness replay is validated.

## Replay

The race-free Icarus testbench is `formal/stage4b5a_repair/race_free_divider_replay.sv`. It drives requests before sampling edges and samples after updates. It is directed simulation, not formal witness replay.

## Remaining blockers

- Production-connected initialization proof.
- Exact final-iteration quotient/remainder forwarding proof.
- Complete protocol operand/deadline/transaction conservation proof.
- Independent replay of representative genuine historical mutants.
- Independent SBY inventory of all assertions, assumptions and covers.
