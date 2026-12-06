#!/usr/bin/env python3
"""Check local divider arithmetic lemmas; this is not a complete RTL proof."""
from __future__ import annotations

import argparse
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path

from z3 import (
    BitVec, BitVecVal, Concat, Extract, If, Int, Solver, UGE, ZeroExt,
    get_version_string, ULT, unsat,
)

ROOT = Path(__file__).resolve().parents[1]
RTL = ROOT / "rtl" / "execution_unit.sv"
DEFAULT_OUTPUT = ROOT / "results" / "stage4b5a_lemmas.json"


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def check_trial_mapping(width: int) -> str:
    rem = BitVec(f"rem_map_{width}", width + 1)
    dividend = BitVec(f"dividend_map_{width}", width)
    shifted = rem << 1
    production_shape = Concat(Extract(width, 1, shifted), Extract(width - 1, width - 1, dividend))
    specification = Concat(Extract(width - 1, 0, rem), Extract(width - 1, width - 1, dividend))
    solver = Solver()
    solver.add(production_shape != specification)
    return "PASS" if solver.check() == unsat else "COUNTEREXAMPLE"


def check_remainder_range(width: int) -> str:
    rem = BitVec(f"rem_range_{width}", width + 1)
    divisor = BitVec(f"divisor_range_{width}", width)
    dividend = BitVec(f"dividend_range_{width}", width)
    divisor_ext = ZeroExt(1, divisor)
    trial = Concat(Extract(width - 1, 0, rem), Extract(width - 1, width - 1, dividend))
    take = UGE(trial, divisor_ext)
    rem_next = If(take, trial - divisor_ext, trial)

    solver = Solver()
    solver.add(divisor != BitVecVal(0, width))
    solver.add(ULT(rem, divisor_ext))  # Legal active-state precondition: rem < divisor.
    solver.add(UGE(trial, divisor_ext << 1) | UGE(rem_next, divisor_ext))
    return "PASS" if solver.check() == unsat else "COUNTEREXAMPLE"


def check_euclidean_step() -> str:
    p, q, rem, divisor, bit, qbit, p_next, q_next, rem_next = [
        Int(name) for name in ("p", "q", "rem", "divisor", "bit", "qbit", "p_next", "q_next", "rem_next")
    ]
    solver = Solver()
    solver.add(divisor > 0, rem >= 0, rem < divisor)
    solver.add(bit >= 0, bit <= 1, qbit >= 0, qbit <= 1)
    solver.add(p == q * divisor + rem)
    solver.add(p_next == 2 * p + bit)
    solver.add(q_next == 2 * q + qbit)
    solver.add(rem_next == 2 * rem + bit - qbit * divisor)
    solver.add(q_next * divisor + rem_next != p_next)
    return "PASS" if solver.check() == unsat else "COUNTEREXAMPLE"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    args = parser.parse_args()
    output = args.output if args.output.is_absolute() else ROOT / args.output
    output.parent.mkdir(parents=True, exist_ok=True)

    widths = []
    for width in (8, 16, 32):
        widths.append({
            "width": width,
            "trial_expression_equivalence": check_trial_mapping(width),
            "remainder_range_under_legal_state": check_remainder_range(width),
            "control_and_counter_progression": "NOT_CHECKED",
        })
    recurrence = check_euclidean_step()
    checks_passed = all(
        row["trial_expression_equivalence"] == "PASS"
        and row["remainder_range_under_legal_state"] == "PASS"
        for row in widths
    ) and recurrence == "PASS"

    report = {
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "tool": {"name": "Z3", "version": get_version_string()},
        "source_fingerprint_informational": sha256(RTL),
        "scope": "Local arithmetic lemmas only; no complete transaction, control, reset, or RTL protocol proof.",
        "width_results": widths,
        "euclidean_recurrence_identity": recurrence,
        "overall": "LEMMA_CHECKS_PASS" if checks_passed else "LEMMA_CHECKS_FAILED",
    }
    output.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))
    return 0 if checks_passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
