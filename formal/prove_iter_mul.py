#!/usr/bin/env python3
"""Production-connected formal verification of rtl/execution_unit_iter_mul.sv.

Elaborates the unmodified RTL directly with Yosys (write_smt2 -wires) at
WIDTH=8, 16, 32, checks elaborated parameter/wire widths, and proves universal
local transition properties in Z3 covering:
  - Iterative shift-and-add multiplier initialization, non-final recurrence,
    multiplier bit consumption, no (W+1)-bit overflow, counter progression,
    exact W iterations, and final full-width product forwarding.
  - Modified MULTIPLY-state transaction protocol (no double acceptance, no
    premature resp_valid, operand retention under live external input noise,
    backpressure payload hold, transfer return to IDLE, reset flush/recovery).
  - Unchanged non-MUL operation compatibility (ADD, SUB, AND, OR, XOR, SHL,
    divide-by-zero, and restoring-divider init/step/final premises).
  - Real RTL mutation controls (skip-accumulate and final-product truncation)
    confirming property sensitivity with SAT counterexamples.

Every proof checks both antecedent reachability (SAT) and universal
postcondition validity (UNSAT when negated). All temporary files are created
inside auto-cleaned OS temporary directories; no waveforms are generated.
"""

import argparse
import math
import os
import re
import shutil
import subprocess
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RTL_PATH = ROOT / "rtl/execution_unit_iter_mul.sv"
MODULE = "execution_unit_iter_mul"

STATE_IDLE = 0
STATE_MULTIPLY = 1
STATE_DIVIDE = 2
STATE_RESPONSE = 3

MUTANTS = [
    (
        "skip_accumulate",
        "(mul_acc[0] ? {1'b0, op_b} : {(WIDTH+1){1'b0}});",
        "{(WIDTH+1){1'b0}};",
        ("P2_MUL_STEP_NONFINAL", "P3_MUL_FINAL"),
    ),
    (
        "truncate_final_product",
        "resp_result <= mul_next;",
        "resp_result <= {{(WIDTH){1'b0}}, mul_next[WIDTH-1:0]};",
        ("P3_MUL_FINAL",),
    ),
]


def find_tool(explicit: str | None, names: tuple[str, ...], extra_paths: tuple[Path, ...]) -> str:
    if explicit:
        return explicit
    for name in names:
        hit = shutil.which(name)
        if hit:
            return hit
    for p in extra_paths:
        if p.is_file():
            return str(p)
    raise SystemExit(f"ERROR: required tool not found ({', '.join(names)})")


def elaborate_smt2(yosys_bin: str, rtl_file: Path, width: int) -> str:
    is_yowasp = "yowasp" in Path(yosys_bin).name.lower() or "yowasp" in str(Path(yosys_bin).resolve()).lower()
    with tempfile.TemporaryDirectory(prefix=f"formal_itermul_w{width}_") as tmp:
        tdir = Path(tmp)
        local_rtl = tdir / "dut.sv"
        local_rtl.write_text(rtl_file.read_text())
        smt_path = tdir / "dut.smt2"
        env = os.environ.copy()
        if is_yowasp:
            env["YOWASP_MOUNT"] = f"/scratch={tdir}"
            rtl_arg, smt_arg = "/scratch/dut.sv", "/scratch/dut.smt2"
        else:
            rtl_arg, smt_arg = str(local_rtl), str(smt_path)

        script = "; ".join([
            f"read_verilog -formal -sv {rtl_arg}",
            f"chparam -set WIDTH {width} {MODULE}",
            f"prep -top {MODULE}",
            "async2sync",
            "dffunmap",
            f"write_smt2 -wires {smt_arg}",
        ])
        proc = subprocess.run(
            [yosys_bin, "-Q", "-T", "-p", script],
            cwd=ROOT, env=env, text=True,
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=120,
        )
        if proc.returncode != 0 or not smt_path.exists():
            raise RuntimeError(f"Yosys elaboration failed W{width}:\n{proc.stdout[-1500:]}")
        if f"Parameter \\WIDTH = {width}" not in proc.stdout:
            raise AssertionError(f"Missing Parameter \\WIDTH = {width} in Yosys log")
        smt_text = smt_path.read_text()

    expected_wires = {
        "req_a": width, "req_b": width, "req_opcode": 3,
        "op_b": width, "iter_count": 6, "state": 2,
        "mul_acc": 2 * width, "mul_sum": width + 1, "mul_next": 2 * width,
        "remainder": width + 1, "dividend": width, "quotient": width,
        "trial": width + 1, "resp_result": 2 * width,
        "req_valid": 1, "req_ready": 1, "resp_valid": 1, "resp_ready": 1, "rst_n": 1,
    }
    for wire, bits in expected_wires.items():
        if not re.search(rf"^; yosys-smt2-wire {re.escape(wire)} {bits}$", smt_text, re.M):
            raise AssertionError(f"Elaborated SMT2 wire mismatch: expected {wire} width {bits}")
    return smt_text.split(f"; end of module {MODULE}")[0]


