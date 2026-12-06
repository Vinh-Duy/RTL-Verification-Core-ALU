import argparse
import hashlib
import json
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'docs/upgrade/stage2/audit_results'
OUT.mkdir(parents=True, exist_ok=True)


def independent_reference(width, a, b, opcode):
    unsigned_mask = (1 << width) - 1
    response_mask = (1 << (2 * width)) - 1
    if opcode == 0:
        return (a + b) & response_mask
    if opcode == 1:
        return (a - b) & response_mask
    if opcode == 2:
        return (a * b) & response_mask
    if opcode == 3:
        if b == 0:
            return 0
        quotient = a // b
        remainder = a - quotient * b
        return ((remainder & unsigned_mask) << width) | (quotient & unsigned_mask)
    if opcode == 4:
        return (a & b) & response_mask
    if opcode == 5:
        return (a | b) & response_mask
    if opcode == 6:
        return (a ^ b) & response_mask
    if opcode == 7:
        amount = b % width
        return ((a << amount) & response_mask)
    raise ValueError('unsupported opcode')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--width', type=int, choices=(8, 16, 32), default=8)
    args = parser.parse_args()
    width = args.width
    rows = []
    if width == 8:
        pairs = ((a, b) for a in range(256) for b in range(256))
        for a, b in pairs:
            for opcode in range(8):
                rows.append((len(rows), a, b, opcode))
    else:
        maximum = (1 << width) - 1
        boundary = [0, 1, 2, 3, 7, 8, 15, 16, 31, 32, 127, 128,
                    (1 << (width - 1)) - 1, 1 << (width - 1),
                    (1 << (width - 1)) + 1, maximum - 1, maximum]
        extra = [(0, 0), (maximum, maximum), (1, maximum), (maximum, 1),
                 ((1 << (width - 2)), 3), (3, (1 << (width - 2))),
                 (maximum, 0), (0, maximum)]
        for a, b in extra:
            for opcode in range(8):
                rows.append((len(rows), a, b, opcode))
        for a in boundary:
            for b in boundary:
                if len(rows) > 50000:
                    break
                for opcode in range(8):
                    rows.append((len(rows), a, b, opcode))

    vectors = OUT / f'arithmetic_w{width}_independent.txt'
    failures = []
    with vectors.open('w') as f:
        for i, a, b, opcode in rows:
            expected = independent_reference(width, a, b, opcode)
            f.write(f'{i} {a:0{width//4}x} {b:0{width//4}x} {opcode} {expected:0{(2*width)//4}x}\n')

    report = {'width': width, 'vector_count': len(rows), 'vectors_sha256': hashlib.sha256(vectors.read_bytes()).hexdigest(),
              'toolchain': {}, 'status': 'NOT RUN'}

    if shutil.which('iverilog') and shutil.which('vvp'):
        executable = OUT / f'arithmetic_w{width}.vvp'
        compile_log = OUT / f'arithmetic_w{width}_compile.log'
        compile_result = subprocess.run(['iverilog', '-g2012', '-Wall', '-Ptb_alu_parametric_audit.WIDTH='+str(width),
                                         '-s', 'tb_alu_parametric_audit', '-o', str(executable),
                                         str(ROOT/'rtl/alu_parametric.sv'), str(ROOT/'tb/tb_alu_parametric_audit.sv')],
                                        cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=120)
        compile_log.write_text(compile_result.stdout)
        if compile_result.returncode:
            report['status'] = 'FAIL'
            report['stage'] = 'compile'
        else:
            sim_log = OUT / f'arithmetic_w{width}_sim.log'
            sim_result = subprocess.run(['vvp', str(executable), '+VECTORS='+str(vectors), '+COUNT='+str(len(rows))],
                                        cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=300)
            sim_log.write_text(sim_result.stdout)
            report['status'] = 'PASS' if sim_result.returncode == 0 and 'AUDIT failures=0 checked='+str(len(rows)) in sim_result.stdout else 'FAIL'
            report['simulator_exit_code'] = sim_result.returncode
    else:
        report['status'] = 'BLOCKED'
        report['reason'] = 'Icarus tools unavailable'

    import json
    (OUT / f'arithmetic_w{width}_report.json').write_text(json.dumps(report, indent=2)+'\n')
    print(json.dumps(report, indent=2))
    raise SystemExit(0 if report['status'] == 'PASS' else 1)

if __name__ == '__main__':
    main()
