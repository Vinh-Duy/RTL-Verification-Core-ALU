import hashlib
import json
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'docs/upgrade/stage2/audit_results'
OUT.mkdir(parents=True, exist_ok=True)

def make_vectors(width):
    maxv = (1 << width) - 1
    vectors = OUT / f'divider_w{width}_exhaustive.txt'
    rows=[]
    if width == 8:
        for a in range(256):
            for b in range(256):
                quotient = 0 if b == 0 else a // b
                remainder = 0 if b == 0 else a - quotient*b
                expected = (remainder << width) | quotient
                rows.append((len(rows),a,b,3,expected))
    else:
        boundary=[0,1,2,3,maxv, maxv-1,1<<(width-1),(1<<(width-1))-1,(1<<(width-1))+1]
        vals=set(boundary)
        for k in range(width):
            vals.update((1<<k,(1<<k)-1,(1<<k)+1))
        vals={v for v in vals if 0<=v<=maxv}
        for a in sorted(vals):
            for b in sorted(vals):
                q=0 if b==0 else a//b
                r=0 if b==0 else a-q*b
                rows.append((len(rows),a,b,3,(r<<width)|q))
    with vectors.open('w') as f:
        for i,a,b,op,expected in rows:
            f.write(f'{i} {a:0{width//4}x} {b:0{width//4}x} {op}\n')
    return vectors,rows

for width in (8,16,32):
    vectors,rows=make_vectors(width)
    report={'width':width,'count':len(rows),'vectors_sha256':hashlib.sha256(vectors.read_bytes()).hexdigest(),'status':'NOT RUN'}
    if shutil.which('iverilog') and shutil.which('vvp'):
        executable=OUT/f'divider_w{width}.vvp'
        compile_result=subprocess.run(['iverilog','-g2012','-Wall','-Ptb_execution_unit.WIDTH='+str(width),'-s','tb_execution_unit','-o',str(executable),str(ROOT/'rtl/execution_unit.sv'),str(ROOT/'tb/tb_execution_unit.sv')],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=120)
        compile_log=OUT/f'divider_w{width}_compile.log'; compile_log.write_text(compile_result.stdout)
        if compile_result.returncode:
            report['status']='FAIL';report['stage']='compile'
        else:
            actual=OUT/f'divider_w{width}_responses.txt'
            sim=subprocess.run(['vvp',str(executable),'+VECTORS='+str(vectors),'+OUTPUT='+str(actual),'+COUNT='+str(len(rows))],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=300)
            (OUT/f'divider_w{width}_sim.log').write_text(sim.stdout)
            actual_map={}
            if actual.exists():
                for line in actual.read_text().splitlines():
                    fields=line.split()
                    if len(fields)==2: actual_map[int(fields[0])]=int(fields[1],16)
            failures=[]
            for i,a,b,op,expected in rows:
                if actual_map.get(i)!=expected:
                    failures.append({'id':i,'a':a,'b':b,'expected':expected,'actual':actual_map.get(i)})
            report.update(status='PASS' if sim.returncode==0 and not failures and 'STATUS=PASS' in sim.stdout else 'FAIL',checked=len(actual_map),failed=len(failures),simulator_exit_code=sim.returncode,first_failures=failures[:20])
    else:
        report['status']='BLOCKED';report['reason']='Icarus unavailable'
    (OUT/f'divider_w{width}_report.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))