def run_z3(z3_bin: str, smt_query: str, timeout_s: int = 30) -> list[str]:
    proc = subprocess.run(
        [z3_bin, "-smt2", "-in", f"-T:{timeout_s}"],
        input=smt_query, text=True,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        timeout=timeout_s + 15,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"Z3 exited {proc.returncode}:\n{proc.stdout[-1200:]}")
    return re.findall(r"^(sat|unsat|unknown)$", proc.stdout, re.M)


def n(sig: str, frame: str) -> str:
    return f"(|{MODULE}_n {sig}| {frame})"


def bv(val: int, bits: int) -> str:
    return f"(_ bv{val} {bits})"


def eq(a: str, b: str) -> str:
    return f"(= {a} {b})"


def land(*xs: str) -> str:
    return "(and " + " ".join(xs) + ")"


def mul_step_spec(width: int, frame: str) -> tuple[str, str]:
    """Return (no_overflow_pred, mul_next_2w_expr) for active MULTIPLY in `frame`."""
    acc = n("mul_acc", frame)
    mcand = n("op_b", frame)
    upper = f"((_ extract {2 * width - 1} {width}) {acc})"
    bit0 = f"((_ extract 0 0) {acc})"
    low_shift = f"((_ extract {width - 1} 1) {acc})"
    addend_w1 = f"(ite (= {bit0} #b1) ((_ zero_extend 1) {mcand}) {bv(0, width + 1)})"
    sum_w1 = f"(bvadd ((_ zero_extend 1) {upper}) {addend_w1})"
    # Independent (W+2)-bit sum confirms zero carry-out/truncation out of bit W
    addend_w2 = f"(ite (= {bit0} #b1) ((_ zero_extend 2) {mcand}) {bv(0, width + 2)})"
    sum_w2 = f"(bvadd ((_ zero_extend 2) {upper}) {addend_w2})"
    no_ovf = eq(f"((_ extract {width + 1} {width + 1}) {sum_w2})", "#b0")
    next_2w = f"(concat {sum_w1} {low_shift})"
    return no_ovf, next_2w


def div_step_spec(width: int, frame: str) -> tuple[str, str, str]:
    """Return (rem_next_w1, quot_next_w, div_next_w) for active DIVIDE in `frame`."""
    rem = n("remainder", frame)
    divd = n("dividend", frame)
    quot = n("quotient", frame)
    divisor = n("op_b", frame)
    trial = f"(concat ((_ extract {width - 1} 0) {rem}) ((_ extract {width - 1} {width - 1}) {divd}))"
    div_ext = f"((_ zero_extend 1) {divisor})"
    ge = f"(bvuge {trial} {div_ext})"
    rem_next = f"(ite {ge} (bvsub {trial} {div_ext}) {trial})"
    q_low = f"((_ extract {width - 2} 0) {quot})"
    quot_next = f"(ite {ge} (concat {q_low} #b1) (concat {q_low} #b0))"
    div_next = f"(bvshl {divd} {bv(1, width)})"
    return rem_next, quot_next, div_next


