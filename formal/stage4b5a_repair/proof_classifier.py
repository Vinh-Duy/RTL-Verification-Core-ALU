#!/usr/bin/env python3
"""Fail-closed proof-result classification for Stage 4B.5A repair."""
import json
from pathlib import Path
from typing import Iterable

VALID_STATUSES = {"PROVEN", "COUNTEREXAMPLE", "UNKNOWN", "NOT_RUN", "BLOCKED", "BOUNDED_PASS", "SETUP_ERROR", "STALE", "WITHDRAWN"}
VALID_SOLVERS = {"z3", "smtbmc", "yosys-smtbmc", "yices"}

TAUTOLOGY_MARKERS = ("== formula", "div_next == div_next", "q_take == q_take", "r_take == r_take", "q_drop == q_drop", "r_drop == r_drop")


def classify(record: dict) -> str:
    for key in ("solver", "query_executed", "rtl_correspondence", "witness", "tool_result"):
        if key not in record:
            return "BLOCKED"
    if record["query_executed"] is not True:
        return "BLOCKED"
    if record.get("stale") is True or record.get("contradictory_assumptions") is True:
        return "BLOCKED"
    if record["rtl_correspondence"] is not True:
        return "BLOCKED"
    if record["solver"] not in VALID_SOLVERS:
        return "BLOCKED"
    if not record.get("witness"):
        return "BLOCKED"
    witness = str(record["witness"])
    if witness in ("nonexistent", ""):
        return "BLOCKED"
    if record["tool_result"] not in ("unsat", "sat", "pass", "error"):
        return "BLOCKED"
    formula = str(record.get("formula", ""))
    if any(marker in formula for marker in TAUTOLOGY_MARKERS):
        return "WITHDRAWN"
    if record["tool_result"] == "error":
        return "BLOCKED"
    if record["tool_result"] == "sat":
        if record.get("negative_control") is True:
            return "COUNTEREXAMPLE"
        return "COUNTEREXAMPLE"
    if record["tool_result"] == "unsat":
        if record.get("negative_control_result") is None:
            # Negative controls are mandatory for newly claimed production lemmas.
            return "BLOCKED"
        if record.get("negative_control_result") != "COUNTEREXAMPLE":
            return "BLOCKED"
        return "PROVEN"
    if record["tool_result"] == "pass" and record.get("proposition_kind") == "bounded_simulation":
        return "BOUNDED_PASS"
    return "BLOCKED"


def ledger_status(records: Iterable[dict]) -> dict:
    classified = []
    for record in records:
        item = dict(record)
        item["corrected_status"] = classify(record)
        classified.append(item)
    return {"results": classified, "ready": bool(classified) and all(x["corrected_status"] in ("PROVEN", "BOUNDED_PASS") for x in classified)}


if __name__ == "__main__":
    import sys
    if len(sys.argv) != 2:
        raise SystemExit("usage: proof_classifier.py LEDGER_JSON")
    data = json.loads(Path(sys.argv[1]).read_text())
    records = data.get("results", [])
    print(json.dumps(ledger_status(records), indent=2))
