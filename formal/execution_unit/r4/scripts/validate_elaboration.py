#!/usr/bin/env python3
import argparse, re, sys
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('--smt2', required=True)
parser.add_argument('--width', type=int, choices=(8,16,32), required=True)
parser.add_argument('--rtlil-json', default=None)
args = parser.parse_args()
smt = Path(args.smt2).read_text()
w = args.width
errors=[]

def witness_width(signal, expected):
    m=re.search(rf'witness .*?path.*\\\\{re.escape(signal)}.*?"width": (\d+)', smt)
    return int(m.group(1)) if m else None

req_a=witness_width('req_a',w)
req_b=witness_width('req_b',w)
if req_a != w: errors.append(f'req_a width {req_a}, expected {w}')
if req_b != w: errors.append(f'req_b width {req_b}, expected {w}')
if f'; \\resp_result' not in smt:
    pass
if not re.search(rf'\(_ BitVec {2*w}\)\) ; \\resp_result', smt):
    if not re.search(rf'\(_ BitVec {2*w}\).*\\resp_result', smt):
        errors.append(f'resp_result width mismatch, expected {2*w}')
if not re.search(rf'(_ BitVec {w})\) ; \\quotient_dbg', smt):
    if not re.search(rf'(_ BitVec {w})[^\n]*\\quotient_dbg', smt):
        errors.append(f'quotient_dbg width mismatch, expected {w}')
if not re.search(rf'(_ BitVec {w})\) ; \\dividend_dbg', smt):
    if not re.search(rf'(_ BitVec {w})[^\n]*\\dividend_dbg', smt):
        errors.append(f'dividend_dbg width mismatch, expected {w}')
if not re.search(rf'(_ BitVec {w+1})\) ; \\remainder_dbg', smt):
    if not re.search(rf'(_ BitVec {w+1})[^\n]*\\remainder_dbg', smt):
        errors.append(f'remainder_dbg width mismatch, expected {w+1}')

# Negative-control validators for callers supplying mismatched models.
if re.search(r"req_a.*_witness.*width: 8", smt) and w != 8:
    errors.append('CONFIGURATION_ERROR: WIDTH=8 artifact labelled higher width')

if errors:
    print('CONFIGURATION_ERROR')
    for e in errors: print(e)
    sys.exit(1)
print(f'ELABORATION_OK width={w} req_a={w} req_b={w} resp_result={2*w}')
