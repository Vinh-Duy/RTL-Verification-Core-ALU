#!/usr/bin/env python3
from pathlib import Path
import tempfile, subprocess, sys

validator=Path(__file__).with_name('validate_elaboration.py')
def run(text,w):
    p=Path('/tmp/r4_elaboration_test.smt2'); p.write_text(text)
    return subprocess.run([sys.executable,str(validator),'--smt2',str(p),'--width',str(w)],capture_output=True,text=True).returncode

case1='''(declare-fun req_a () (_ BitVec 8))\n(declare-fun \\resp_result () (_ BitVec 16))\n; yosys-smt2-witness {"path": ["\\req_a"], "width": 8}\n'''
case2='''(declare-fun req_a () (_ BitVec 8))\n(declare-fun \\resp_result () (_ BitVec 16))\n; yosys-smt2-witness {"path": ["\\req_a"], "width": 8}\n'''
case3='''(declare-fun req_a () (_ BitVec 32))\n(declare-fun \\resp_result () (_ BitVec 32))\n; yosys-smt2-witness {"path": ["\\req_a"], "width": 32}\n'''
assert run(case1,32)==1
assert run(case2,16)==1
assert run(case3,32)==1
print('PASS F016 negative controls 1-3')
