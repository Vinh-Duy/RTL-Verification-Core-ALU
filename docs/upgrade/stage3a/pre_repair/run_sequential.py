import sys
import argparse
import csv
import hashlib
import random
import shutil
import subprocess
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from verification.sequential_model import execute

ROOT = Path(__file__).resolve().parents[1]


def run(width, count, seed, timeout):
    if width not in (8, 16, 32):
        raise ValueError("supported widths: 8, 16, 32")
    if not shutil.which("iverilog") or not shutil.which("vvp"):
        return {"status": "BLOCKED", "reason": "Icarus Verilog is not available"}

    rng = random.Random(seed)
    output = ROOT / "results" / "sequential" / f"w{width}"
    output.mkdir(parents=True, exist_ok=True)
    vectors = output / "vectors.txt"
    rows = []
    for i in range(count):
        if i < 32:
            a = (0, 1, (1 << width) - 1, (1 << (width - 1)), i)[i % 5]
            b = (0, 1, (1 << width) - 1, (1 << (width - 1)), i)[(i + 3) % 5]
            opcode = i % 8
        else:
            a = rng.randrange(1 << width)
            b = rng.randrange(1 << width)
            opcode = rng.randrange(8)
        rows.append((i, a, b, opcode))
    with vectors.open("w") as f:
        for row in rows:
            f.write(f"{row[0]} {row[1]:0{width//4}x} {row[2]:0{width//4}x} {row[3]}\n")

    executable = output / "execution_unit.vvp"
    compile_result = subprocess.run([
        "iverilog", "-g2012", "-Wall", "-Ptb_execution_unit.WIDTH=" + str(width),
        "-s", "tb_execution_unit", "-o", str(executable),
        str(ROOT / "rtl/execution_unit.sv"), str(ROOT / "tb/tb_execution_unit.sv")
    ], cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout)
    compile_log = output / "compile.log"
    compile_log.write_text(compile_result.stdout)
    if compile_result.returncode:
        return {"status": "FAIL", "stage": "compile", "exit_code": compile_result.returncode}

    actual_file = output / "responses.txt"
    sim_result = subprocess.run([
        "vvp", str(executable), f"+VECTORS={vectors}", f"+OUTPUT={actual_file}", f"+COUNT={count}"
    ], cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout)
    (output / "simulator.log").write_text(sim_result.stdout)

    failures = []
    actual_rows = {}
    if actual_file.exists():
        for line in actual_file.read_text().splitlines():
            fields = line.split()
            if len(fields) == 2:
                actual_rows[int(fields[0])] = int(fields[1], 16)
    for i, a, b, opcode in rows:
        expected = execute(a, b, opcode, width)
        actual = actual_rows.get(i)
        if actual != expected:
            failures.append({"id": i, "a": a, "b": b, "opcode": opcode,
                             "expected": expected, "actual": actual})

    report = {
        "status": "PASS" if sim_result.returncode == 0 and not failures and len(actual_rows) == count and "STATUS=PASS" in sim_result.stdout else "FAIL",
        "width": width,
        "count": count,
        "checked": len(actual_rows),
        "failed": len(failures),
        "seed": seed,
        "simulator_exit_code": sim_result.returncode,
        "first_failures": failures[:10],
        "stimulus_sha256": hashlib.sha256(vectors.read_bytes()).hexdigest(),
        "rtl_sha256": hashlib.sha256((ROOT / "rtl/execution_unit.sv").read_bytes()).hexdigest(),
        "recorded_at_utc": datetime.now(timezone.utc).isoformat(),
    }
    import json
    (output / "sequential_summary.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"sequential w{width}: {report['status']} checked={report['checked']} failed={report['failed']}")
    return report


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--width", type=int, choices=(8, 16, 32), default=8)
    parser.add_argument("--count", type=int, default=200)
    parser.add_argument("--seed", type=int, default=2026)
    parser.add_argument("--timeout", type=int, default=120)
    args = parser.parse_args()
    report = run(args.width, args.count, args.seed, args.timeout)
    raise SystemExit(0 if report["status"] == "PASS" else 1)


if __name__ == "__main__":
    main()
