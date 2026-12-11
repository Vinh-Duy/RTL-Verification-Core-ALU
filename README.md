# Parameterized ALU & Verified Execution-Unit Architecture Study

**RTL-Verification-Core-ALU** is a SystemVerilog RTL design, formal verification, and microarchitectural trade-off study covering **8-, 16-, and 32-bit** unsigned arithmetic (`WIDTH = 8, 16, 32`) with full **`2*WIDTH`-bit** outputs across **eight operations** (`ADD`, `SUB`, `MUL`, `DIV`, `AND`, `OR`, `XOR`, `SHL`).

The repository compares three parameterized architectures implementing identical external unsigned arithmetic semantics—plus a preserved, exhaustively simulated 8-bit legacy ALU baseline ([`rtl/alu_8bit.sv`](rtl/alu_8bit.sv)):

1. **Combinational ALU** ([`rtl/alu_parametric.sv`](rtl/alu_parametric.sv)) — single-cycle combinational 8-operation datapath.
2. **Verified Sequential Execution Unit** ([`rtl/execution_unit.sv`](rtl/execution_unit.sv)) — single-outstanding ready/valid FSM with a registered single-cycle multiplier and a `W`-cycle iterative restoring divider.
3. **Iterative-Multiplier Execution Unit** ([`rtl/execution_unit_iter_mul.sv`](rtl/execution_unit_iter_mul.sv)) — port-compatible architecture replacing the combinational multiplier with a `W`-cycle unsigned shift-and-add multiplier to eliminate quadratic hardware growth.

## Key Quantitative Results

- **Widths & operations:** Full `2W`-bit unsigned semantics across `WIDTH = 8, 16, 32` for all 8 operations (`ADD`, `SUB`, `MUL`, `DIV`, `AND`, `OR`, `XOR`, `SHL`).
- **Baseline formal arithmetic coverage:** **48/48** baseline arithmetic proof obligations established (24/24 standalone combinational ALU Yosys SAT proofs + 24/24 sequential operation premises, plus 3 separate divide-by-zero proofs and unbounded sampled-model protocol/ownership induction).
- **Iterative architecture formal verification:** **54/54** universal local formal properties machine-proven directly on unmodified elaborated [`rtl/execution_unit_iter_mul.sv`](rtl/execution_unit_iter_mul.sv) (`18/width` in Yosys SMT2 + Z3), composed with constructive mathematical induction for full-width product correctness.
- **Mutation qualification:** **27/27** standalone ALU miter sensitivity checks, **9/9** iterative-multiplier real RTL mutation checks, **21/21** baseline execution-unit arithmetic mutation witnesses (with witness-derived Icarus replays), **4/4** passive handshake-monitor negative controls, and **7/7** legacy 8-bit formal mutation detections.
- **Functional simulation & coverage:** **142/142** custom functional coverage bins and **524,288/524,288** exhaustive 8-bit legacy vectors, **600/600** sequential regression vectors, **426/426** baseline and **396/396** iterative-multiplier transactions under passive pin-level handshake monitoring, and **54/54** Python unit tests.
- **Generic synthesis trade-off at `WIDTH = 32` (`Yosys 0.71`, `synth -noabc`, `ltp -noff`):**
  - `alu_parametric`: **15,727** generic cells, **569** generic logic levels.
  - `execution_unit` (baseline): **8,668** generic cells (**-44.9%** vs. ALU), **200** flip-flops, **51** generic logic levels (**11.2×** shallower).
  - `execution_unit_iter_mul`: **2,643** generic cells (**-69.5%** vs. baseline; **-83.2%** vs. ALU), **265** flip-flops, **25** generic logic levels (**-51.0%** vs. baseline; **22.8×** shallower than ALU), trading hardware efficiency for **33-cycle** multiplication availability latency (`34`-cycle minimum initiation interval, **0.0294 tx/cycle** peak `MUL` throughput, **-94.1%** vs. baseline).

