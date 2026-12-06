# Formal and Synthesis Readiness

## Formal

PARTIAL/BLOCKED. Yosys 0.71 and Z3 5.4.2 are operational for synthesis and direct SAT smoke. A Yosys SAT pass/fail smoke test returned SUCCESS for a true property and FAIL with a counterexample for a false property. SymbiYosys did not complete because its YoWASP SMT engine could not initialize a solver process, so no actual DUT property is reported as formal proof. The intended harness remains WIDTH=8, 16, or 32 with explicit reset assumptions and downstream response-ready assumptions.

## Synthesis

PASS for preliminary elaboration/synthesis. Yosys 0.71 synthesized the execution unit and arithmetic core at WIDTH=8,16,32. No latches were inferred for execution-unit combinational outputs. The execution unit contains no `$div` or `$mod` cells; the arithmetic core contains one `$div` and one `$mod` cell at each width. All synthesis exit codes were zero. These are generic RTLIL proxy counts, not silicon area or timing.