def fast_op_spec(width: int, opcode: int, a: str, b: str) -> str:
    a_ext = f"((_ zero_extend {width}) {a})"
    b_ext = f"((_ zero_extend {width}) {b})"
    if opcode == 0:
        return f"(bvadd {a_ext} {b_ext})"
    if opcode == 1:
        return f"(bvsub {a_ext} {b_ext})"
    if opcode == 4:
        return f"((_ zero_extend {width}) (bvand {a} {b}))"
    if opcode == 5:
        return f"((_ zero_extend {width}) (bvor {a} {b}))"
    if opcode == 6:
        return f"((_ zero_extend {width}) (bvxor {a} {b}))"
    if opcode == 7:
        sh_bits = int(math.log2(width))
        cnt = f"((_ zero_extend {2 * width - sh_bits}) ((_ extract {sh_bits - 1} 0) {b}))"
        return f"(bvshl {a_ext} {cnt})"
    raise ValueError(opcode)


def build_obligations(width: int) -> list[tuple[str, int, str, str]]:
    """Return list of (name, frames_count, pre_expr, post_expr)."""
    fw = 2 * width
    no_ovf_s, mul_next_s = mul_step_spec(width, "s")
    rem_next_s, quot_next_s, div_next_s = div_step_spec(width, "s")

    obligations = [
        # 1. Accepted MUL initialization
        (
            "P1_MUL_INIT", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_IDLE, 2)),
                 n("req_valid", "s"), n("req_ready", "s"),
                 eq(n("req_opcode", "s"), bv(2, 3))),
            land(eq(n("state", "t"), bv(STATE_MULTIPLY, 2)),
                 eq(n("op_b", "t"), n("req_a", "s")),
                 eq(n("mul_acc", "t"), f"((_ zero_extend {width}) {n('req_b', 's')})"),
                 eq(n("iter_count", "t"), bv(0, 6)),
                 eq(n("req_ready", "t"), "false"),
                 eq(n("resp_valid", "t"), "false")),
        ),
        # 2. Non-final MULTIPLY iteration recurrence & isolation from external inputs
        (
            "P2_MUL_STEP_NONFINAL", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_MULTIPLY, 2)),
                 f"(bvult {n('iter_count', 's')} {bv(width - 1, 6)})"),
            land(eq(n("req_ready", "s"), "false"),
                 eq(n("resp_valid", "s"), "false"),
                 eq(n("state", "t"), bv(STATE_MULTIPLY, 2)),
                 eq(n("req_ready", "t"), "false"),
                 eq(n("resp_valid", "t"), "false"),
                 eq(n("op_b", "t"), n("op_b", "s")),
                 eq(n("iter_count", "t"), f"(bvadd {n('iter_count', 's')} {bv(1, 6)})"),
                 no_ovf_s,
                 eq(n("mul_acc", "t"), mul_next_s)),
        ),
        # 3. Final MULTIPLY iteration termination & full-width product forwarding
        (
            "P3_MUL_FINAL", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_MULTIPLY, 2)),
                 eq(n("iter_count", "s"), bv(width - 1, 6))),
            land(eq(n("req_ready", "s"), "false"),
                 eq(n("resp_valid", "s"), "false"),
                 eq(n("state", "t"), bv(STATE_RESPONSE, 2)),
                 eq(n("resp_valid", "t"), "true"),
                 eq(n("req_ready", "t"), "false"),
                 eq(n("op_b", "t"), n("op_b", "s")),
                 eq(n("iter_count", "t"), bv(width, 6)),
                 no_ovf_s,
                 eq(n("mul_acc", "t"), mul_next_s),
                 eq(n("resp_result", "t"), mul_next_s)),
        ),
        # 4. Response stability under backpressure
        (
            "P4_RESP_BACKPRESSURE", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_RESPONSE, 2)),
                 f"(not {n('resp_ready', 's')})"),
            land(eq(n("resp_valid", "s"), "true"),
                 eq(n("req_ready", "s"), "false"),
                 eq(n("state", "t"), bv(STATE_RESPONSE, 2)),
                 eq(n("resp_valid", "t"), "true"),
                 eq(n("req_ready", "t"), "false"),
                 eq(n("resp_result", "t"), n("resp_result", "s"))),
        ),
        # 5. Response transfer and return to IDLE
        (
            "P5_RESP_TRANSFER_RETURN", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_RESPONSE, 2)),
                 n("resp_ready", "s")),
            land(eq(n("resp_valid", "s"), "true"),
                 eq(n("req_ready", "s"), "false"),
                 eq(n("state", "t"), bv(STATE_IDLE, 2)),
                 eq(n("req_ready", "t"), "true"),
                 eq(n("resp_valid", "t"), "false")),
        ),
        # 6. Reset interruption from active MULTIPLY and recovery to clean IDLE (3-frame)
        (
            "P6_RESET_MULTIPLY_RECOVERY", 3,
            land(n("rst_n", "s"),
                 eq(n("state", "s"), bv(STATE_MULTIPLY, 2)),
                 f"(not {n('rst_n', 't')})",
                 n("rst_n", "u")),
            land(eq(n("state", "t"), bv(STATE_IDLE, 2)),
                 eq(n("resp_valid", "t"), "false"),
                 eq(n("mul_acc", "t"), bv(0, fw)),
                 eq(n("iter_count", "t"), bv(0, 6)),
                 eq(n("op_b", "t"), bv(0, width)),
                 eq(n("resp_result", "t"), bv(0, fw)),
                 eq(n("state", "u"), bv(STATE_IDLE, 2)),
                 eq(n("req_ready", "u"), "true"),
                 eq(n("resp_valid", "u"), "false"),
                 eq(n("mul_acc", "u"), bv(0, fw)),
                 eq(n("iter_count", "u"), bv(0, 6)),
                 eq(n("resp_result", "u"), bv(0, fw))),
        ),
        # 7. Reset interruption from held RESPONSE and recovery without stale payload (3-frame)
        (
            "P7_RESET_RESPONSE_FLUSH", 3,
            land(n("rst_n", "s"),
                 eq(n("state", "s"), bv(STATE_RESPONSE, 2)),
                 f"(not {n('rst_n', 't')})",
                 n("rst_n", "u")),
            land(eq(n("state", "t"), bv(STATE_IDLE, 2)),
                 eq(n("resp_valid", "t"), "false"),
                 eq(n("resp_result", "t"), bv(0, fw)),
                 eq(n("state", "u"), bv(STATE_IDLE, 2)),
                 eq(n("req_ready", "u"), "true"),
                 eq(n("resp_valid", "u"), "false"),
                 eq(n("resp_result", "u"), bv(0, fw))),
        ),
        # 8. IDLE stability (no spurious response when no request arrives)
        (
            "P8_IDLE_STABLE", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_IDLE, 2)),
                 f"(not {n('req_valid', 's')})"),
            land(eq(n("req_ready", "s"), "true"),
                 eq(n("resp_valid", "s"), "false"),
                 eq(n("state", "t"), bv(STATE_IDLE, 2)),
                 eq(n("req_ready", "t"), "true"),
                 eq(n("resp_valid", "t"), "false")),
        ),
    ]

    # 9-14. Unchanged fast operations compatibility (ADD, SUB, AND, OR, XOR, SHL)
    for op_name, opcode in (("ADD", 0), ("SUB", 1), ("AND", 4), ("OR", 5), ("XOR", 6), ("SHL", 7)):
        exp = fast_op_spec(width, opcode, n("req_a", "s"), n("req_b", "s"))
        obligations.append((
            f"P9_FAST_{op_name}", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_IDLE, 2)),
                 n("req_valid", "s"), n("req_ready", "s"),
                 eq(n("req_opcode", "s"), bv(opcode, 3))),
            land(eq(n("state", "t"), bv(STATE_RESPONSE, 2)),
                 eq(n("resp_valid", "t"), "true"),
                 eq(n("req_ready", "t"), "false"),
                 eq(n("resp_result", "t"), exp)),
        ))

    # 15-18. Unchanged DIV paths (zero divisor, nonzero init, nonfinal step, final forwarding)
    obligations.extend([
        (
            "P10_DIV_ZERO", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_IDLE, 2)),
                 n("req_valid", "s"), n("req_ready", "s"),
                 eq(n("req_opcode", "s"), bv(3, 3)),
                 eq(n("req_b", "s"), bv(0, width))),
            land(eq(n("state", "t"), bv(STATE_RESPONSE, 2)),
                 eq(n("resp_valid", "t"), "true"),
                 eq(n("req_ready", "t"), "false"),
                 eq(n("resp_result", "t"), bv(0, fw))),
        ),
        (
            "P11_DIV_INIT", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_IDLE, 2)),
                 n("req_valid", "s"), n("req_ready", "s"),
                 eq(n("req_opcode", "s"), bv(3, 3)),
                 f"(not {eq(n('req_b', 's'), bv(0, width))})"),
            land(eq(n("state", "t"), bv(STATE_DIVIDE, 2)),
                 eq(n("op_b", "t"), n("req_b", "s")),
                 eq(n("dividend", "t"), n("req_a", "s")),
                 eq(n("remainder", "t"), bv(0, width + 1)),
                 eq(n("quotient", "t"), bv(0, width)),
                 eq(n("iter_count", "t"), bv(0, 6)),
                 eq(n("req_ready", "t"), "false"),
                 eq(n("resp_valid", "t"), "false")),
        ),
        (
            "P12_DIV_STEP_NONFINAL", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_DIVIDE, 2)),
                 f"(bvult {n('iter_count', 's')} {bv(width - 1, 6)})"),
            land(eq(n("req_ready", "s"), "false"),
                 eq(n("resp_valid", "s"), "false"),
                 eq(n("state", "t"), bv(STATE_DIVIDE, 2)),
                 eq(n("req_ready", "t"), "false"),
                 eq(n("resp_valid", "t"), "false"),
                 eq(n("op_b", "t"), n("op_b", "s")),
                 eq(n("remainder", "t"), rem_next_s),
                 eq(n("quotient", "t"), quot_next_s),
                 eq(n("dividend", "t"), div_next_s),
                 eq(n("iter_count", "t"), f"(bvadd {n('iter_count', 's')} {bv(1, 6)})")),
        ),
        (
            "P13_DIV_FINAL", 2,
            land(n("rst_n", "s"), n("rst_n", "t"),
                 eq(n("state", "s"), bv(STATE_DIVIDE, 2)),
                 eq(n("iter_count", "s"), bv(width - 1, 6))),
            land(eq(n("req_ready", "s"), "false"),
                 eq(n("resp_valid", "s"), "false"),
                 eq(n("state", "t"), bv(STATE_RESPONSE, 2)),
                 eq(n("resp_valid", "t"), "true"),
                 eq(n("req_ready", "t"), "false"),
                 eq(n("resp_result", "t"),
                    f"(concat ((_ extract {width - 1} 0) {rem_next_s}) {quot_next_s})")),
        ),
    ])
    return obligations