> Generic cell counts and topological logic depths (`ltp -noff`) are technology-independent structural metrics, **not** physical silicon area, power, propagation delay, or maximum clock frequency ($F_{\max}$).

## Hardware Architectures

| Architecture | Source | Widths | Output | Multiplier | Divider | Verification Summary |
| --- | --- | --- | --- | --- | --- | --- |
| Combinational ALU | [`rtl/alu_parametric.sv`](rtl/alu_parametric.sv) | `8, 16, 32` | `2W` | Combinational | Combinational | 24/24 SAT equivalence + 27/27 miter mutation checks |
| Sequential Execution Unit (baseline) | [`rtl/execution_unit.sv`](rtl/execution_unit.sv) | `8, 16, 32` | `2W` | Single-cycle combinational (registered) | Iterative restoring (`W` cycles) | 24/24 operation premises + sampled protocol induction + 21/21 arithmetic mutants + 426-tx scoreboard |
| Iterative-Multiplier Execution Unit | [`rtl/execution_unit_iter_mul.sv`](rtl/execution_unit_iter_mul.sv) | `8, 16, 32` | `2W` | Iterative shift-and-add (`W` cycles) | Iterative restoring (`W` cycles) | 54/54 universal SMT2 local proofs + constructive induction + 9/9 RTL mutant kills + 396-tx scoreboard |
| Legacy 8-bit Baseline ALU | [`rtl/alu_8bit.sv`](rtl/alu_8bit.sv) | `8` | `16` | Combinational | Combinational (quotient-only) | 524,288/524,288 exhaustive sim + 142/142 coverage + SAT proof + 7/7 formal mutants |

```mermaid
flowchart LR
    Req["Request Inputs<br/>req_a, req_b, req_opcode, req_valid"]
    ReqReady["req_ready"]
    Ctrl["Control FSM<br/>IDLE, MULTIPLY*, DIVIDE, RESPONSE"]
    OpReg["Captured Operand<br/>(divisor / multiplicand*)"]
    Fast["Fast Combinational Ops<br/>ADD, SUB, AND, OR, XOR, SHL"]
    Mul["Unsigned Multiplier (2W)<br/>(single-cycle or W-cycle shift-add*)"]
    Div["Restoring Divider<br/>dividend, remainder, quotient, counter"]
    Zero["Divide-by-Zero ('0)"]
    Result["resp_result Register"]
    Resp["Response Outputs<br/>resp_valid, resp_result"]
    Ready["resp_ready"]

    Req --> Ctrl
    Ctrl -->|"High in IDLE"| ReqReady
    Ctrl -->|"Accept handshake"| OpReg
    Req --> Fast
    Req --> Mul
    Req -->|"Init dividend (nonzero DIV)"| Div
    OpReg --> Mul
    OpReg --> Div
    Ctrl -->|"W iterations"| Mul
    Ctrl -->|"W iterations"| Div
    Ctrl -->|"DIV with req_b == 0"| Zero
    Fast -->|"Register on accept"| Result
    Mul -->|"Register on accept or final iter*"| Result
    Div -->|"Register on final iteration"| Result
    Zero --> Result
    Result --> Resp
    Ctrl -->|"Valid in RESPONSE & rst_n"| Resp
    Ready --> Ctrl
```

*\*`MULTIPLY` state and `W`-cycle shift-and-add path apply to `execution_unit_iter_mul`; baseline `execution_unit` registers `req_a * req_b` in one cycle on acceptance.*

Design specifications: [Microarchitecture](docs/upgrade/MICROARCHITECTURE.md) · [Execution-Unit Specification](docs/upgrade/EXECUTION_UNIT_SPEC.md) · [Legacy 8-bit Specification](docs/ALU_SPECIFICATION.md)

### Supported Operations & Transaction Contract

For unsigned `W`-bit inputs `a` and `b` (`WIDTH = 8, 16, 32`):

