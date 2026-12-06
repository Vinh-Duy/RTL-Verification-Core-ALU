# Measured verification results

Local measurements generated from executed reports by `python3 scripts/export_results.py`.
GitHub Actions status is maintained separately below; it does not replace these local measurements.
The original machine-readable snapshot is [evidence/final.json](evidence/final.json).
Its historical measurements are unchanged; fresh final-review results are reported
separately in [FINAL_REVIEW.md](FINAL_REVIEW.md).
Exploratory runs and the original-source baseline are preserved separately in
[evidence/exploratory.json](evidence/exploratory.json).

Simulator: Icarus Verilog version 13.0 (stable) (v13_0). OS: macOS-13.7.8-x86_64-i386-64bit.
Python: 3.10.11. Final regression recorded at
2026-10-16T17:15:05.712659+00:00 (UTC; local time is UTC+7).
All rows below used this simulator/OS. Times are measured wall-clock seconds,
including compilation, simulation, and result parsing for bridge runs. Runs made
concurrently are laptop observations, not controlled performance benchmarks.
The seed is recorded for directed/exhaustive runs but does not alter their vectors.

| Executed configuration | Checked | Passed | Failed | Seed | Custom functional bins | Status | Completed | Seconds |
|---|---:|---:|---:|---:|---|---|---|---:|
| regression/initial | 1116 | 1116 | 0 | 2026 | 138/142 (97.18%) | PASS | True | 0.163224 |
| regression/closed | 1333 | 1333 | 0 | 2026 | 142/142 (100.00%) | PASS | True | 0.161243 |
| regression/properties | 85 | 85 | 0 | 2026 | 96/142 (67.61%) | PASS | True | 0.10723 |
| regression/xor_inverse | 5 | 5 | 0 | 2026 | 15/142 (10.56%) | PASS | True | 0.124815 |
| regression/clean_after_mutation | 32 | 32 | 0 | 2026 | 102/142 (71.83%) | PASS | True | 0.077578 |
| regression/reproducibility | 1116 | 1116 | 0 | 2026 | 138/142 (97.18%) | PASS | True | 0.157879 |
| regression/tb_adder_8bit | 65558 | 65558 | 0 | 2026 | not collected | PASS | True | 1.660991 |
| regression/tb_alu_flat | 132 | 132 | 0 | 2026 | not collected | PASS | True | 0.143456 |
| regression/tb_alu_four_state | 10 | 10 | 0 | 2026 | not collected | PASS | True | 0.105752 |
| exhaustive/exhaustive | 524288 | 524288 | 0 | 2026 | 142/142 (100.00%) | PASS | True | 24.182922 |
| smoke/random | 100 | 100 | 0 | 2026 | 94/142 (66.20%) | PASS | True | 0.0779 |
| extended/random | 10000 | 10000 | 0 | 2026 | 141/142 (99.30%) | PASS | True | 0.772509 |
| alternate_seed/random | 1000 | 1000 | 0 | 2027 | 137/142 (96.48%) | PASS | True | 0.25218 |
| directed/directed | 116 | 116 | 0 | 2026 | 130/142 (91.55%) | PASS | True | 0.088855 |
| examples/tb_adder_8bit | 65558 | 65558 | 0 | 2026 | not collected | PASS | True | 0.972948 |
| examples/tb_alu_flat | 132 | 132 | 0 | 2026 | not collected | PASS | True | 0.087187 |
| examples/tb_alu_four_state | 10 | 10 | 0 | 2026 | not collected | PASS | True | 0.07391 |
| coverage/initial | 1116 | 1116 | 0 | 2026 | 138/142 (97.18%) | PASS | True | 0.18343 |
| coverage/closed | 1333 | 1333 | 0 | 2026 | 142/142 (100.00%) | PASS | True | 0.148442 |
| mutation/clean_after_mutation | 32 | 32 | 0 | 2026 | 102/142 (71.83%) | PASS | True | 0.125593 |
| waveform/directed | 116 | 116 | 0 | 2026 | 130/142 (91.55%) | PASS | True | 0.166837 |
| random/random | 1000 | 1000 | 0 | 2026 | 138/142 (97.18%) | PASS | True | 0.095886 |

## Coverage closure

Standard initial: 138/142 (97.1831%).
After directed closure: 142/142 (100.0000%).
Initial missing bins: shift.cross.3.clear, shift.cross.4.clear, shift.cross.5.clear, shift.cross.6.clear.
Final uncovered bins: [].
The denominator is the 142 reachable bins defined in COVERAGE_PLAN.md; this is
not code coverage. The closed run contains 116 directed, 1,000 biased random,
and 217 closure transactions, each actually checked. Replay counts are not unique
input-space counts. Exhaustive simulation separately checked 524,288
distinct known-input combinations and completed in 24.183 seconds.

## Negative testing and properties

16 Python unit/integration tests passed in
3.421 seconds. These include a faulty XOR
DUT subprocess, missing-simulator error, invalid count, missing/out-of-order rows,
malformed stimulus, masked unknown inputs and unknown expected values; expected failures returned nonzero.
The regression performed 60 DUT metamorphic checks over
90 transactions, as well as a stable-output check on every bridge transaction.
Same-seed regenerated vectors matched, and the initial/replay stimulus and result
CSV SHA-256 hashes matched exactly.

| Isolated mutant | Checked | Mismatches | Simulator exit | Verifier correctly rejected |
|---|---:|---:|---:|---|
| wrong_add | 32 | 3 | 1 | True |
| unknown_add | 32 | 3 | 1 | True |

Mutation rejection is an expected failure of faulty RTL. It is not a passing
faulty-DUT simulation. The clean RTL then passed 32 known-answer transactions.
No production source was modified for mutation testing. Mutants are generated
under ignored results directories. Mutation evidence logs are preserved under
`docs/evidence/`.

