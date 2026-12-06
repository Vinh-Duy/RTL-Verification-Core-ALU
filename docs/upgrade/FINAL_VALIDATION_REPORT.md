# Final Validation Report

> Historical local regression snapshot. Its “not run” formal/tool rows below describe that snapshot; later scoped formal results are recorded under Stage 4B.5 and in the current handoff/evidence register.

## Initial state

Clean `main` HEAD `dc5c792`. Legacy RTL, tests, evidence, and formal infrastructure remained untouched.

## Implemented

- Parameterized arithmetic core for 8/16/32-bit operands.
- Single-outstanding execution unit with ready/valid requests and responses.
- Iterative restoring divider without combinational division/modulo in the divider state.
- Stable response payload under backpressure and active-low reset flush behavior.
- Independent transaction oracle and Icarus transaction bench.

## Results

- Unit suite: PASS, 45 tests.
- Baseline directed: PASS, 116 checked, 0 failed.
- Baseline examples: PASS.
- Sequential 8-bit: PASS, 200/200.
- Sequential 16-bit: PASS, 200/200.
- Sequential 32-bit: PASS, 200/200.
- RTL compile: PASS for both new modules with Icarus 13.0; Icarus reports one always_* sensitivity warning.

## Not run / blocked

- Exhaustive legacy target was not rerun in this final pass.
- Formal properties: NOT RUN, Yosys/Z3 unavailable.
- Formal mutation: NOT RUN locally, Yosys unavailable.
- Advanced Verilator suite: NOT RUN locally.
- Yosys synthesis: NOT RUN locally.
- Hosted CI: NOT RUN; no hosted workflow execution was available.

## Verdict

PASS for the implemented local arithmetic and transaction scopes. Overall upgrade acceptance remains BLOCKED until formal, synthesis, mutation, and hosted validation are available and executed.

## Later scoped formal update

Subsequent local runs recovered the Yosys/SBY/Z3 toolchain and produced the operation-level divider and multiplication results documented in `stage4b5a_r6/` and `stage4b5b_r1/`. These results do not close arbitrary multi-transaction protocol correctness, reset/resume, all divide-by-zero behavior, or hosted CI. The historical measurements above are preserved as recorded.
