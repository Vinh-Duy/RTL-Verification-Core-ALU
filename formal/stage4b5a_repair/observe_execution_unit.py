#!/usr/bin/env python3
"""Create an observation-only copy of execution_unit.sv.

This script changes no RTL expressions. It only adds output ports and continuous
assignments for internal state observation. The generated copy is never the
source of the production implementation.
"""
from pathlib import Path
import hashlib
import sys

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "rtl" / "execution_unit.sv"
EXPECTED_SHA256 = "794d2b735a26b4048b9577313578f4824ea411c1bce6599ea1a262bc7ba241a0"

def transform(source: str) -> str:
    sha = hashlib.sha256(source.encode()).hexdigest()
    if sha != EXPECTED_SHA256:
        raise RuntimeError(f"Unexpected production RTL hash: {sha}")

    needle = "    output logic [2*WIDTH-1:0] resp_result\n);"
    replacement = """    output logic [2*WIDTH-1:0] resp_result,
    output logic [1:0] state_dbg,
    output logic [WIDTH-1:0] op_a_dbg,
    output logic [WIDTH-1:0] op_b_dbg,
    output logic [2:0] op_code_dbg,
    output logic [WIDTH:0] remainder_dbg,
    output logic [WIDTH-1:0] dividend_dbg,
    output logic [WIDTH-1:0] quotient_dbg,
    output logic [5:0] division_count_dbg
);"""
    if source.count(needle) != 1:
        raise RuntimeError("production resp_result port pattern was not unique")
    out = source.replace(needle, replacement)

    needle_end = "endmodule\n"
    if out.count(needle_end) != 1:
        raise RuntimeError("production endmodule pattern was not unique")
    assignments = """
    assign state_dbg = state;
    assign op_a_dbg = op_a;
    assign op_b_dbg = op_b;
    assign op_code_dbg = op_code;
    assign remainder_dbg = remainder;
    assign dividend_dbg = dividend;
    assign quotient_dbg = quotient;
    assign division_count_dbg = division_count;
endmodule
"""
    out = out.replace(needle_end, assignments)
    return out

if __name__ == "__main__":
    dst = Path(sys.argv[1]) if len(sys.argv) == 2 else (ROOT / "formal/execution_unit/observed/execution_unit_observed.sv")
    dst.parent.mkdir(parents=True, exist_ok=True)
    text = SOURCE.read_text()
    dst.write_text(transform(text))
    print(dst)