| Opcode | Operation | Full `2W`-bit Unsigned Result | Baseline Availability | Iterative-MUL Availability |
| --- | --- | --- | --- | --- |
| `3'd0` | `ADD` | `zero_extend(a) + zero_extend(b)` (preserves carry out of bit `W-1`) | 1 cycle | 1 cycle |
| `3'd1` | `SUB` | `(zero_extend(a) - zero_extend(b)) mod 2^(2W)` (preserves full underflow) | 1 cycle | 1 cycle |
| `3'd2` | `MUL` | Full `2W`-bit unsigned product `a * b` | **1 cycle** | **`W + 1` cycles** (`9 / 17 / 33`) |
| `3'd3` | `DIV` | Nonzero `b`: `{a % b, a / b}` (`rem` in `[2W-1:W]`, `quot` in `[W-1:0]`); zero `b`: `'0` | `W + 1` cycles (1c if `b = 0`) | `W + 1` cycles (1c if `b = 0`) |
| `3'd4` | `AND` | Bitwise `a & b`, zero-extended to `2W` bits | 1 cycle | 1 cycle |
| `3'd5` | `OR` | Bitwise `a | b`, zero-extended to `2W` bits | 1 cycle | 1 cycle |
| `3'd6` | `XOR` | Bitwise `a ^ b`, zero-extended to `2W` bits | 1 cycle | 1 cycle |
| `3'd7` | `SHL` | `zero_extend(a) << (b mod W)` (retains all `2W` shifted bits) | 1 cycle | 1 cycle |

Both sequential units enforce single-outstanding ready/valid ownership (`accepted = transferred + flushed + outstanding`), strict handshake separation (`req_ready` high only in `IDLE`, `resp_valid` high only in `RESPONSE` while `rst_n` is asserted), bitwise-stable response retention under arbitrarily long `resp_ready = 0` backpressure, isolation from live request-input changes while busy/stalled, and active-low asynchronous reset flushing without stale responses.

## Verification & Mutation Testing

Evidence is separated explicitly into **machine-proven formal properties**, **constructive mathematical deductions**, **bounded checks**, and **simulation**.

### Formal & Functional Summary

| Target | Widths | Evidence Class | Result |
| --- | --- | --- | --- |
| Standalone `alu_parametric` (8 opcodes) | `8, 16, 32` | **Machine-proven universal SAT** ([independent miter](formal/alu_parametric_miter_independent.sv)) | **24/24 PROVEN** over all `2^W × 2^W` binary inputs |
| Baseline `execution_unit` fast ops (`ADD`, `SUB`, `AND`, `OR`, `XOR`, `SHL`) | `8, 16, 32` | **Machine-proven universal SMT2** (1-step local transitions) | **18/18 PROVEN** (SAT preconditions, UNSAT negated postconditions) |
| Baseline `execution_unit` `MUL` & `DIV (b = 0)` | `8, 16, 32` | **Machine-proven local transitions** + **Bounded BMC** (depth 4; 20/20/36) | **6/6 PROVEN** (local) & **6/6 BOUNDED PASS** |
| Baseline `execution_unit` nonzero `DIV` & protocol | `8, 16, 32` | **Machine-proven recurrence/BMC/k-induction** + **Constructive induction** | **3/3** divider & unbounded sampled-model protocol **ESTABLISHED** |
| Iterative `execution_unit_iter_mul` ([`prove_iter_mul.py`](formal/prove_iter_mul.py)) | `8, 16, 32` | **Machine-proven universal SMT2** (18/width) + **Constructive induction** | **54/54 PROVEN** (all antecedents SAT, negated postconditions UNSAT) |
| Mixed-opcode passive handshake scoreboards ([`run_scoreboard.py`](scripts/run_scoreboard.py), [`eval_iter_mul.py`](scripts/eval_iter_mul.py)) | `8, 16, 32` | **Simulation** (Icarus + passive external-pin monitor + Python oracle) | **PASS** — 426/426 baseline tx & 396/396 iter-mul tx (backpressure, live input noise, early/mid/final-iter/stalled between-edge async resets) |
| Sequential regression & legacy suite ([`run_sequential.py`](scripts/run_sequential.py), [`verification/run.py`](verification/run.py), `tests/`) | `8, 16, 32` | **Simulation** + **Unit tests** + **Legacy SAT proof** | **600/600** sequential, **524,288/524,288** exhaustive 8-bit, **142/142** coverage bins, **54/54** unit tests |