def check_all_obligations(z3_bin: str, model_smt: str, obligations, selected=None) -> dict[str, tuple[str, str]]:
    """Run all obligations in a single Z3 process with push/pop; return {name: (pre_stat, neg_post_stat)}."""
    lines = [
        model_smt,
        f"(declare-const s |{MODULE}_s|)",
        f"(declare-const t |{MODULE}_s|)",
        f"(declare-const u |{MODULE}_s|)",
        f"(assert (|{MODULE}_h| s)) (assert (|{MODULE}_u| s))",
        f"(assert (|{MODULE}_h| t)) (assert (|{MODULE}_u| t))",
        f"(assert (|{MODULE}_h| u)) (assert (|{MODULE}_u| u))",
        f"(assert (|{MODULE}_t| s t))",
        f"(assert (|{MODULE}_t| t u))",
    ]
    chosen = [ob for ob in obligations if selected is None or ob[0] in selected]
    for name, _frames, pre, post in chosen:
        lines.extend([
            f"(push)",
            f"(assert {pre})",
            "(check-sat)",
            "(push)",
            f"(assert (not {post}))",
            "(check-sat)",
            "(pop)",
            "(pop)",
        ])
    statuses = run_z3(z3_bin, "\n".join(lines) + "\n")
    if len(statuses) != 2 * len(chosen):
        raise RuntimeError(f"Expected {2 * len(chosen)} Z3 statuses, got {len(statuses)}")
    return {
        ob[0]: (statuses[2 * i], statuses[2 * i + 1])
        for i, ob in enumerate(chosen)
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--yosys", default=None)
    parser.add_argument("--z3", default=None)
    parser.add_argument("--widths", default="8,16,32")
    args = parser.parse_args()

    yosys_bin = find_tool(
        args.yosys, ("yosys", "yowasp-yosys"),
        (Path.home() / "Library/Python/3.10/bin/yowasp-yosys",
         Path.home() / "Documents/RTL-Verification-Toolchain/bin/yosys"),
    )
    z3_bin = find_tool(
        args.z3, ("z3",),
        (Path.home() / "Library/Python/3.10/bin/z3",
         Path.home() / "Documents/RTL-Verification-Toolchain/bin/z3"),
    )
    widths = [int(x) for x in args.widths.split(",")]
    base_rtl = RTL_PATH.read_text()

    total_proven = 0
    total_props = 0
    print("=== 1. Production RTL Universal Local Proofs (rtl/execution_unit_iter_mul.sv) ===", flush=True)
    for w in widths:
        t0 = time.monotonic()
        model = elaborate_smt2(yosys_bin, RTL_PATH, w)
        obligations = build_obligations(w)
        results = check_all_obligations(z3_bin, model, obligations)
        elapsed = round(time.monotonic() - t0, 2)
        failures = [
            f"{k}:{v}" for k, v in results.items() if v != ("sat", "unsat")
        ]
        if failures:
            raise AssertionError(f"W{w} proof failures: {failures}")
        total_proven += len(results)
        total_props += len(obligations)
        print(
            f"WIDTH={w:2d}: {len(results)}/{len(obligations)} PROVEN "
            f"(all antecedents SAT, all negated postconditions UNSAT) in {elapsed}s",
            flush=True,
        )

    print("\n=== 2. Real RTL Mutation Proof Qualification ===", flush=True)
    total_mut_kills = 0
    total_mut_checks = 0
    for mut_name, old, new, target_props in MUTANTS:
        if base_rtl.count(old) != 1:
            raise RuntimeError(f"Non-unique mutation anchor for {mut_name}")
        mut_src = base_rtl.replace(old, new, 1)
        for w in widths:
            t0 = time.monotonic()
            with tempfile.TemporaryDirectory(prefix=f"mut_{mut_name}_w{w}_") as tmp:
                mpath = Path(tmp) / "mutant.sv"
                mpath.write_text(mut_src)
                mut_model = elaborate_smt2(yosys_bin, mpath, w)
            obligations = build_obligations(w)
            res = check_all_obligations(z3_bin, mut_model, obligations, selected=set(target_props))
            elapsed = round(time.monotonic() - t0, 2)
            for p_name in target_props:
                pre_s, neg_post_s = res[p_name]
                total_mut_checks += 1
                if pre_s != "sat" or neg_post_s != "sat":
                    raise AssertionError(
                        f"Mutant {mut_name} W{w} {p_name} NOT killed: pre={pre_s} neg_post={neg_post_s}"
                    )
                total_mut_kills += 1
            print(
                f"KILLED W={w:2d} {mut_name:24s} on {', '.join(target_props)} "
                f"(pre=SAT, counterexample=SAT) in {elapsed}s",
                flush=True,
            )

    print(
        f"\nFORMAL_ITER_MUL_PASS: {total_proven}/{total_props} production properties PROVEN; "
        f"{total_mut_kills}/{total_mut_checks} real RTL mutant checks KILLED",
        flush=True,
    )


if __name__ == "__main__":
    main()
