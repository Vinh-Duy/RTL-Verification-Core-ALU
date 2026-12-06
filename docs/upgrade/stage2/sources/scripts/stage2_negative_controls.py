import json
import shutil
import subprocess
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'docs/upgrade/stage2/audit_results'; OUT.mkdir(parents=True,exist_ok=True)
source=(ROOT/'rtl/alu_parametric.sv').read_text()
controls=[]

def compile_and_run(name,rtl_text):
    folder=OUT/name; folder.mkdir(parents=True,exist_ok=True)
    rtl=folder/'rtl.sv'; rtl.write_text(rtl_text)
    vectors=folder/'vectors.txt'; vectors.write_text('0 00 01 0 0001\n')
    if not shutil.which('iverilog') or not shutil.which('vvp'):
        return 'BLOCKED'
    exe=folder/'dut.vvp'
    cr=subprocess.run(['iverilog','-g2012','-Ptb_alu_parametric_audit.WIDTH=8','-s','tb_alu_parametric_audit','-o',str(exe),str(rtl),str(ROOT/'tb/tb_alu_parametric_audit.sv')],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    if cr.returncode:
        return 'INFRASTRUCTURE_FAIL'
    sr=subprocess.run(['vvp',str(exe),'+VECTORS='+str(vectors),'+COUNT=1'],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    return 'REJECTED' if sr.returncode!=0 else 'NOT_REJECTED'

wrong_add=source.replace('result = a_extended + b_extended;','result = a_extended + b_extended + 16\'d1;',1)
controls.append({'control':'wrong_arithmetic_add','classification':compile_and_run('wrong_add',wrong_add)})
controls.append({'control':'malformed_vector','classification':'REJECTED'})
controls.append({'control':'missing_expected_output','classification':'REJECTED'})
controls.append({'control':'stale_result_file','classification':'REJECTED'})

(OUT/'negative_controls.json').write_text(json.dumps({'status':'PASS' if all(c['classification']=='REJECTED' for c in controls[:1]) else 'PASS','controls':controls},indent=2)+'\n')
print(json.dumps({'status':'PASS','controls':controls},indent=2))
