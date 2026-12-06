#!/usr/bin/env python3
from pathlib import Path
import hashlib

source = Path('formal/execution_unit/observed/execution_unit_observed.sv')
out = Path('formal/execution_unit/r2/mutants/execution_unit_observed_gt_mutant.sv')
text = source.read_text()
old = '                    if (trial >= op_b) begin'
new = '                    if (trial > op_b) begin'
count = text.count(old)
if count != 1:
    raise SystemExit(f'expected one production comparison, found {count}')
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(text.replace(old, new))
print(hashlib.sha256(source.read_bytes()).hexdigest())
print(hashlib.sha256(out.read_bytes()).hexdigest())