The main regression checked 69,387 clean transactions including examples
and replay (3,687 bridge transactions), excluding intentionally
faulty fixtures. The examples account for 65,558 adder checks, 132 flat ALU checks,
and 10 targeted four-state checks. These counts intentionally include repetition.

<!-- github-actions:start -->
## GitHub Actions verification (separate from local experiments)

**VERIFIED:** [run #1](https://github.com/Vinh-Duy/RTL-Verification-Core-ALU/actions/runs/38939887081) succeeded for
`cdc8e24494e5237448a241f4361e26cc58b4f33d`; [run #2](https://github.com/Vinh-Duy/RTL-Verification-Core-ALU/actions/runs/38943467205) also succeeded for
`1621da9b2d9d395698cc23a3dfc3ecf2e66e905d`. Both were push runs on `main` on
October 16, 2026 UTC (October 17 in UTC+7). Public run pages and API metadata
confirm the commit identities and successful conclusions. Separate metadata
records are [run #1](evidence/github-actions-1.json) and
[run #2](evidence/github-actions-2.json); these are not simulator logs.

Both `portable` jobs used `ubuntu-24.04`, with Python 3.12 selected by the workflow.
GitHub reports successful simulator installation, regression
(`make regression SEED=2026 COUNT=1000`), exhaustive simulation (`make exhaustive`),
waveform generation (`make waveform`) and artifact upload. The regression covers
unit/integration tests, RTL lint, directed/random checks, custom functional coverage,
metamorphic properties, negative/mutation tests and reproducibility. Successful
Icarus/Verilator installation and regression steps, together with the committed
commands, support Verilator RTL lint passing in CI. Local Verilator execution is a
separate limitation: it was unavailable in both the original and final-review runs.

Both public pages list `verification-evidence` artifacts. Detailed CI logs and
artifact contents were not independently inspected; exact CI tool versions,
transaction counts, bin hits and per-test runtimes are not claimed from status
alone. All numerical tables above and `evidence/final.json` preserve the original
macOS measurements. Fresh local checks at base commit `1621da9` are recorded
separately in [FINAL_REVIEW.md](FINAL_REVIEW.md). CI job duration is not a measured
ALU simulation-performance result.

**FIXED:** both historical runs reported a non-failing Node.js 20 deprecation
warning. The working-tree workflow now uses `actions/checkout@v7`,
`actions/setup-python@v7` and `actions/upload-artifact@v7`; the verified stable
release manifests use Node.js 24. Ubuntu 24.04, Python 3.12, permissions, verification
commands and artifact settings are unchanged. See the
[action release evidence](evidence/review-1621da9/action-releases.json).
The updated action versions were executed successfully in the later phase runs
listed in [EVIDENCE_INDEX.md](EVIDENCE_INDEX.md); those runs supersede the
earlier historical records for CI status.

Advanced OOP/native covergroups remain **NOT RUN on a suitable simulator** and
NOT RUN locally. GitHub [run 41591123907](https://github.com/Vinh-Duy/RTL-Verification-Core-ALU/actions/runs/41591123907)
reports overall workflow success and lists an advanced evidence artifact, but
the available evidence does not establish suitable simulator execution. No
advanced transaction count, pass result, or native coverage percentage is
claimed. The 142-bin plan is custom functional coverage, not code coverage or
native covergroup coverage. Local 142/142 results are not relabeled as CI
measurements. Each CI conclusion applies only to its recorded commit.
<!-- github-actions:end -->

## Formal verification status (separate from simulation)

An independent Yosys SAT miter and carry-truncating ADD negative control have
been added. GitHub Actions [run #4](https://github.com/Vinh-Duy/RTL-Verification-Core-ALU/actions/runs/40522416479)
passed for commit `68a0f9f`: its formal job completed `make formal` successfully
and uploaded `formal-evidence`. The runner exits successfully only when the miter
proves output equality and the faulty ADD control produces the expected
counterexample. Local formal execution remains **NOT RUN** because Yosys is
unavailable. The original measurement table remains historical and unchanged.
Run/job metadata is in [github-actions-formal.json](evidence/github-actions-formal.json);
the artifact's detailed logs and exact Yosys version were not downloaded here.
See [formal verification notes](FORMAL_VERIFICATION.md) for the scope and assumptions.

## Remaining verification limits

- Icarus warning-enabled RTL elaboration: PASS, no emitted warnings on revised RTL.
- Verilator lint (original local experiment): NOT RUN: executable unavailable. See the separate CI result above.
- Advanced OOP and native covergroups: NOT RUN on a suitable simulator; NOT RUN locally. The CI workflow status is not treated as a suite pass.
- GTKWave interactive viewing/screenshot: NOT RUN; real VCD generated by Icarus.
- Synthesis, physical timing, code coverage: not performed.
- Formal SAT proof and negative control: PASS in CI run #4; NOT RUN locally (Yosys unavailable).

## Reproduction

```sh
make clean
make lint
make regression SEED=2026 COUNT=1000
make test-random SEED=2026 COUNT=1000
make exhaustive
make test
make coverage
make mutation
make waveform
python3 -m verification.run --mode random --count 100 --seed 2026 --output results/smoke
python3 -m verification.run --mode random --count 10000 --seed 2026 --output results/extended
python3 -m verification.run --mode random --count 1000 --seed 2027 --output results/alternate_seed
python3 -m unittest discover -s tests -v > results/unit_tests.log 2>&1
python3 scripts/export_results.py
```

Each report also records the actual invocation, environment and source SHA-256
hashes. Re-export refuses stale source hashes or unsuccessful runs. Runtime and
platform strings will differ on other computers. See VERIFICATION_REPORT.md for
interpretation and limitations.
