# Stage 4B.5B-R1 — Multiplication Transition Closure

## Verdict

**PASS — PRODUCTION MULTIPLICATION OPERATION-LEVEL CORRECTNESS ESTABLISHED.**

The claim is deliberately scoped to one accepted unsigned MUL request, its
registered full-width result, response availability/state, and response hold
under backpressure. It is not a proof of arbitrary multi-transaction or
multi-opcode protocol correctness.

## Depth-2 discrepancy

The historic WIDTH=16 and WIDTH=32 `mul_w*_bmc2` jobs used reset-initialized
harnesses and stopped after checking steps 0 and 1. The accepted request is
reached at step 2 and its associated response assertion first applies at step
3. The original PASS results therefore did **not** evaluate the multiplication
response assertion and are withdrawn as multiplication-correctness evidence.
Their original configs, generated models, and logs remain preserved.

The earliest meaningful reset-based assertion check is step 3. Equivalent
depth-4 production and upper-truncation mutant jobs were run for WIDTH=8, 16,
and 32. Production passed at all three widths; the corresponding mutant
failed the product assertion at step 3 at all three widths.

## Universal one-step production transition

The production assignment in [execution_unit.sv](../../../rtl/execution_unit.sv)
is `3'd2: resp_result <= req_a * req_b;`. The formal DUT is the observed-port
mirror in `formal/execution_unit/observed/execution_unit_observed.sv`; a
source comparison confirms that its only changes from production are added
debug outputs and their continuous assignments. No production RTL was changed.

The `mul_transition_local` harness leaves DUT state unconstrained, assumes
only `rst_n` remains high and `req_opcode` is MUL, and does not assume
`req_valid`, request acceptance, reset-only initialization, or an operand
range. It stores operands only after the actual `req_valid && req_ready`
acceptance condition. Its assertions check that the immediately following
state is RESPONSE, `resp_valid` is asserted, the opcode is MUL, the forwarded
response equals the full product, and a stalled response remains available
with unchanged data. The accepted-request cover confirms that the
acceptance guard is satisfiable independently of the assertions.

At each width, SBY/Z3 `mode bmc`, depth 3, exhaustively checks the symbolic
single transition from an arbitrary current state; the assertions are
evaluated on the state immediately following an accepted request. This is a
universal local transition result, not a bounded arbitrary-sequence result.

The generated Yosys model contains the registered production `$mul` with
unsigned A/B operands and full-width Y:

| WIDTH | A_WIDTH | B_WIDTH | Y_WIDTH | Signed flags |
|---:|---:|---:|---:|---|
| 8 | 8 | 8 | 16 | A_SIGNED=0, B_SIGNED=0 |
| 16 | 16 | 16 | 32 | A_SIGNED=0, B_SIGNED=0 |
| 32 | 32 | 32 | 64 | A_SIGNED=0, B_SIGNED=0 |

The model connects A/B to the full-width request inputs, and the registered
response path is checked at the output port. Explicit `chparam -set WIDTH N`
overrides are present in each configuration.

## Results by width

| WIDTH | Assertion antecedent | Reset-based production BMC | Universal one-step local BMC | Full-width truncation control | Required covers |
|---:|---|---|---|---|---|
| 8 | Reachable; acceptance step 2, response step 3 | PASS, depth 4; checks response assertion | PASS, depth 3; arbitrary current state | FAIL at product assertion, step 3 | All five reached |
| 16 | Reachable; acceptance step 2, response step 3 | PASS, depth 4; checks response assertion | PASS, depth 3; arbitrary current state | FAIL at product assertion, step 3 | All five reached |
| 32 | Reachable; acceptance step 2, response step 3 | PASS, depth 4; checks response assertion | PASS, depth 3; arbitrary current state | FAIL at product assertion, step 3 | All five reached |

The five reset-based cover goals are: accepted MUL request, associated
available response, nonzero upper product half, maximum unsigned operands,
and response held under backpressure. The accepted request and maximum-input
cover are reached at step 2; associated response, upper-half, and stall
covers are reached at step 3. The harness starts in reset, fixes only the
opcode to MUL, and expresses acceptance in the request/ready guard. Cover
witnesses therefore represent accepted MUL transactions rather than an
arbitrary initial RESPONSE state.

The local no-reset cover independently reaches an accepted request at step 1
and its associated response at step 2.

## Negative controls and replay

The original upper-truncation mutant was fingerprinted and checked at its
registered response assignment. It changes the product to a WIDTH-bit
self-sized expression before zero-extension, so its upper product bits are
lost. Equivalent depth-4 jobs semantically detect it at every supported
width. The local depth-3 transition job also detects it at every width.

Additional WIDTH=16 semantic mutation challenges detected:

- Wrong multiplication operand selection: product assertion fails at step 2.
- Wrong operation selection: product assertion fails at step 2.
- Incorrect response-valid forwarding: response availability/stability
  assertion fails (the mutated `resp_valid` is based on IDLE rather than
  RESPONSE).

These were semantic counterexamples, not compile or induction failures.

Witness-derived Icarus replay used race-free negedge stimulus, actual request
acceptance, an independent fixed arbitrary-precision expected product, and
response backpressure checks:

- WIDTH=8: `0x44 * 0xcc = 0x3630`; production matched, truncation mutant
  returned `0x0030`.
- WIDTH=16: `0xc540 * 0x437d = 0x34001040`; production matched, truncation
  mutant returned `0x00001040`.
- WIDTH=32 corrected witness replay: `0x71b681c2 * 0x01200005 = 0x007fed5432d088ca`; production passed. Historical text previously showed `0x71db682c`; it is superseded by the actual formal witness operand.
  matched, truncation mutant returned `0x000000006ac908dc`.

The WIDTH=16/32 values are formal witness-derived inputs. The WIDTH=8 replay
is also retained with its formal witness. These replays corroborate the
counterexamples; the universal transition result comes from formal, not
simulation.

## Evidence

The proof ledger is [MULTIPLICATION_R1_PROOF_LEDGER.json](./MULTIPLICATION_R1_PROOF_LEDGER.json);
remaining obligations are listed in
[MULTIPLICATION_R1_RESIDUAL_OBLIGATIONS.md](./MULTIPLICATION_R1_RESIDUAL_OBLIGATIONS.md).
The external evidence bundle is
`~/Documents/RTL-Verification-Evidence/STAGE4B5B_R1_EVIDENCE_BUNDLE.zip`.
Its archive SHA-256 is reported with the completed deliverables.