### Iterative Multiplier Correctness Argument (`rtl/execution_unit_iter_mul.sv`)

Directly on the unmodified elaborated RTL (`Yosys write_smt2 -wires` + `Z3`), [`formal/prove_iter_mul.py`](formal/prove_iter_mul.py) machine-proves **54/54** universal local properties (`18/width`) covering `MULTIPLY` initialization (`P1`), non-final shift-and-add recurrence with `(W+2)`-bit zero-overflow check and external-input isolation (`P2`), final-iteration forwarding (`P3`), backpressure hold (`P4`), transfer return to `IDLE` (`P5`), 3-frame sampled reset interruption/recovery from active `MULTIPLY` and held `RESPONSE` (`P6`–`P7`), idle stability (`P8`), and unchanged non-`MUL` operation paths (`P9`–`P13`: all 6 fast ops, divide-by-zero, and restoring-divider init/step/final recurrence).

From machine-proven `P1`–`P3`, constructive mathematical induction over $k \in \{0,\dots,W\}$ with $B_{\text{low}}(k) = B \bmod 2^k$ and $B_{\text{high}}(k) = \lfloor B / 2^k \rfloor$ establishes the loop invariant:

$$\text{mul\_acc}_k = \big(A \cdot B_{\text{low}}(k)\big) \cdot 2^{W-k} + B_{\text{high}}(k), \qquad \text{op\_b}_k = A, \qquad \text{iter\_count}_k = k$$

- **Base case ($k=0$):** `P1` initializes $\text{mul\_acc}_0 = B = 0 \cdot 2^W + B_{\text{high}}(0)$, $\text{op\_b}_0 = A$, $\text{iter\_count}_0 = 0$.
- **Inductive step ($k \to k+1$):** For $0 \le k < W$, $\text{mul\_acc}_k[0] = B_{\text{high}}(k) \bmod 2 = b_k$. Since $U_k + b_k A \le 2^{W+1}-2 < 2^{W+1}$, the `(W+1)`-bit sum in `P2`/`P3` is exact without truncation. Writing $\text{mul\_acc}_k = U_k 2^W + L_k$ gives $U_k 2^{W-1} + \lfloor L_k/2 \rfloor = A B_{\text{low}}(k) 2^{W-k-1} + B_{\text{high}}(k+1)$, so $\text{mul\_next}_k = (U_k + b_k A) 2^{W-1} + \lfloor L_k/2 \rfloor = A B_{\text{low}}(k+1) 2^{W-(k+1)} + B_{\text{high}}(k+1) < 2^{2W}$.
- **Termination ($k=W$):** `P2` enforces exact $W$ iterations and `P3` forwards $\text{resp\_result} = \text{mul\_next}_{W-1} = A \cdot B$ across all $2^{2W}$ unsigned operand pairs.

### Mutation Testing Summary

- **Standalone `alu_parametric` ([`check_standalone_sensitivity.py`](scripts/check_standalone_sensitivity.py)):** **27/27** single-line RTL mutants across all 8 opcodes and `WIDTH = 8, 16, 32` killed by SAT counterexamples validated against Python.
- **Iterative `execution_unit_iter_mul` ([`prove_iter_mul.py`](formal/prove_iter_mul.py)):** **9/9** real RTL mutation checks killed across `WIDTH = 8, 16, 32` (`skip_accumulate` on `P2`/`P3`; `truncate_final_product` on `P3`).
- **Baseline `execution_unit`:** **21/21** arithmetic RTL mutants produced formal SMT payload-mismatch witnesses corroborated by witness-derived Icarus transaction replays; `MUL` truncation, visible protocol faults, and **4/4** passive handshake-monitor negative controls were detected semantically.
- **Legacy `alu_8bit` ([`docs/FORMAL_MUTATION_AUDIT.md`](docs/FORMAL_MUTATION_AUDIT.md)):** **7/7** semantic mutants detected via SAT counterexamples and Icarus replay.

