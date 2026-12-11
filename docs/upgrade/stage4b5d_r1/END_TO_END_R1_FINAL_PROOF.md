# Stage 4B.5D-R1 — Production Proof Reconciliation and Final Validation

## Verdict

**PASS — the standalone ALU, all eight sequential operations, and the sampled-model transaction theorem are established for WIDTH=8,16,32.** The proof is composed from actual production-connected formal evidence, the accepted predecessor divider/multiplication/protocol evidence, and the reproduced independent transition queries. It does not depend on the withdrawn R0 `proof_runner.py` classifications.

The deliverables and raw evidence are indexed by [END_TO_END_R1_PREMISE_LEDGER.json](./END_TO_END_R1_PREMISE_LEDGER.json). The only non-claimed behavior is arbitrary physical asynchronous timing or unconditional eventual external transfer.

## Evidence disposition

The R0 runner's 18 transition and 24 standalone arithmetic results are **withdrawn**. Its transition comparisons paired manually constructed expressions with effectively identical expressions, and its response state, validity, and captured identity were fixed in result records. Its standalone arithmetic checks repeated the same expression on both sides; the multiplication expression was width-truncated before extension, and DIV used `ref=prod`. Those comparisons did not elaborate or prove production RTL. The historical runner and output are retained for audit only.

The independent production-connected fast-operation archive was verified against SHA-256 `8b14cb30cd22f33a382e6074afd9b1831cf4ad0cf3d07561fa167e80da8cc360`; all 49 payload manifest entries verified. Its 18 queries were reproduced locally against the actual archived Yosys DUT models. Each property has a SAT acceptance precondition, an UNSAT negated correct postcondition, and a SAT deliberately incorrect-oracle control. The local query bytes match the archived queries. The wrong-oracle controls test property sensitivity only; they are not RTL mutations.

The production standalone ALU source is `rtl/alu_parametric.sv`, SHA-256 `48d8b149d3aadac90d1b36578c70f140014e3275af0c2b0ddffb9423303b8a26`. The 24 fresh production-vs-independent-specification proofs use Yosys 0.71, explicit WIDTH and OPCODE elaboration, actual pre-techmap and mapped models, and raw solver logs. Every index row confirms input widths W, output widths 2W, actual parameters, and a successful exhaustive SAT equivalence proof over the complete operand domain.

The historical Stage 4B.2 archive does not contain a complete set of standalone raw Yosys logs. The repository's literal `F016` references are to synthetic width-mislabelling negative controls and preliminary bookkeeping, not a standalone ALU proof ID with a complete raw proof record. The F016 width-elaboration concern was therefore not accepted on labels or old result summaries: the 24 obligations were regenerated, and the historical raw logs available from prior session storage were separately indexed. This resolves the width-elaboration failure mode demonstrated by those negative controls. The new logs show the explicit elaborated WIDTH and OPCODE values and each elaborated model has W-bit operands and 2W-bit outputs. No historical width-mislabeled result is reused.

## Standalone ALU specification and result

For unsigned `a,b` in `[0,2^W-1]`, the independent specification produces a 2W-bit result:

| Opcode | Result |
|---|---|
| ADD | `zero_extend(a) + zero_extend(b)` |
| SUB | `(zero_extend(a) - zero_extend(b)) mod 2^(2W)` |
| MUL | Full unsigned product `a*b` |
| DIV | Zero if `b=0`; otherwise quotient in bits `[W-1:0]`, remainder in `[2W-1:W]` |
| AND, OR, XOR | The W-bit bitwise result, zero-extended to 2W |
| SHL | `zero_extend(a) << (b mod W)`, retained at 2W bits |

All 24 opcode/width obligations passed. The full-width multiplication result is checked against an independently extended reference product; ADD carry, SUB underflow, DIV-zero, quotient/remainder packing, bitwise extension, shift result width, and reduced shift count are included. The standalone ALU theorem is a combinational complete-domain equivalence result. It is not used by itself to infer sequential execution-unit correctness.

## Sequential operation premises

The sequential operation result is supported by 24 operation/width obligations:

| Operation family | WIDTH=8 | WIDTH=16 | WIDTH=32 | Evidence |
|---|---:|---:|---:|---|
| ADD, SUB, AND, OR, XOR, SHL | 6/6 | 6/6 | 6/6 | 18 reproduced universal transition queries over actual Yosys DUT models |
| MUL | 1/1 | 1/1 | 1/1 | Accepted production-connected multiplication R1 local transition proofs |
| DIV, nonzero divisor | 1/1 | 1/1 | 1/1 | Accepted divider R6 machine premises plus recurrence and Euclidean-induction composition |

