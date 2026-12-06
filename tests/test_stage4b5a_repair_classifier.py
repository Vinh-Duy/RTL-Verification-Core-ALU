import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "formal/stage4b5a_repair"))
from proof_classifier import classify, ledger_status

BASE = {
    "solver": "z3", "query_executed": True, "rtl_correspondence": True,
    "witness": "raw-solver-output.txt", "tool_result": "unsat",
    "negative_control_result": "COUNTEREXAMPLE",
}

def test_valid_proof():
    assert classify(BASE) == "PROVEN"

def test_hardcoded_success_rejected():
    r = dict(BASE); r["query_executed"] = False
    assert classify(r) == "BLOCKED"

def test_self_comparison_rejected():
    r = dict(BASE); r["formula"] = "div_next == div_next"
    assert classify(r) == "WITHDRAWN"

def test_missing_rtl_correspondence_rejected():
    r = dict(BASE); r["rtl_correspondence"] = False
    assert classify(r) == "BLOCKED"

def test_tool_error_rejected():
    r = dict(BASE); r["tool_result"] = "error"
    assert classify(r) == "BLOCKED"

def test_missing_negative_control_rejected():
    r = dict(BASE); del r["negative_control_result"]
    assert classify(r) == "BLOCKED"

def test_stale_or_missing_witness_rejected():
    r = dict(BASE); r["witness"] = None
    assert classify(r) == "BLOCKED"

def test_sat_counterexample_is_counterexample():
    r = dict(BASE); r["tool_result"] = "sat"
    assert classify(r) == "COUNTEREXAMPLE"

def test_f010_fabricated_solver_rejected():
    r = dict(BASE); r["solver"] = "fabricated"; r["witness"] = "nonexistent"
    assert classify(r) == "BLOCKED"

def test_f011_unsat_with_negative_control_stays_proven():
    r = dict(BASE); r["negative_control"] = True
    r["negative_control_result"] = "COUNTEREXAMPLE"
    assert classify(r) == "PROVEN"

def test_f012_empty_ledger_is_not_ready():
    assert ledger_status([])["ready"] is False

if __name__ == "__main__":
    for name, value in sorted(globals().items(), key=lambda item: item[0]):
        if name.startswith("test_") and callable(value):
            value()
            print("PASS", name)