## Generic Synthesis & Architectural Trade-Offs

All three parameterized architectures were synthesized with identical Yosys 0.71 passes (`chparam -set WIDTH W`, `hierarchy -check`, `synth -noabc`, `clean -purge`, `check -assert`, `stat`, `ltp -noff`). Every run passed with **0 errors**, **0 warnings**, **0 unintended latches**, and **0 combinational loops**. Both sequential units synthesize **0** combinational `$div`/`$mod` cells, `execution_unit` prunes its unused `fast_result`/`op_a`/`op_code` logic cleanly, and `execution_unit_iter_mul` synthesizes **0** combinational `$mul` cells.

### Generic Synthesis Comparison (`WIDTH = 8, 16, 32`)

| Architecture | `WIDTH` | Total Generic Cells | Comb. Cells | Flip-Flops | Logic Breakdown (`AND`/`OR`/`XOR`/`MUX`/`NOT`) | Comb. `$div`/`$mod` / `$mul` | Logic Depth (`ltp -noff`) | Δ vs. Baseline (`execution_unit`) |
| --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- |
| `alu_parametric` | `8` | 1,117 | 1,117 | 0 | 481 / 265 / 214 / 108 / 49 | 2 / 1 | 107 | +13.3% cells, 3.5× depth |
| `alu_parametric` | `16` | 4,104 | 4,104 | 0 | 1,836 / 884 / 896 / 355 / 133 | 2 / 1 | 247 | +49.3% cells, 6.0× depth |
| `alu_parametric` | `32` | **15,727** | 15,727 | 0 | 7,088 / 3,261 / 3,635 / 1,250 / 493 | 2 / 1 | **569** | +81.4% cells, 11.2× depth |
| `execution_unit` (baseline) | `8` | 986 | 930 | 56 | 377 / 227 / 161 / 119 / 46 | 0 / 1 | 31 | Baseline |
| `execution_unit` (baseline) | `16` | 2,749 | 2,645 | 104 | 1,172 / 557 / 599 / 254 / 63 | 0 / 1 | 41 | Baseline |
| `execution_unit` (baseline) | `32` | **8,668** | 8,468 | 200 | 3,952 / 1,605 / 2,274 / 541 / 96 | 0 / 1 | **51** | Baseline |
| `execution_unit_iter_mul` | `8` | 729 | 656 | 73 | 217 / 190 / 65 / 135 / 49 | 0 / 0 | 19 | **-26.1%** cells, **-38.7%** depth, +17 FFs |
| `execution_unit_iter_mul` | `16` | 1,358 | 1,221 | 137 | 418 / 322 / 129 / 286 / 66 | 0 / 0 | 21 | **-50.6%** cells, **-48.8%** depth, +33 FFs |
| `execution_unit_iter_mul` | `32` | **2,643** | 2,378 | 265 | 827 / 590 / 257 / 605 / 99 | 0 / 0 | **25** | **-69.5%** cells, **-51.0%** depth, +65 FFs |

### Latency & Throughput Comparison (Validated in Icarus Verilog)

With `S` cycles of downstream backpressure (`resp_valid && !resp_ready`):

