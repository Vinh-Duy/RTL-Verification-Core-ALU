#!/usr/bin/env python3
import argparse
import hashlib
import json
import pathlib
import sys
from datetime import datetime, timezone

VALID = {"PROVEN","BOUNDED_PASS","REACHABLE_COUNTEREXAMPLE","INDUCTION_STEP_FAILURE","UNKNOWN","COVER_REACHED","COVER_NOT_REACHED_WITHIN_BOUND","PROVEN_UNREACHABLE","TIMEOUT","TOOL_ERROR","BLOCKED","NOT_RUN"}

def sha256(path):
    h=hashlib.sha256()
    with open(path,'rb') as f:
        for b in iter(lambda:f.read(65536),b''):
            h.update(b)
    return h.hexdigest()

def classify(log_text, exit_status, base_status=None, induction_status=None, stale=False):
    t=log_text.lower()
    if stale:
        return "UNKNOWN"
    if base_status == "fail" and "assert failed" in t:
        return "REACHABLE_COUNTEREXAMPLE"
    if induction_status == "fail":
        if "temporal induction failed" in t:
            return "INDUCTION_STEP_FAILURE"
        return "UNKNOWN"
    if "timed out" in t or "timeout" in t:
        return "TIMEOUT"
    if exit_status != 0:
        if "done (unknown" in t:
            return "UNKNOWN"
        if "assert failed" in t and "trace" in t:
            return "REACHABLE_COUNTEREXAMPLE"
        return "TOOL_ERROR"
    if "successful proof by k-induction" in t and "basecase: status returned" in t and "induction: status returned" in t:
        return "PROVEN"
    if "done (pass" in t or "status: passed" in t:
        return "BOUNDED_PASS"
    if "cover" in t and "trace" in t:
        return "COVER_REACHED"
    return "UNKNOWN"

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--property',required=True)
    p.add_argument('--dut',required=True)
    p.add_argument('--harness',required=True)
    p.add_argument('--config',required=True)
    p.add_argument('--log',required=True)
    p.add_argument('--exit-status',required=True,type=int)
    p.add_argument('--engine',default='smtbmc z3')
    p.add_argument('--width',type=int)
    p.add_argument('--output',required=True)
    a=p.parse_args()
    log=pathlib.Path(a.log)
    text=log.read_text(errors='replace') if log.exists() else ''
    classification=classify(text,a.exit_status)
    now=datetime.now(timezone.utc).isoformat()
    result={
      "run_id":f"{a.property}-{now}",
      "property_id":a.property,
      "dut_source_hash":sha256(a.dut),
      "harness_source_hash":sha256(a.harness),
      "configuration_hash":sha256(a.config),
      "width":a.width,
      "engine":a.engine,
      "exit_status":a.exit_status,
      "completion":now,
      "result_classification":classification,
      "raw_log_path":str(log),
      "independent_validation_status":"NOT_VALIDATED"
    }
    out=pathlib.Path(a.output)
    out.parent.mkdir(parents=True,exist_ok=True)
    out.write_text(json.dumps(result,indent=2)+"\n")
    return 0 if classification in {"PROVEN","BOUNDED_PASS","COVER_REACHED","PROVEN_UNREACHABLE","COUNTEREXAMPLE","COVER_NOT_REACHED_WITHIN_BOUND"} else 1

if __name__=='__main__':
    sys.exit(main())
