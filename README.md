# Parameterized RTL Execution Unit — Design and Formal Verification

**RTL-Verification-Core-ALU** implements an unsigned combinational ALU and a separate clocked execution unit in SystemVerilog. Both support 8-, 16-, and 32-bit operands and return a result twice the operand width. The execution unit adds a single-outstanding ready/valid interface, a registered full-width multiplier result, and a restoring divider that computes one quotient bit per cycle. The original 8-bit ALU remains a separate, exhaustively tested baseline.

The verification work connects arithmetic correctness to transaction behavior. Independent integer models check simulated results, production-connected formal models check arithmetic and state transitions, and injected RTL faults test whether the checkers detect incorrect behavior. Together, the accepted operation and protocol premises establish end-to-end correctness for arbitrary reset-initialized histories in the sampled model.

## Key results

- **24 standalone arithmetic proofs** cover all eight opcodes at all three widths over the complete known-binary operand domain.
- **24 sequential operation premises**, plus separate divide-by-zero checks at all three widths, connect accepted requests to the correct registered result and response availability.
- **Transaction correctness is compositionally established** for mixed opcodes, including request identity, in-order transfer, stable backpressure, reset flush, and conservation.
- **21 targeted execution-unit RTL mutants** produced formal payload mismatches. Icarus replay of every exact witness confirmed that the baseline matched the Python oracle and the mutant differed.
- **524,288 legacy input combinations** passed exhaustive simulation. A separate exhaustive campaign reproduced and verified the repair of a shift-sizing defect in the parameterized ALU.

## Architecture

The [standalone ALU](rtl/alu_parametric.sv) computes all eight operations combinationally. The [execution unit](rtl/execution_unit.sv) implements its own registered response logic and iterative divider. The diagram follows the execution unit's active response datapaths. [Microarchitecture notes](docs/upgrade/MICROARCHITECTURE.md)

```mermaid
flowchart LR
    Req["Request inputs<br/>req_a, req_b, req_opcode, req_valid"]
    ReqReady["req_ready output"]
    Ctrl["Control FSM<br/>IDLE, DIVIDE, RESPONSE"]
    Capture["Captured operands and opcode"]
    Fast["Combinational ADD, SUB,<br/>AND, OR, XOR, SHL"]
    Mul["Combinational unsigned multiplier"]
    Div["Restoring divider<br/>dividend, remainder, quotient, iteration counter"]
    Zero["Divide-by-zero result"]
    Result["resp_result register"]
    Resp["Response outputs<br/>resp_valid, resp_result"]
    Ready["resp_ready input"]

    Req --> Ctrl
    Ctrl -->|"High in IDLE"| ReqReady
    Ctrl -->|"Accept request"| Capture
    Req --> Fast
    Req --> Mul
    Req -->|"Initialize dividend on nonzero DIV"| Div
    Capture -->|"Captured divisor"| Div
    Ctrl -->|"Advance a DIVIDE iteration"| Div
    Ctrl -->|"Accepted DIV with zero divisor"| Zero
    Fast -->|"Register on acceptance"| Result
    Mul -->|"Register on acceptance"| Result
    Div -->|"Register on final iteration"| Result
    Zero --> Result
    Result --> Resp
    Ctrl -->|"Valid in RESPONSE with reset released"| Resp
    Ready --> Ctrl
```

## RTL contract

For operand width `W`, the inputs are unsigned `W`-bit values `a` and `b` and a 3-bit opcode. The result is `2W` bits wide.

| Opcode | Operation | Result in the parameterized ALU and execution unit |
| --- | --- | --- |
| `000` | ADD | Full unsigned sum, including carry out of bit `W-1` |
| `001` | SUB | Unsigned difference modulo 2<sup>2W</sup>, preserving the full-width underflow pattern |
| `010` | MUL | Full unsigned product |
| `011` | DIV | For nonzero `b`, remainder in the upper `W` bits and floor quotient in the lower `W` bits. Zero across all result bits when `b = 0` |
| `100` | AND | Bitwise AND, zero-extended |
| `101` | OR | Bitwise OR, zero-extended |
| `110` | XOR | Bitwise XOR, zero-extended |
| `111` | SHL | Zero-extend `a` to the result width, then shift left by `b mod W` |

The [legacy 8-bit ALU](rtl/alu_8bit.sv) uses the same opcode map, returns a quotient-only DIV result, and takes the shift count from `b[2:0]`. [Legacy specification](docs/ALU_SPECIFICATION.md)

