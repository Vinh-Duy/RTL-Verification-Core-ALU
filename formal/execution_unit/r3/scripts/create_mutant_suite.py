#!/usr/bin/env python3
from pathlib import Path
import hashlib

src = Path('formal/execution_unit/observed/execution_unit_observed.sv')
text = src.read_text()
outdir = Path('formal/execution_unit/r3/mutants')
outdir.mkdir(parents=True, exist_ok=True)
mutations = {
    'comparison_gt': ('if (trial >= op_b) begin', 'if (trial > op_b) begin'),
    'wrong_dividend_capture': ('                dividend <= req_a;', '                dividend <= req_b;'),
    'wrong_divisor_capture': ('            op_b <= req_b;', '            op_b <= req_a;'),
    'wrong_remainder_init': ('                remainder <= \'0;', '                remainder <= {{(WIDTH){1\'b0}}, 1\'b1};'),
    'wrong_dividend_bit': ('        trial[0] = dividend[WIDTH-1];', '        trial[0] = dividend[0];'),
    'wrong_quotient_shift': ('            quotient <= {quotient[WIDTH-2:0], 1\'b1};', '            quotient <= {quotient[WIDTH-2:0], 1\'b0};'),
    'wrong_remainder_subtraction': ('                        remainder <= trial - op_b;', '                        remainder <= trial;'),
    'counter_increment_error': ('                    division_count <= division_count + 1\'b1;', '                    division_count <= division_count + 2\'d2;'),
    'wrong_final_boundary': ('                        if (division_count == WIDTH-1) begin', '                        if (division_count == WIDTH-2) begin'),
    'wrong_final_quotient': ('resp_result[WIDTH-1:0] <= {quotient[WIDTH-2:0], 1\'b1};', 'resp_result[WIDTH-1:0] <= \'0;'),
    'wrong_final_remainder': ('resp_result[FULL_WIDTH-1:WIDTH] <= trial - op_b;', 'resp_result[FULL_WIDTH-1:WIDTH] <= \'0;'),
    'divzero_corruption': ("            if (req_b == '0) begin\n                resp_result <= '0;", "            if (req_b == '0) begin\n                resp_result <= '1;"),
}
manifest=[]
for name,(old,new) in mutations.items():
    count=text.count(old)
    if count != 1:
        print(f'SKIP {name}: expected 1 match, found {count}')
        continue
    mutant=text.replace(old,new)
    p=outdir/f'execution_unit_{name}_mutant.sv'
    p.write_text(mutant)
    manifest.append((name,p,hashlib.sha256(mutant.encode()).hexdigest()))
print('source',hashlib.sha256(src.read_bytes()).hexdigest())
for name,p,h in manifest:
    print(name,h,p)