The 18 fast queries assume sampled reset is high in both frames, current state is IDLE, and `req_valid && req_ready` accepts the specified opcode. They place no restriction on operand values. Their postcondition checks next-state RESPONSE, asserted `resp_valid`, deasserted `req_ready`, complete 2W payload, and captured `a`, `b`, and opcode. Model declarations confirm actual WIDTH=8/16/32. The source-model audit ties the models to Stage 4B.5C-R3 Yosys DUT models and confirms the observed production mirror differs only by added debug outputs and assignments.

For MUL, the accepted predecessor theorem is a universal local transition from the actual production operation: the accepted operands are retained, the full-width unsigned product is available in RESPONSE, and a stalled response remains stable. The old depth-2 reset-based result for W=16/32 did not reach the associated response assertion and is not used.

For nonzero DIV, the accepted R6 premise proves the active recurrence, divisor stability, counter progression, exact W-iteration termination, and final forwarding at all widths. The mathematical composition in the R6 proof establishes the processed dividend prefix, quotient/remainder recurrence, range preservation, and Euclidean uniqueness. The R5 bridge proves that live request inputs and stale payload do not change the active divider's captured transaction or arithmetic.

Divide-by-zero is handled separately from the nonzero Euclidean argument. The accepted R4 reset-initialized BMC configurations (`formal/execution_unit/r4/configs/divzero_w{8,16,32}.sby` and their solver logs) prove the response-state/valid/zero-payload transition when the prior sampled state is reset-released IDLE and an accepted DIV has `req_b=0`; their bound is 20 at W=8/16 and 36 at W=32. R1 additionally reproduces a direct production-connected one-step query over the actual R3 Yosys DUT models at all widths: the accepted-zero-divisor precondition is SAT, while the negated next-state RESPONSE, asserted `resp_valid`, deasserted `req_ready`, zero full-width result, and captured transaction-identity postcondition is UNSAT. This supplemental query closes the local zero-divisor operation premise without restarting the divider campaign.

The standalone ALU's SUB, DIV, and SHL semantics are not silently substituted for the execution unit's behavior: each has its own sequential premise. The local sequential result and captured identity are checked against the execution-unit contract, while the standalone ALU remains a separate theorem.

## End-to-end sampled-model theorem

Let a sampled history begin with reset establishing IDLE and no outstanding transaction. At each sampled step define acceptance as `rst_n && req_valid && req_ready`, transfer as `rst_n && resp_valid && resp_ready`, and flush as reset discarding an outstanding owner. Define a transaction independently of DUT state:

`T = (id, a, b, opcode, expected_W(a,b))`

where `id` is the monotonically ordered acceptance position and `expected_W` is the mathematical opcode specification above. The history-level invariant is:

1. **Ownership and conservation:** at most one accepted transaction is outstanding; over every finite reset-qualified prefix, `accepted = transferred + flushed + outstanding`. The owner is the oldest untransferred, unflushed acceptance. R5's independently audited sampled-model ownership/conservation proof provides the inductive protocol premise.
2. **Acceptance:** every legal handshake creates exactly one owner and captures its operands and opcode. The R5 protocol/capture results and R6 capture-mutation closure establish this for all supported widths.
3. **Operation correctness:** for each accepted owner, the operation-specific premise in the matrix above establishes the correct payload. ADD/SUB/AND/OR/XOR/SHL become available on their next sampled transition; MUL uses its accepted registered-result transition; nonzero DIV becomes available after exactly W active iterations; zero-divisor DIV uses its separate immediate path. R5's bridge prevents changing external inputs from retargeting a running divide.
4. **Availability and ownership:** availability means the internal response is valid in RESPONSE and belongs to the outstanding owner. The protocol transition and operation premises jointly establish that availability cannot occur without that owner and carries its expected full-width payload.
5. **Backpressure:** while `resp_valid && !resp_ready` and reset is inactive, the response remains valid, its payload and owner are stable, and no new request is accepted. This step preserves the invariant for any finite or indefinitely long stall.
6. **Transfer:** `resp_valid && resp_ready` transfers that exact owner once, preserves ordering, and returns the interface to the no-owner state. No duplicate or dropped transfer is permitted by the conservation premise.
7. **Reset:** reset flushes an outstanding owner and clears response availability; it cannot later reappear as a stale response. The corrected R1 simulation separately checks a pulse between active edges and subsequent recovery. The sampled theorem does not claim silicon-level asynchronous timing.
8. **Independence:** after transfer or reset flush, the next legal acceptance starts a fresh owner and expected result; prior operands, opcode, result, divider count, and response state cannot influence its identity or payload. This follows from reset/transfer transitions and the accepted capture, no-duplicate, and R5 independence premises.