- **Acceptance and latency.** With reset released, a rising edge with `req_valid && req_ready` accepts a request. ADD, SUB, MUL, AND, OR, XOR, SHL, and zero-divisor DIV register the result at that edge and enter `RESPONSE`. MUL evaluates an unsigned product combinationally before registration. Nonzero DIV enters `DIVIDE` and exposes its result after exactly `W` subsequent iteration edges if uninterrupted by reset.
- **Division.** The divider consumes the accepted dividend most-significant bit first. Each iteration shifts that bit into a `W+1`-bit trial remainder, compares the trial with the captured divisor, and conditionally subtracts it to generate the next quotient bit. The final iteration forwards both result fields.
- **Transfer and backpressure.** A rising edge with `resp_valid && resp_ready` transfers the current result and returns the FSM to `IDLE`. While a valid response is stalled, the payload stays stable and `req_ready` stays low. Request acceptance and response transfer occur on separate edges.
- **Reset.** Active-low asynchronous reset returns the FSM to `IDLE`, clears registered state, and flushes a running operation or pending response. Handshakes are qualified by reset release. [Execution-unit specification](docs/upgrade/EXECUTION_UNIT_SPEC.md)

## Verification methodology

1. **Simulation.** Directed vectors exercise overflow, underflow, shift boundaries, zero divisors, and stall or reset scenarios. Seeded pseudo-random vectors broaden operand and opcode coverage. The legacy suite also checks metamorphic relations, tracks custom functional coverage, and enumerates every known-binary input and opcode. A separate class-based SystemVerilog suite implements constrained-random stimulus and native covergroups. [Coverage plan](docs/COVERAGE_PLAN.md) · [Advanced suite](docs/ADVANCED_SUITE.md)
2. **Independent reference checking.** Python integer models compute expected legacy and execution-unit results independently of the RTL. The event-driven scoreboard checks actual acceptance, availability, transfer, stall, and flush events, including response payload and latency. [Legacy model](verification/model.py) · [Execution-unit model](verification/sequential_model.py) · [Scoreboard](formal/execution_unit/4b5d/scoreboard_runner.py)
3. **Formal arithmetic and protocol.** Yosys SAT compares the standalone ALU with an independent SystemVerilog specification for every width and opcode. Production-connected transition queries check fast responses, multiplication, and the zero-divisor path. The nonzero divider uses machine-checked recurrence, range, and termination premises with a Euclidean arithmetic argument. Protocol and arithmetic premises compose by induction over sampled histories. [Standalone miter](formal/alu_parametric_miter_independent.sv) · [Divider proof](docs/upgrade/stage4b5a_r6/DIVIDER_R6_CONSTRUCTIVE_PROOF.md)
4. **Mutation and replay.** Targeted mutants exercise failure modes such as lost carry or shift bits, incorrect bitwise operators, and protocol faults. The arithmetic campaign solves for operands that cause a payload mismatch, then replays the exact operands against baseline and mutant RTL with an independent Python expectation. Protocol replay and local wrong-oracle controls have separate evidence and scopes. [Mutation witness results](formal/execution_unit/4b5d/formal_mutation_results/witness_replay_results.json) · [Protocol validation](docs/upgrade/stage4b5c_r6/PROTOCOL_R6_FINAL_ACCEPTANCE.md)

## Verification results

The latest local acceptance is [Stage 4B.5D-R1](docs/upgrade/stage4b5d_r1/END_TO_END_R1_FINAL_PROOF.md). Its [premise ledger](docs/upgrade/stage4b5d_r1/END_TO_END_R1_PREMISE_LEDGER.json) traces each claim to its evidence.

