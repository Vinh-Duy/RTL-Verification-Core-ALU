#!/usr/bin/env python3
import argparse, hashlib, json, subprocess, time
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
DEFAULT_OUTPUT=ROOT/'results'/'stage4b2'
OP_NAMES=['ADD','SUB','MUL','DIV','AND','OR','XOR','SHL']

def sha(p):
 h=hashlib.sha256()
 with open(p,'rb') as f:
  for b in iter(lambda:f.read(65536),b''): h.update(b)
 return h.hexdigest()

def main():
 ap=argparse.ArgumentParser(); ap.add_argument('--yosys',default='yosys'); ap.add_argument('--timeout',type=int,default=300); ap.add_argument('--widths',default='8,16,32'); ap.add_argument('--ops',default='0,1,2,3,4,5,6,7'); ap.add_argument('--output',type=Path,default=DEFAULT_OUTPUT); args=ap.parse_args()
 output=args.output if args.output.is_absolute() else ROOT/args.output
 output.mkdir(parents=True,exist_ok=True)
 results=[]
 for w in [int(x) for x in args.widths.split(',')]:
  for op in [int(x) for x in args.ops.split(',')]:
   name=f'w{w}_{OP_NAMES[op]}'; d=output/name; d.mkdir(parents=True,exist_ok=True)
   script='; '.join([
    f'read_verilog -sv {ROOT}/rtl/alu_parametric.sv {ROOT}/formal/alu_parametric_reference.sv {ROOT}/formal/alu_parametric_miter_independent.sv',
    f'chparam -set WIDTH {w} -set OPCODE 3\'d{op} alu_parametric_miter_independent',
    'hierarchy -top alu_parametric_miter_independent',
    'prep -top alu_parametric_miter_independent -flatten','techmap','opt','check',
    f'sat -prove mismatch 0 -timeout {args.timeout} -show a -show b -show mismatch -dump_vcd {d}/counterexample.vcd'
   ])
   cmd=[args.yosys,'-Q','-T','-p',script]
   start=time.time()
   try:
    p=subprocess.run(cmd,cwd=ROOT,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=args.timeout+30)
    rc=p.returncode; log=p.stdout
   except subprocess.TimeoutExpired as e:
    rc=124; log=(e.stdout or '')+'\nTIMEOUT\n'
   runtime=time.time()-start
   logp=d/'run.log'; logp.write_text(log)
   if 'SAT proof finished - no model found: SUCCESS!' in log:
    status='PROVEN'
   elif 'model found: FAIL!' in log:
    status='REACHABLE_COUNTEREXAMPLE'
   elif rc==124:
    status='TIMEOUT'
   else:
    status='TOOL_ERROR'
   results.append({'property_id':f'A-{OP_NAMES[op]}','design':'alu_parametric','width':w,'opcode':op,'classification':status,'exit_status':rc,'runtime_seconds':round(runtime,3),'rtl_source_hash':sha(ROOT/'rtl/alu_parametric.sv'),'harness_hash':sha(ROOT/'formal/alu_parametric_miter_independent.sv'),'reference_hash':sha(ROOT/'formal/alu_parametric_reference.sv'),'raw_log':str(logp.relative_to(ROOT)) if logp.is_relative_to(ROOT) else str(logp),'witness':str(d/'counterexample.vcd') if (d/'counterexample.vcd').exists() else None})
   print(name,status,round(runtime,3))
 (output/'proof_results.json').write_text(json.dumps(results,indent=2)+'\n')
 return 0
if __name__=='__main__': raise SystemExit(main())