| Operation Class | Availability Latency (`accept → resp_valid`) | Transfer Latency (`accept → xfer`) | Min Request-to-Request Interval (II) | Max Sustained Throughput (`S = 0`) | Throughput Under Stall `S` |
| --- | --- | --- | --- | --- | --- |
| Fast ops (`ADD`, `SUB`, `AND`, `OR`, `XOR`, `SHL`) & `DIV (b = 0)` | 1 cycle | `1 + S` cycles | `2 + S` cycles (min 2) | **0.5000** tx/cycle | `1 / (2 + S)` tx/cycle |
| `MUL` — baseline `execution_unit` | **1 cycle** | `1 + S` cycles | `2 + S` cycles (min 2) | **0.5000** tx/cycle | `1 / (2 + S)` tx/cycle |
| `MUL` — `execution_unit_iter_mul` | **`W + 1` cycles** (`9 / 17 / 33`) | `W + 1 + S` cycles | `W + 2 + S` cycles (`10 / 18 / 34`) | **`1 / (W + 2)`** (`0.1000 / 0.0556 / 0.0294`) | `1 / (W + 2 + S)` tx/cycle |
| Nonzero `DIV` (both sequential units) | **`W + 1` cycles** (`9 / 17 / 33`) | `W + 1 + S` cycles | `W + 2 + S` cycles (`10 / 18 / 34`) | **`1 / (W + 2)`** (`0.1000 / 0.0556 / 0.0294`) | `1 / (W + 2 + S)` tx/cycle |

### Resource vs. Performance Trade-Offs

1. **Combinational vs. iterative division:** Unrolled `$div`/`$mod` in `alu_parametric` produces quadratic cell growth (`15,727` cells at `W=32`) and severe logic depth (`569` levels). Moving division to a `W`-cycle restoring divider (`execution_unit`) cuts generic cells by **44.9%** (`8,668`) and logic depth by **91.0%** (`51` levels) at the cost of `6W + 8` flip-flops (`200` at `W=32`) and `W + 1` cycles of nonzero division latency.
2. **Combinational vs. iterative multiplication:** Once combinational division is removed, the single-cycle `W×W → 2W` combinational multiplier consumes ~74% of `execution_unit`'s combinational cells and 44 of 51 logic levels at `W=32`. Folding the `W`-row partial-product array in time into a reused `W+1`-bit shift-and-add adder (`execution_unit_iter_mul`) transforms scaling from quadratic (`3.15×` from `W=16→32`) to nearly linear (`1.95×`, `2,643` cells, `25` logic levels at `W=32`)—reducing generic cells by **69.5%** and logic depth by **51.0%**. The performance cost is strictly on `MUL`: availability latency rises from **1 to `W + 1` cycles** (`9 / 17 / 33`), minimum II rises from **2 to `W + 2` cycles** (`10 / 18 / 34`), and peak `MUL` throughput drops from **0.5000 to `1 / (W + 2)` tx/cycle** (**-80.0% / -88.9% / -94.1%** at `W = 8 / 16 / 32`), alongside `2W + 1` additional flip-flops (`mul_acc` + `MULTIPLY` state). All non-`MUL` operations keep identical latency and throughput.
3. **Shift-sizing engineering case study:** An early version of `alu_parametric` shifted inside a concatenation (`{{WIDTH{1'b0}}, a << (b % WIDTH)}`), causing SystemVerilog self-determined `WIDTH`-bit truncation (49,216 mismatches in 8-bit exhaustive simulation). Widening `a` to `2*WIDTH` before shifting eliminated all mismatches across 524,288 inputs and passed universal SAT equivalence across `WIDTH = 8, 16, 32`.

## Repository Structure

```text
rtl/            SystemVerilog hardware implementations (alu_parametric, execution_unit, execution_unit_iter_mul, legacy alu_8bit)
tb/             SystemVerilog testbenches, including passive external-pin handshake-monitored scoreboard
formal/         Independent arithmetic specifications, SAT miters, iterative-multiplier Z3 prover, and formal harnesses
verification/   Python arbitrary-precision reference models, stimulus generators, coverage model, and runner
tests/          Python unit tests for reference models, simulation bridges, and verification classifiers
scripts/        Sequential regression, handshake scoreboard, standalone sensitivity, synthesis, and architecture evaluation scripts
docs/           Architecture specifications, coverage plans, and historical verification records
```

