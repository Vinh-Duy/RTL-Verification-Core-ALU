# Stage 4B.5C-R6 — Final Validation Acceptance

## Overall verdict

**PASS — TARGETED PROTOCOL VALIDATION CLOSURE ESTABLISHED.**

## F028 capture disposition

### Wrong operand capture
- External-interface equivalence: PASS at WIDTH=8,16,32 through reset-synchronized 8-cycle BMC miters comparing req_ready, resp_valid and resp_result.
- Internal capture-property violation: PASS at all widths; dedicated Icarus replay observed `dut.op_a != req_a`.
- Replay classification: witness-derived directed replay, not an exact external SMT witness.

### Wrong opcode capture
- External-interface equivalence: PASS at WIDTH=8,16,32 through reset-synchronized 8-cycle BMC miters.
- Internal capture-property violation: PASS at all widths; dedicated Icarus replay observed `dut.op_code != req_opcode`.
- Replay classification: witness-derived directed replay.

### Captured-divisor mutant
- Mutant: `op_b <= 0` instead of accepted `req_b`.
- Elaboration: PASS at all widths.
- Reset-initialized nonzero division replay: baseline passes 13/3=quotient 4, remainder 1; mutant fails at all widths with an externally incorrect result (`got=0dff`, `000dffff`, `0000000dffffffff` for 8/16/32).

## Duplicate-response mutation

A real post-transfer duplicate mutant keeps RESPONSE state after `resp_ready` and was elaborated at all widths. Baseline transfers once and then has `resp_valid=0`; the mutant fails with `resp_valid` remaining asserted after transfer.

## F029 mixed-opcode simulation

The strengthened R5 mixed-opcode simulation passed at WIDTH=8,16,32, including all eight opcodes, MUL/DIV and DIV/MUL, divide zero, maximum inputs, stall, reset/recovery and exact quotient/remainder checks for 13/3 and maximum unsigned/nonzero division.

## Asynchronous reset

A race-free R6 test passed at all widths for:

- early division reset,
- intermediate division reset,
- final-boundary-before-completion reset,
- completed-response stall reset,
- repeated reset,
- successful mixed arithmetic recovery.

This remains directed Icarus evidence; arbitrary asynchronous timing is not claimed.

## F030/F031 mutation count

Historical directed simulation count:

- 24/30 semantic kills.
- 6/30 capture survivors.

The six survivors are now resolved separately: external-interface equivalent and internal-capture property violations. This does not change the historical directed-simulation count.

## Replay classifications

- External equivalence: SBY BMC proof, not replay.
- Internal capture mutants: baseline/mutant Icarus replay-derived violation.
- Captured-divisor mutant: reset-initialized directed replay; genuine visible arithmetic kill.
- Post-transfer duplicate mutant: reset-initialized directed replay; genuine visible no-duplicate violation.
