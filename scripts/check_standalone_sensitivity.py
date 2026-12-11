#!/usr/bin/env python3
"""Targeted sensitivity check for the standalone alu_parametric Yosys SAT miter (F040).

Injects single-line semantic faults into temporary copies of rtl/alu_parametric.sv
(covering all 8 opcodes) and verifies that formal/alu_parametric_miter_independent.sv
with formal/alu_parametric_reference.sv finds a genuine SAT counterexample matching
the Python reference oracle. Leaves zero persistent artifacts on disk.
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from verification.sequential_model import execute  # noqa: E402

MUTANTS = [
    (
        "add_carry_truncation", 0,
        "result = a_extended + b_extended;",
        "result = {{(WIDTH){1'b0}}, (a + b)};",
    ),
    (
        "sub_underflow_truncation", 1,
        "result = {{(WIDTH){1'b0}}, a} - {{(WIDTH){1'b0}}, b};",
        "result = {{(WIDTH){1'b0}}, (a - b)};",
    ),
    (
        "mul_upper_truncation", 2,
        "result = a * b;",
        "result = {{(WIDTH){1'b0}}, (a * b)};",
    ),
    (
        "div_zero_corrupt", 3,
        "if (b == '0)\n                    result = '0;",
        "if (b == '0)\n                    result = '1;",
    ),
    (
        "div_swap_quot_rem", 3,
        "result[WIDTH-1:0] = a / b;\n                    result[FULL_WIDTH-1:WIDTH] = a % b;",
        "result[WIDTH-1:0] = a % b;\n                    result[FULL_WIDTH-1:WIDTH] = a / b;",
    ),
    (
        "and_wrong_or", 4,
        "result = {{(WIDTH){1'b0}}, (a & b)};",
        "result = {{(WIDTH){1'b0}}, (a | b)};",
    ),
    (
        "or_wrong_and", 5,
        "result = {{(WIDTH){1'b0}}, (a | b)};",
        "result = {{(WIDTH){1'b0}}, (a & b)};",
    ),
    (
        "xor_wrong_or", 6,
        "result = {{(WIDTH){1'b0}}, (a ^ b)};",
        "result = {{(WIDTH){1'b0}}, (a | b)};",
    ),
    (
        "shl_result_truncation", 7,
        "result = a_extended << (shift_amount % WIDTH);",
        "result = {{(WIDTH){1'b0}}, (a << (shift_amount % WIDTH))};",
    ),
]


def find_yosys(explicit: str | None) -> str:
    if explicit:
        return explicit
    for candidate in (
        shutil.which("yosys"),
        shutil.which("yowasp-yosys"),
        str(Path.home() / "Library/Python/3.10/bin/yowasp-yosys"),
        str(Path.home() / "Documents/RTL-Verification-Toolchain/bin/yosys"),
    ):
        if candidate and Path(candidate).is_file():
            return candidate
    raise SystemExit("ERROR: yosys / yowasp-yosys executable not found.")


def parse_sat_signal(log: str, signal: str) -> int:
    pattern = re.compile(rf"^\s*\\{re.escape(signal)}\s+\S+\s+\S+\s+([01]+)\s*$", re.M)
    match = pattern.search(log)
    if not match:
        raise ValueError(f"Could not parse SAT signal \\{signal} from Yosys output")
    return int(match.group(1), 2)


def run_case(yosys_bin: str, width: int, name: str, opcode: int, mutant_text: str, timeout: int):
    is_yowasp = "yowasp" in Path(yosys_bin).name.lower() or "yowasp" in str(Path(yosys_bin).resolve()).lower()
    with tempfile.TemporaryDirectory(prefix="alu_sens_") as tmp:
        tmp_dir = Path(tmp)
        mutant_file = tmp_dir / "alu_parametric.sv"
        mutant_file.write_text(mutant_text)

        env = os.environ.copy()
        if is_yowasp:
            env["YOWASP_MOUNT"] = f"/work={ROOT}:/scratch={tmp_dir}"
            dut_arg = "/scratch/alu_parametric.sv"
            ref_arg = "/work/formal/alu_parametric_reference.sv"
            miter_arg = "/work/formal/alu_parametric_miter_independent.sv"
        else:
            dut_arg = str(mutant_file)
            ref_arg = str(ROOT / "formal/alu_parametric_reference.sv")
            miter_arg = str(ROOT / "formal/alu_parametric_miter_independent.sv")

        script = "; ".join([
            f"read_verilog -sv {dut_arg} {ref_arg} {miter_arg}",
            f"chparam -set WIDTH {width} -set OPCODE 3'd{opcode} alu_parametric_miter_independent",
            "hierarchy -top alu_parametric_miter_independent",
            "prep -top alu_parametric_miter_independent -flatten",
            "techmap",
            "opt",
            "check",
            f"sat -falsify -prove mismatch 0 -timeout {timeout} -show a -show b -show dut_result -show ref_result -show mismatch",
        ])

        t0 = time.monotonic()
        proc = subprocess.run(
            [yosys_bin, "-Q", "-T", "-p", script],
            cwd=ROOT, env=env, text=True,
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            timeout=timeout + 30,
        )
        elapsed = round(time.monotonic() - t0, 2)
        if proc.returncode != 0 or "SAT proof finished - model found: FAIL!" not in proc.stdout:
            raise AssertionError(
                f"W{width} {name}: expected SAT counterexample (rc={proc.returncode}):\n{proc.stdout[-1200:]}"
            )

        a = parse_sat_signal(proc.stdout, "a")
        b = parse_sat_signal(proc.stdout, "b")
        dut_res = parse_sat_signal(proc.stdout, "dut_result")
        ref_res = parse_sat_signal(proc.stdout, "ref_result")
        mismatch = parse_sat_signal(proc.stdout, "mismatch")
        py_gold = execute(a, b, opcode, width)

        if mismatch != 1 or ref_res != py_gold or dut_res == ref_res:
            raise AssertionError(
                f"W{width} {name}: counterexample validation failed "
                f"a={a:#x} b={b:#x} dut={dut_res:#x} ref={ref_res:#x} py={py_gold:#x} mm={mismatch}"
            )
        return {
            "width": width, "mutant": name, "opcode": opcode,
            "a": a, "b": b, "dut": dut_res, "ref": ref_res, "seconds": elapsed,
        }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--yosys", default=None)
    parser.add_argument("--widths", default="8,16,32")
    parser.add_argument("--timeout", type=int, default=60)
    args = parser.parse_args()

    yosys_bin = find_yosys(args.yosys)
    widths = [int(x) for x in args.widths.split(",")]
    base_src = (ROOT / "rtl/alu_parametric.sv").read_text()

    passed = 0
    total = len(widths) * len(MUTANTS)
    for w in widths:
        for name, opcode, old, new in MUTANTS:
            if base_src.count(old) != 1:
                raise RuntimeError(f"Non-unique anchor in rtl/alu_parametric.sv for {name}")
            mutant_text = base_src.replace(old, new, 1)
            res = run_case(yosys_bin, w, name, opcode, mutant_text, args.timeout)
            passed += 1
            print(
                f"DETECTED W{w:2d} op={opcode} {name:26s} "
                f"a={res['a']:#x} b={res['b']:#x} dut={res['dut']:#x} ref={res['ref']:#x} ({res['seconds']}s)",
                flush=True,
            )

    print(f"STANDALONE_SENSITIVITY_PASS {passed}/{total}")


if __name__ == "__main__":
    main()
