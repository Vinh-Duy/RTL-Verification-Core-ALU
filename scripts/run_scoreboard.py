#!/usr/bin/env python3
"""Mixed-opcode scoreboard runner for rtl/execution_unit.sv across WIDTH=8,16,32.

Drives directed corner cases, backpressure stalls, live request-input noise,
between-edge asynchronous reset flushes (including final-iteration DIV boundary),
and seeded randomized mixed-opcode traffic. All transaction checks are derived
strictly from the testbench's independent external-pin handshake monitor events
and cross-checked against Python arbitrary-precision reference arithmetic.
"""

import argparse
import json
import random
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from verification.sequential_model import execute  # noqa: E402

OPS = {"ADD": 0, "SUB": 1, "MUL": 2, "DIV": 3, "AND": 4, "OR": 5, "XOR": 6, "SHL": 7}


def build_transactions(width: int, seed: int, random_count: int):
    """Return list of (a, b, op, stall_cycles, flush_mode, reset_after, label)."""
    m = (1 << width) - 1
    msb = 1 << (width - 1)
    tx = [
        # Addition carry and boundaries
        (m, 1, OPS["ADD"], 0, 0, 0, "add-carry-max-plus-1"),
        (m, m, OPS["ADD"], 3, 0, 0, "add-carry-max-plus-max"),
        (msb, msb, OPS["ADD"], 1, 0, 0, "add-carry-msb-plus-msb"),
        # Subtraction underflow and boundaries
        (0, 1, OPS["SUB"], 0, 0, 0, "sub-underflow-0-minus-1"),
        (0, m, OPS["SUB"], 5, 0, 0, "sub-underflow-0-minus-max"),
        (1, m, OPS["SUB"], 2, 0, 0, "sub-underflow-1-minus-max"),
        (m, m, OPS["SUB"], 0, 0, 0, "sub-equal"),
        # Multiplication upper bits and boundaries
        (m, m, OPS["MUL"], 16, 0, 0, "mul-max-x-max"),
        (msb, msb, OPS["MUL"], 4, 0, 0, "mul-msb-x-msb"),
        (m, 2, OPS["MUL"], 0, 0, 0, "mul-max-x-2"),
        (0, m, OPS["MUL"], 1, 0, 0, "mul-zero"),
        # Division quotient, remainder, zero divisor, and mixed MUL/DIV orderings
        (m, 0, OPS["DIV"], 3, 0, 0, "div-zero-max"),
        (0, 0, OPS["DIV"], 0, 0, 0, "div-zero-zero"),
        (13, 3, OPS["DIV"], 0, 0, 0, "div-13-by-3-zero-stall"),
        (m, 3, OPS["DIV"], 24, 0, 0, "div-max-by-3-long-stall"),
        (m, m, OPS["DIV"], 1, 0, 0, "div-max-by-max"),
        (1, m, OPS["DIV"], 2, 0, 0, "div-dividend-lt-divisor"),
        (m, 1, OPS["DIV"], 0, 0, 0, "div-by-one"),
        (msb, 3, OPS["DIV"], 6, 0, 0, "div-msb-by-3"),
        (m, 5, OPS["MUL"], 2, 0, 0, "mul-after-div"),
        (0xA5 & m, 0x3C & m, OPS["AND"], 0, 0, 0, "and-basic"),
        (0xA5 & m, 0x3C & m, OPS["OR"], 4, 0, 0, "or-basic"),
        (0xA5 & m, 0x3C & m, OPS["XOR"], 1, 0, 0, "xor-basic"),
    ]

    # Shift boundaries (b = 0, 1, W-1, W, W+1, 2W-1, MAX)
    for sh in sorted({0, 1, width - 1, width, width + 1, 2 * width - 1, m}):
        tx.append((m, sh & m, OPS["SHL"], 2, 0, 0, f"shl-max-by-{sh}"))
    tx.append((1, width - 1, OPS["SHL"], 0, 0, 0, "shl-1-by-w-minus-1"))
    tx.append((msb, width - 1, OPS["SHL"], 3, 0, 0, "shl-msb-by-w-minus-1"))

    # Async reset flush and recovery scenarios (between-edge pulses)
    tx.append((m, 3, OPS["DIV"], 0, 1, 1, "reset-flush-div-early"))
    tx.append((17, 5, OPS["ADD"], 1, 0, 0, "recover-after-early-div-reset"))
    tx.append((13, 3, OPS["DIV"], 0, 1, width // 2, "reset-flush-div-mid"))
    tx.append((m, 7, OPS["MUL"], 2, 0, 0, "recover-after-mid-div-reset"))
    tx.append((13, 3, OPS["DIV"], 0, 1, width - 1, "reset-flush-div-final-iter"))
    tx.append((13, 3, OPS["ADD"], 0, 0, 0, "recover-after-final-iter-reset"))
    tx.append((m, m, OPS["MUL"], 0, 2, 3, "reset-flush-stalled-response"))
    tx.append((0x55 & m, 0xAA & m, OPS["XOR"], 1, 0, 0, "recover-after-stalled-reset"))
    tx.append((m, 5, OPS["DIV"], 0, 3, 2, "reset-flush-repeated-pulse"))
    tx.append((9, 2, OPS["MUL"], 2, 0, 0, "recover-after-repeated-reset"))

    # Seeded randomized mixed-opcode traffic with varied stall lengths
    rng = random.Random(seed ^ (width * 0x9E3779B1))
    for n in range(random_count):
        op = n % 8 if n < 16 else rng.randrange(8)
        a = rng.getrandbits(width)
        b = rng.getrandbits(width)
        if op == OPS["DIV"] and n % 7 == 0:
            b = 0
        stall = rng.choice([0, 0, 1, 3, 8, 17, 31])
        tx.append((a, b, op, stall, 0, 0, f"random-{n:03d}"))

    return tx


def verify_monitor_stream(width: int, rows, stdout: str):
    """Independently check passive handshake monitor events against Python oracle."""
    accepts = {}
    avails = {}
    transfers = {}
    flushes = {}
    stalls = {}

    for line in stdout.splitlines():
        if not line.startswith("MON_"):
            continue
        parts = line.split(",")
        kind = parts[0]
        if kind == "MON_ACCEPT":
            tid = int(parts[1])
            if tid in accepts:
                raise AssertionError(f"W{width}: duplicate MON_ACCEPT id={tid}")
            accepts[tid] = (int(parts[2]), int(parts[3], 16), int(parts[4], 16), int(parts[5]))
        elif kind == "MON_AVAIL":
            tid = int(parts[1])
            if tid in avails:
                raise AssertionError(f"W{width}: duplicate MON_AVAIL id={tid}")
            avails[tid] = (int(parts[2]), int(parts[3], 16))
        elif kind == "MON_TRANSFER":
            tid = int(parts[1])
            if tid in transfers:
                raise AssertionError(f"W{width}: duplicate MON_TRANSFER id={tid}")
            transfers[tid] = (int(parts[2]), int(parts[3], 16))
        elif kind == "MON_FLUSH":
            tid = int(parts[1])
            if tid in flushes:
                raise AssertionError(f"W{width}: duplicate MON_FLUSH id={tid}")
            flushes[tid] = int(parts[2])
        elif kind == "MON_STALL":
            tid = int(parts[1])
            stalls.setdefault(tid, []).append((int(parts[2]), int(parts[3], 16)))

    expected_ids = set(range(len(rows)))
    if set(accepts) != expected_ids:
        raise AssertionError(f"W{width}: accepted IDs mismatch (got {len(accepts)}, expected {len(rows)})")

    expected_flushed = {i for i, r in enumerate(rows) if r[4] != 0}
    expected_normal = expected_ids - expected_flushed
    if set(flushes) != expected_flushed:
        raise AssertionError(f"W{width}: flushed IDs mismatch got={sorted(flushes)} expected={sorted(expected_flushed)}")
    if set(transfers) != expected_normal:
        raise AssertionError(f"W{width}: transferred IDs mismatch")
    if set(avails) != expected_normal | {i for i, r in enumerate(rows) if r[4] == 2}:
        raise AssertionError(f"W{width}: available IDs mismatch")

    op_counts = {op: 0 for op in range(8)}
    for i, (a, b, op, stall, flush_mode, reset_after, label) in enumerate(rows):
        acc_cycle, acc_a, acc_b, acc_op = accepts[i]
        if (acc_a, acc_b, acc_op) != (a, b, op):
            raise AssertionError(f"W{width} tx{i} ({label}): accepted tuple mismatch")
        op_counts[op] += 1

        if flush_mode in (1, 3):
            if i in avails or i in transfers:
                raise AssertionError(f"W{width} tx{i} ({label}): flushed DIV produced response")
            continue

        want = execute(a, b, op, width)
        avail_cycle, avail_data = avails[i]
        expected_latency = (width + 1) if (op == OPS["DIV"] and b != 0) else 1
        if avail_cycle - acc_cycle != expected_latency:
            raise AssertionError(
                f"W{width} tx{i} ({label}): latency {avail_cycle - acc_cycle}, expected {expected_latency}"
            )
        if avail_data != want:
            raise AssertionError(
                f"W{width} tx{i} ({label}): avail payload {avail_data:#x} != expected {want:#x}"
            )

        observed_stalls = stalls.get(i, [])
        for _, stall_data in observed_stalls:
            if stall_data != want:
                raise AssertionError(
                    f"W{width} tx{i} ({label}): stall payload {stall_data:#x} != expected {want:#x}"
                )

        if flush_mode == 2:
            if len(observed_stalls) != reset_after:
                raise AssertionError(
                    f"W{width} tx{i} ({label}): stalled-flush stalls {len(observed_stalls)} != {reset_after}"
                )
            continue

        if len(observed_stalls) != stall:
            raise AssertionError(f"W{width} tx{i} ({label}): stalls {len(observed_stalls)} != {stall}")

        xfer_cycle, xfer_data = transfers[i]
        if xfer_data != want:
            raise AssertionError(
                f"W{width} tx{i} ({label}): transfer payload {xfer_data:#x} != expected {want:#x}"
            )
        if xfer_cycle != avail_cycle + stall:
            raise AssertionError(
                f"W{width} tx{i} ({label}): transfer cycle {xfer_cycle} != {avail_cycle + stall}"
            )

    if len(accepts) != len(transfers) + len(flushes):
        raise AssertionError(f"W{width}: conservation failed")
    if f"SCOREBOARD_PASS WIDTH={width}" not in stdout:
        raise AssertionError(f"W{width}: missing SCOREBOARD_PASS marker")

    return {
        "width": width,
        "transactions": len(rows),
        "accepted": len(accepts),
        "available": len(avails),
        "transferred": len(transfers),
        "flushed": len(flushes),
        "stall_cycles": sum(len(v) for v in stalls.values()),
        "op_counts": op_counts,
        "verdict": "PASS",
    }


def run_width(width: int, rtl_path: Path, seed: int, random_count: int, work_dir: Path):
    rows = build_transactions(width, seed, random_count)
    wdir = work_dir / f"w{width}"
    wdir.mkdir(parents=True, exist_ok=True)
    stim = wdir / "stimulus.hex"
    stim.write_text(
        "".join(f"{a:x} {b:x} {op} {stall} {fmode} {rafter}\n"
                for a, b, op, stall, fmode, rafter, _ in rows)
    )
    vvp_img = wdir / "scoreboard.vvp"
    comp = subprocess.run(
        [
            "iverilog", "-g2012", "-s", "tb_execution_unit_scoreboard",
            f"-Ptb_execution_unit_scoreboard.WIDTH={width}",
            f"-Ptb_execution_unit_scoreboard.N_TX={len(rows)}",
            "-o", str(vvp_img),
            str(rtl_path),
            str(ROOT / "tb/tb_execution_unit_scoreboard.sv"),
        ],
        cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
    )
    if comp.returncode != 0:
        raise RuntimeError(f"W{width} compile failed:\n{comp.stdout}")

    sim = subprocess.run(
        ["vvp", str(vvp_img), f"+STIMULUS={stim}"],
        cwd=wdir, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
    )
    if sim.returncode != 0:
        raise RuntimeError(f"W{width} simulation failed (rc={sim.returncode}):\n{sim.stdout[-2000:]}")

    return verify_monitor_stream(width, rows, sim.stdout)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--widths", default="8,16,32")
    parser.add_argument("--seed", type=int, default=2026)
    parser.add_argument("--random-count", type=int, default=100)
    parser.add_argument("--rtl", type=Path, default=ROOT / "rtl/execution_unit.sv")
    parser.add_argument("--workdir", type=Path, default=None,
                        help="Optional directory for temporary build files (auto-cleaned if omitted)")
    args = parser.parse_args()

    widths = [int(x) for x in args.widths.split(",")]
    rtl_path = args.rtl if args.rtl.is_absolute() else (ROOT / args.rtl)

    def _execute(base_dir: Path):
        summaries = []
        for w in widths:
            summary = run_width(w, rtl_path, args.seed, args.random_count, base_dir)
            summaries.append(summary)
            print(json.dumps(summary))
        return summaries

    if args.workdir is not None:
        base_dir = args.workdir if args.workdir.is_absolute() else (ROOT / args.workdir)
        base_dir.mkdir(parents=True, exist_ok=True)
        _execute(base_dir)
    else:
        with tempfile.TemporaryDirectory(prefix="eu_scoreboard_") as tmp:
            _execute(Path(tmp))


if __name__ == "__main__":
    main()
