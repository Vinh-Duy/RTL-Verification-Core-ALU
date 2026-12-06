# Stage 4A Proof Pilot Report

## WIDTH=8 arithmetic SAT

The production post-repair parameterized core was compared in the existing non-DIV-compatible 8-bit miter to the legacy arithmetic core. Yosys 0.71 returned `SAT proof finished - no model found: SUCCESS!` in `evidence/pilots/post_repair_width8_sat.log`.

## WIDTH=8 execution unit

The complete `rtl/execution_unit.sv` module was elaborated with a verification-only SVA harness and SBY `smtbmc z3`, depth 40. It passed through step 39 with no assertion failure. This is a bounded pass, not unbounded proof. Runtime was 48 seconds wall clock and 32 seconds process time.

## WIDTH=16 and WIDTH=32

Harnesses were not claimed operationally qualified because parameterized pilot elaboration for those widths was not completed. It is an explicit readiness gap, not a pass.

## Divider pilot

No full divider arithmetic proof was executed in Stage 4A. The RTL mapping and mathematical derivation are documented; comprehensive invariant proofs are assigned to Stage 4B.
