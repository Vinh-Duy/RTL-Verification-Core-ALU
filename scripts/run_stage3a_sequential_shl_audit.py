import argparse
import hashlib
import json
import shutil
import subprocess
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'docs/upgrade/stage3a/evidence/sequential_shl'


def independent_shl(width, a, b):
    amount = b % width
    return (a << amount) & ((1 << (2 * width)) - 1)


def run(width):
    if not shutil.which('iverilog') or not shutil.which('vvp'):
        return {'width': width, 'status': 'BLOCKED', 'reason': 'Icarus tools unavailable'}
    OUT.mkdir(parents=True, exist_ok=True)
    if width == 8:
        rows = [(i, a, b) for i, (a, b) in enumerate(( (a, b) for a in range(256) for b in range(256) ))]
    else:
        maximum = (1 << width) - 1
        operands = [0, 1, 2, 3, 7, 8, 15, 16, 31, 32,
                    (1 << (width - 2)), (1 << (width - 1)) - 1,
                    1 << (width - 1), (1 << (width - 1)) + 1,
                    maximum - 1, maximum]
        amounts = list(range(width))
        rows = []
        i = 0
        for a in operands:
            for amount in amounts:
                rows.append((i, a, amount)); i += 1
        for b in [width, width - 1, maximum, maximum - 1, 1 << (width - 1), (1 << (width - 1)) + 1]:
            for a in [0, 1, 2, 3, 1 << (width - 2), (1 << (width - 1)) - 1, 1 << (width - 1), maximum - 1, maximum]:
                rows.append((i, a, b)); i += 1

    vectors = OUT / f'w{width}_vectors.txt'
    with vectors.open('w') as f:
        for i, a, b in rows:
            f.write(f'{i} {a:0{width//4}x} {b:0{width//4}x} 7\n')

    executable = OUT / f'w{width}_execution_unit.vvp'
    compile_result = subprocess.run([
        'iverilog', '-g2012', '-Wall', '-Ptb_execution_unit.WIDTH=' + str(width),
        '-s', 'tb_execution_unit', '-o', str(executable),
        str(ROOT / 'rtl/execution_unit.sv'), str(ROOT / 'tb/tb_execution_unit.sv')
    ], cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=300)
    compile_log = OUT / f'w{width}_compile.log'; compile_log.write_text(compile_result.stdout)
    if compile_result.returncode:
        return {'width': width, 'status': 'FAIL', 'stage': 'compile'}

    responses = OUT / f'w{width}_responses.txt'
    sim_result = subprocess.run([
        'vvp', str(executable), f'+VECTORS={vectors}', f'+OUTPUT={responses}', f'+COUNT={len(rows)}'
    ], cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=600)
    sim_log = OUT / f'w{width}_sim.log'; sim_log.write_text(sim_result.stdout)

    actual = {}
    if responses.exists():
        for line in responses.read_text().splitlines():
            fields = line.split()
            if len(fields) == 2:
                actual[int(fields[0])] = int(fields[1], 16)

    failures = []
    for i, a, b in rows:
        expected = independent_shl(width, a, b)
        observed = actual.get(i)
        if observed != expected:
            failures.append({'id': i, 'a': a, 'b': b, 'expected': expected, 'actual': observed})
            if len(failures) >= 20:
                break

    report = {
        'width': width,
        'count': len(rows),
        'checked': len(actual),
        'failed': len(failures),
        'status': 'PASS' if sim_result.returncode == 0 and len(actual) == len(rows) and not failures and 'STATUS=PASS' in sim_result.stdout else 'FAIL',
        'simulator_exit_code': sim_result.returncode,
        'vectors_sha256': hashlib.sha256(vectors.read_bytes()).hexdigest(),
        'rtl_sha256': hashlib.sha256((ROOT / 'rtl/execution_unit.sv').read_bytes()).hexdigest(),
        'first_failures': failures,
        'recorded_at_utc': datetime.now(timezone.utc).isoformat(),
    }
    (OUT / f'w{width}_report.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(report, indent=2))
    return report


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--width', type=int, choices=(8, 16, 32), required=True)
    args = parser.parse_args()
    report = run(args.width)
    raise SystemExit(0 if report['status'] == 'PASS' else 1)


if __name__ == '__main__':
    main()
