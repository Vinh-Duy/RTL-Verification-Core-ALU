# Counterexample Replay Report

## Replayed

- Sequential qualification: 4-bit counter BMC counterexample replayed with Icarus; the independent assertion failed at its expected state.
- Protocol mutant: `dropped_response` replayed with Icarus; replay output reported the corresponding assertion violation.
- Arithmetic mutant: `standalone_shl` replayed with Icarus; replay output reported the SHL assertion violation.

Original SBY VCD and generated Verilog witness testbenches remain preserved externally.

## Limitations

- Replay uses only generated witness sequences and no speculative witness substitution.
- Four-state X handling in Icarus is not equivalent to the two-state SBY model for every unspecified control value.