### Induction

**Base case.** Reset establishes IDLE, `req_ready=1`, `resp_valid=0`, and no owner. The accepted-count, transferred-count, flushed-count, and outstanding-count relation is `0=0+0+0`.

**Inductive step.** Assume the invariant at a sampled boundary. If reset is asserted, the reset premise clears availability and flushes the existing owner, preserving conservation. Otherwise, in IDLE, no acceptance leaves the invariant unchanged; an acceptance creates exactly one owner and the relevant operation transition preserves its identity. In an active DIVIDE state, the R6 recurrence and R5 bridge retain that owner while progressing to exact availability. In RESPONSE, a stall preserves the same valid payload and owner; a transfer retires exactly that owner once. These cases are exhaustive under the accepted protocol transition relation and each preserves conservation and result/identity correspondence. Therefore the invariant holds for every finite reset-initialized sampled history by induction.

No downstream fairness assumption is made. The result establishes internal response availability and correctness, but **does not** claim that an external response will eventually transfer if `resp_ready` remains low indefinitely.

## Independent scoreboard, reset, and mutation validation

The independent event-driven scoreboard ran at W=8,16,32. It uses Python arbitrary-precision integer expected results and records actual external `ACCEPT`, `AVAILABLE`, `TRANSFER`, `STALL`, and `FLUSH` events. Each width used 55 deterministic directed/random transactions: 55 accepted, 54 transferred, one reset-flushed, and 54 available. It includes all eight opcodes, MUL/DIV and DIV/MUL orderings, ADD carry, SUB underflow, maximum products, nonzero quotient and remainder, zero divisor, shift boundaries, request-input noise during DIVIDE and stalls, long backpressure, and reset/recovery. The preserved `stimulus.hex`, expected integer vectors, event logs, and summaries are part of the evidence bundle.

The R1 final-iteration reset harness now applies an explicit startup reset and checks known IDLE before acceptance. At each width it observes a live nonzero DIV at count W-1, confirms transaction ownership and invalid response before the final iteration, pulses reset wholly between active edges, verifies flush/no stale response, and verifies a subsequent ADD. All three simulations pass. The result is directed digital simulation evidence, not a physical asynchronous timing proof. Previously accepted early/intermediate/completed-response reset cases remain preserved.

The targeted production-RTL mutation campaign generated and elaborated 21 real mutant variants: seven semantic errors (ADD carry truncation, SUB underflow truncation, wrong AND, wrong OR, wrong XOR, SHL result truncation, and missing SHL count reduction) at each of W=8,16,32. Baseline/mutant production-connected mismatch properties yielded SAT genuine payload witnesses in all 21 cases. All 21 exact formal witness operand sets were replayed against independent Icarus baseline and mutant simulations; each baseline matched the Python oracle and each mutant differed. The evidence records source diffs, source hashes, elaboration models/logs, SMT queries, solver results, witnesses, and replay logs. Previously accepted divider, multiplication, and protocol mutation evidence is reused, not rerun.

## Acceptance summary

| Requested result | R1 status |
|---|---|
| Standalone ALU actual-production correctness | **24/24 PROVEN**, full 2W outputs and actual W elaborations |
| Sequential execution-unit operation correctness | **24/24 premises established**: 18 fast + 3 MUL + 3 nonzero DIV, with DIV-zero separate |
| End-to-end sampled-model theorem | **ESTABLISHED by induction and discharged predecessor premises** |
| Mixed-opcode transaction correctness | **ESTABLISHED** by protocol theorem, R5 divider bridge, and independent scoreboard |
| Independent scoreboard | **PASS** at all widths; 165 accepted total, 162 transferred, 3 reset-flushed |
| Targeted real RTL arithmetic mutation sensitivity | **21/21 semantic mismatch witnesses and exact replays PASS** |
| Corrected final-iteration reset validation | **PASS** at all widths; initial reset, owner/count checks, flush, and recovery |
| Evidence reproducibility | **PASS**; all 49 independent fast archive payloads verified and all 18 local queries reproduced byte-identically |

The external bundle is `~/Documents/RTL-Verification-Evidence/STAGE4B5D_R1_EVIDENCE_BUNDLE.zip`. Its payload manifest is inside the archive; the archive SHA-256 sidecar is stored outside it.
