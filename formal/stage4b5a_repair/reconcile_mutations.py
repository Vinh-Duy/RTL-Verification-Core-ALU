#!/usr/bin/env python3
"""Reconcile Stage 4B.3 setup-failure and observed assertion-failure campaigns."""
from pathlib import Path
import json, difflib, hashlib
import argparse

ROOT = Path(__file__).resolve().parents[2]


def campaign_status(base):
    rows=[]
    for status_file in sorted(base.glob("*/test/status")):
        name=status_file.parent.parent.name
        status=status_file.read_text().strip().replace("\n"," ")
        mutant=status_file.parent.parent/"mutant.sv"
        rows.append({
            "name":name,
            "status":status,
            "mutant_sha256": hashlib.sha256(mutant.read_bytes()).hexdigest() if mutant.exists() else None,
            "mutant_exists":mutant.exists(),
        })
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base", required=True, type=Path, help="Stage 4B.3 evidence directory")
    parser.add_argument("--output", type=Path, default=ROOT / "results/stage4b5a_repair/mutation_reconciliation.json")
    args = parser.parse_args()
    base = args.base.resolve()
    output = args.output if args.output.is_absolute() else ROOT / args.output
    output.parent.mkdir(parents=True, exist_ok=True)
    setup=campaign_status(base/"negative")
    observed=campaign_status(base/"negative_observed")
    report={"setup_failure_campaign":{"count":len(setup),"rows":setup},
            "observed_assertion_campaign":{"count":len(observed),"rows":observed},
            "source_evidence_directory": str(base)}
    output.write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps(report,indent=2))

if __name__=="__main__": main()