| Target | Operand width | Method and accepted result |
| --- | --- | --- |
| Legacy ALU | 8 | **SIMULATION PASS** for all 524,288 known-binary operand/opcode combinations with zero mismatches. The portable flow separately reached 142/142 defined custom functional coverage bins. [Recorded results](docs/RESULTS.md) |
| Legacy formal mutation audit | 8 | **7/7 targeted semantic mutants detected** with independently validated SAT counterexamples and Icarus replay. [Legacy mutation audit](docs/FORMAL_MUTATION_AUDIT.md) |
| Standalone parameterized ALU | 8, 16, 32 | **PROVEN** for all 24 opcode/width pairs using exhaustive combinational SAT equivalence. The elaborated DUT and independent specification are compared across the entire result. [Proof index](formal/execution_unit/4b5d/standalone_artifacts/standalone_proof_index.json) |
| Sequential ADD, SUB, AND, OR, XOR, SHL | 8, 16, 32 | **PROVEN** for 18 accepted-request transitions with reset released in both sampled states. Each query checks the full payload, captured operands and opcode, and next response state with unrestricted operand values. [Transition audit](formal/execution_unit/4b5d/independent_fast_proofs/README.md) |
| Sequential MUL | 8, 16, 32 | **PROVEN** for the local accepted-MUL transition and stalled-response hold. Reset-initialized checks are a separate **BOUNDED PASS** at depth 4. [Multiplication evidence](docs/upgrade/stage4b5b_r1/MULTIPLICATION_R1_FINAL_PROOF.md) |
| Sequential DIV, nonzero divisor | 8, 16, 32 | **COMPOSITIONALLY ESTABLISHED** for one uninterrupted accepted operation. Machine-checked premises and Euclidean induction establish exact iteration count and quotient/remainder forwarding. [Divider proof](docs/upgrade/stage4b5a_r6/DIVIDER_R6_CONSTRUCTIVE_PROOF.md) |
| Sequential DIV, zero divisor | 8, 16, 32 | **PROVEN** for the local accepted-request transition to a valid all-zero response. These three local checks are separate from the 24 sequential operation premises. [Final proof](docs/upgrade/stage4b5d_r1/END_TO_END_R1_FINAL_PROOF.md#sequential-operation-premises) |
| End-to-end transaction correctness | 8, 16, 32 | **COMPOSITIONALLY ESTABLISHED** by induction over reset-initialized sampled histories. The arithmetic and ownership premises establish correct ordered payloads, stable backpressure, reset flush, and conservation. [Sampled-model theorem](docs/upgrade/stage4b5d_r1/END_TO_END_R1_FINAL_PROOF.md#end-to-end-sampled-model-theorem) |
| Mixed-opcode scoreboard and reset | 8, 16, 32 | **SIMULATION PASS** at each width with 55 accepted, 54 transferred, and one reset-flushed request. Separate directed tests pulsed reset between active clock edges before the final divider iteration and verified flush and recovery. [Scoreboard and reset evidence](docs/upgrade/stage4b5d_r1/END_TO_END_R1_FINAL_PROOF.md#independent-scoreboard-reset-and-mutation-validation) |
| Targeted execution-unit arithmetic mutants | 8, 16, 32 | **21/21 formal mismatch witnesses and exact simulation replays** across seven fault patterns at each width. [Mutation evidence](formal/execution_unit/4b5d/formal_mutation_results/formal_mutation_results.json) |

In the sampled theorem, the one outstanding owner is the oldest accepted request that has yet to transfer or be flushed. At every finite prefix, **accepted = transferred + flushed + outstanding**. The proof combines production-connected local checks with a sampled ownership model and constructive induction. The scoreboard independently exercises mixed arithmetic, live input changes while busy, long stalls, and reset recovery.

The acceptance ledger excludes the withdrawn R0 arithmetic and transition classifications and the shallow MUL runs that stopped before the response assertion. An older conservation run remained **UNKNOWN** after its induction step failed. The accepted sampled conservation result comes from the later ownership proof. [Evidence disposition](docs/upgrade/stage4b5d_r1/END_TO_END_R1_FINAL_PROOF.md#evidence-disposition) · [Protocol premise](docs/upgrade/stage4b5c_r5/PROTOCOL_R5_FINAL_ACCEPTANCE.md)

## Engineering case study — shift-result truncation

The original parameterized combinational SHL expression zero-extended the result of a shift inside a concatenation. SystemVerilog sizes that concatenation operand independently, so the shift used a `W`-bit left operand and discarded upper bits before extension. At `W=8`, `0x02 << 7` returned `0x0000` instead of `0x0100`. The sequential response path already widened its left operand before shifting. [Root cause](docs/upgrade/stage3a/STAGE3A_ROOT_CAUSE_ANALYSIS.md) · [Datapath comparison](docs/upgrade/stage3b/STAGE3B_SEQUENTIAL_DISCREPANCY_CLOSURE.md)

The repair extended the operand to `2W` before shifting. The independent 8-bit audit reproduced **49,216 mismatches** before the repair and **zero mismatches in 524,288 cases** afterward. Yosys SAT found a pre-repair witness and proved the repaired 8-bit non-DIV compatibility miter. The later independent standalone miter proved SHL across all operand pairs at each supported width. [Independent repair acceptance](docs/upgrade/stage3b/STAGE3B_FINAL_INDEPENDENT_REPAIR_ACCEPTANCE.md) · [Current standalone proofs](formal/execution_unit/4b5d/standalone_artifacts/standalone_proof_index.json)

## Repository layout

```text
rtl/                     Legacy ALU, parameterized ALU, and execution-unit RTL
tb/                      Simulation testbenches and stimulus bridges
verification/            Python reference models, stimulus, coverage, and runner
tests/                   Python unit and infrastructure tests
formal/                  Arithmetic specifications, miters, and SAT runners
  execution_unit/        Sequential harnesses, solver jobs, and witness replay
scripts/                 Simulation and evidence runners
docs/                    Specifications, results, and evidence indexes
  upgrade/               Parameterized design and verification reports
```

## Reproduce representative checks

Run from the repository root. The simulation flow uses Python 3.10–3.14, GNU Make, and Icarus Verilog (`iverilog` and `vvp`). The Python runners use the standard library.

```sh
make test
make regression SEED=2026 COUNT=1000
make sequential SEED=2026 COUNT=200
python3 formal/execution_unit/4b5d/scoreboard_runner.py results/r1-scoreboard
```

The portable regression exercises the legacy suite. The sequential target runs directed and seeded-random vectors at all three widths. The separate R1 scoreboard checks transaction events. Generated outputs for these commands go under `results/`.

For representative formal checks, use Yosys with SAT support, and add SymbiYosys (`sby`) and Z3 for the bounded multiplication task. The R1 standalone evidence used Yosys 0.71.

```sh
make formal
python3 formal/execution_unit/4b5d/standalone_proof_runner_r1.py \
  --yosys yosys --widths 8 --opcodes 7 --output results/r1-shl-w8
sby -d results/formal-mul-w8-bmc formal/execution_unit/4b5b/configs/mul_w8_bmc_r1.sby
```

These commands check legacy SAT equivalence and its negative control, standalone 8-bit SHL equivalence, and the depth-4 reset-initialized 8-bit MUL property, respectively. Use a fresh SBY output directory for each repeat.

`make exhaustive` runs the full legacy input sweep. `make formal-mutation` runs the legacy formal mutation audit with Yosys and Icarus. Allow more solver time for full-width proof matrices, divider induction, and execution-unit mutation campaigns. The R1 report and premise ledger identify the archived models, solver logs, and external evidence bundle used for acceptance. [Legacy evidence index](docs/EVIDENCE_INDEX.md) · [R1 evidence ledger](docs/upgrade/stage4b5d_r1/END_TO_END_R1_PREMISE_LEDGER.json)

## Verification scope and limitations

- The arithmetic results cover unsigned, known-binary inputs at the supported widths. Four-state behavior has directed legacy simulation coverage and falls outside the formal arithmetic guarantees.
- End-to-end correctness applies to reset-initialized histories under the sampled model. The unbounded result comes from composed premises and induction. Bounded solver runs cover only their configured traces.
- Reset may flush a request before its response is available or transferred. A downstream consumer can hold `resp_ready` low indefinitely, so the theorem guarantees a correct stable available response under stall, with transfer conditional on readiness. Between-edge reset was checked in digital simulation. Physical asynchronous timing and metastability are outside that evidence. [R1 scope](docs/upgrade/stage4b5d_r1/END_TO_END_R1_RESIDUAL_OBLIGATIONS.md)
- Mutation results measure sensitivity to selected injected faults. The advanced class-based constrained-random and native-covergroup suite has no confirmed run on a suitable simulator. [Advanced suite status](docs/ADVANCED_SUITE.md)
- Yosys structural checks passed for both parameterized RTL blocks at the supported widths. The available evidence covers elaboration and generic synthesis checks, with physical implementation, timing closure, area, power, and silicon validation outside its scope. [Structural acceptance](docs/upgrade/stage3b/STAGE3B_SYNTHESIS_ACCEPTANCE.md)

## Technical skills and tools

SystemVerilog RTL and expression sizing, unsigned computer arithmetic, finite-state control, ready/valid interfaces, Python reference modeling and scoreboards, Icarus Verilog simulation, Yosys SAT equivalence, SymbiYosys and Z3 model checking, compositional proof, and mutation testing with counterexample replay.