## Prerequisites & Reproduction

### Prerequisites

- **Simulation & unit tests:** Python 3.10+, GNU Make, and Icarus Verilog (`iverilog`, `vvp`).
  - macOS: `brew install icarus-verilog`
  - Ubuntu/Debian: `sudo apt-get install iverilog make python3`
- **Formal verification & generic synthesis:** Yosys (`yosys` or `yowasp-yosys`) and Z3 (`z3`).
  - Ubuntu/Debian: `sudo apt-get install yosys z3`
  - Portable Python alternative: `pip install yowasp-yosys z3-solver` *(on macOS, the runners in `formal/` and `scripts/` automatically configure `YOWASP_MOUNT` for YoWASP Yosys)*.

### Commands

Run from the repository root:

```sh
# 1. Python unit tests and legacy directed/example checks
make test

# 2. Legacy functional regression (directed, random, metamorphic, 142/142 coverage, 4-state)
make regression SEED=2026 COUNT=1000

# 3. Parameterized sequential regression across WIDTH=8, 16, 32
make sequential SEED=2026 COUNT=200

# 4. Baseline mixed-opcode scoreboard with passive external-pin handshake monitoring & async resets
make scoreboard SEED=2026

# 5. Iterative-multiplier simulation & side-by-side generic synthesis comparison (WIDTH=8, 16, 32)
make eval-iter-mul

# 6. Iterative-multiplier formal proof suite & real RTL mutation checks (WIDTH=8, 16, 32)
make formal-iter-mul

# 7. Baseline generic synthesis & latency/throughput evaluation (alu_parametric & execution_unit)
make synthesis-eval

# 8. Standalone alu_parametric SAT miter sensitivity across all 8 opcodes (WIDTH=8, 16, 32)
python3 scripts/check_standalone_sensitivity.py --widths 8,16,32
```

## Technical Limitations

- **Generic synthesis is not physical PPA:** No standard-cell Liberty (`.lib`) library or static timing analyzer (`OpenSTA`/`sta`) is included in the local workflow, and YoWASP Yosys runs `synth -noabc` in WASI without an external `abc` binary. Generic cell counts and `ltp -noff` logic depths are technology-independent structural proxies only; physical silicon area, power, propagation delay, and maximum clock frequency ($F_{\max}$) are not claimed.
- **Two-state formal domain & proof boundaries:** Formal proofs cover unsigned known-binary (`0`/`1`) inputs in the discrete sampled-reset model at `WIDTH = 8, 16, 32`. Four-state (`X`/`Z`) propagation is checked only in directed legacy simulation. Bounded model checking jobs cover only their configured step depths, and witness-derived transaction replays corroborate extracted witness operands in reset-initialized simulations rather than replaying cycle-by-cycle raw SMT traces.
- **No physical asynchronous timing or unconditional transfer claim:** Between-edge async reset tests are digital RTL simulations and do not establish physical recovery/removal timing or metastability behavior. Under indefinite downstream backpressure (`resp_ready = 0`), transfer does not occur; the protocol guarantees stable payload retention until readiness is asserted.
- **Scope separation across architectures:** Baseline `execution_unit.sv`'s 21-mutant arithmetic campaign and protocol mutation matrix apply strictly to `rtl/execution_unit.sv`. `rtl/execution_unit_iter_mul.sv` is verified independently by its 54/54 universal SMT2 local proofs, constructive induction, 9/9 real RTL multiplier mutant checks, and 396-transaction scoreboard simulation.
- **Optional OOP suite:** The class-based SystemVerilog constrained-random/covergroup suite ([`docs/ADVANCED_SUITE.md`](docs/ADVANCED_SUITE.md)) has no confirmed run on a commercial SystemVerilog simulator.
