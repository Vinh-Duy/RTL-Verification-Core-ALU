#!/usr/bin/env python3
import argparse
import pathlib
import sys

def main():
    p=argparse.ArgumentParser(description='Stage 4A counterexample artifact validator')
    p.add_argument('--trace-vcd',required=True)
    p.add_argument('--trace-tb',required=True)
    p.add_argument('--dut',required=True)
    p.add_argument('--output',required=True)
    a=p.parse_args()
    missing=[x for x in (a.trace_vcd,a.trace_tb,a.dut) if not pathlib.Path(x).exists()]
    if missing:
        print('MISSING_ARTIFACT '+','.join(missing),file=sys.stderr)
        return 2
    text=pathlib.Path(a.trace_tb).read_text(errors='replace')
    if not text.strip():
        print('EMPTY_TRACE_TESTBENCH',file=sys.stderr)
        return 2
    out=pathlib.Path(a.output)
    out.parent.mkdir(parents=True,exist_ok=True)
    out.write_text('Replay utility found nonempty VCD and Verilog trace artifacts.\nSimulation replay status: NOT_EXECUTED\n')
    return 0

if __name__=='__main__':
    sys.exit(main())
