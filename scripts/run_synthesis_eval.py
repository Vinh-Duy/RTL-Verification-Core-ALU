#!/usr/bin/env python3
"""Generic Yosys synthesis and Icarus architectural latency/throughput evaluator.

Synthesizes production rtl/alu_parametric.sv and rtl/execution_unit.sv at
WIDTH=8,16,32 using comparable Yosys passes (synth -noabc), verifies structural
hygiene (zero latches, zero combinational loops, dead fast_result elimination,
zero combinational divider in execution_unit), and empirically validates
execution_unit latency, initiation interval, throughput, and backpressure scaling
in Icarus Verilog. Leaves zero persistent build artifacts on disk.
"""

import argparse
import os
import re
import shutil
import subprocess
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

MODULES = [
    ("alu_parametric", "rtl/alu_parametric.sv"),
    ("execution_unit", "rtl/execution_unit.sv"),
]


def find_yosys(explicit: str | None) -> str:
    if explicit:
        return explicit
    for candidate in (
        shutil.which("yosys"),
        shutil.which("yowasp-yosys"),
        str(Path.home() / "Library/Python/3.10/bin/yowasp-yosys"),
        str(Path.home() / "Documents/RTL-Verification-Toolchain/bin/yosys"),
    ):
        if candidate and Path(candidate).is_file():
            return candidate
    raise SystemExit("ERROR: yosys / yowasp-yosys executable not found.")


def run_yosys(yosys_bin: str, script: str, timeout: int = 180) -> tuple[str, float]:
    is_yowasp = "yowasp" in Path(yosys_bin).name.lower() or "yowasp" in str(Path(yosys_bin).resolve()).lower()
    env = os.environ.copy()
    if is_yowasp:
        env["YOWASP_MOUNT"] = f"/work={ROOT}"
    t0 = time.monotonic()
    proc = subprocess.run(
        [yosys_bin, "-Q", "-T", "-p", script],
        cwd=ROOT, env=env, text=True,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        timeout=timeout,
    )
    elapsed = round(time.monotonic() - t0, 2)
    if proc.returncode != 0:
        raise RuntimeError(f"Yosys exited {proc.returncode}:\n{proc.stdout[-2000:]}")
    return proc.stdout, elapsed


def parse_stat_cells(log: str, top: str) -> tuple[int, dict[str, int]]:
    # Parse the final "Printing statistics." block for module `top`
    blocks = log.split("Printing statistics.")
    if len(blocks) < 2:
        raise ValueError("Missing Yosys stat output")
    section = blocks[-1]
    m_mod = re.search(rf"=== {re.escape(top)} ===(.*?)(?:\n=== |\n\d+\.\s+Executing |\Z)", section, re.S)
    if not m_mod:
        raise ValueError(f"Missing stat section for {top}")
    body = m_mod.group(1)
    m_total = re.search(r"^\s*(\d+)\s+cells\s*$", body, re.M)
    if not m_total:
        raise ValueError(f"Missing total cell count for {top}")
    total = int(m_total.group(1))
    cells: dict[str, int] = {}
    in_cells = False
    for line in body.splitlines():
        if re.match(r"^\s*\d+\s+cells\s*$", line):
            in_cells = True
            continue
        if in_cells:
            m = re.match(r"^\s*(\d+)\s+(\S+)\s*$", line)
            if m:
                cells[m.group(2)] = int(m.group(1))
            elif line.strip() == "":
                break
    return total, cells


def parse_select_count(log: str, marker: str) -> int:
    m = re.search(rf"{re.escape(marker)}\s*\n\s*(\d+)\s+objects\.", log)
    if not m:
        raise ValueError(f"Missing select count for {marker}")
    return int(m.group(1))


def parse_ltp(log: str) -> tuple[int, str, str]:
    m = re.search(r"Longest topological path in \S+ \(length=(\d+)\):(.*?)(?:\n\n|\Z)", log, re.S)
    if not m:
        raise ValueError("Missing ltp output")
    length = int(m.group(1))
    lines = [ln.strip() for ln in m.group(2).strip().splitlines() if ln.strip()]
    start = lines[0] if lines else ""
    end = lines[-1] if lines else ""
    return length, start, end


def synthesize_module(yosys_bin: str, top: str, rel_rtl: str, width: int):
    is_yowasp = "yowasp" in Path(yosys_bin).name.lower() or "yowasp" in str(Path(yosys_bin).resolve()).lower()
    rtl_arg = f"/work/{rel_rtl}" if is_yowasp else str(ROOT / rel_rtl)

    # Pass 1: Pre-techmap RTL structural audit (operators, latches, dead fast_result)
    pre_script = "; ".join([
        f"read_verilog -sv {rtl_arg}",
        f"chparam -set WIDTH {width} {top}",
        f"hierarchy -check -top {top}",
        "proc",
        "opt",
        "fsm",
        "opt",
        "memory",
        "opt",
        "clean -purge",
        "check -assert",
        "log MARK_DIVMOD",
        "select -count t:$div t:$mod",
        "log MARK_MUL",
        "select -count t:$mul",
        "log MARK_LATCH",
        "select -count t:$dlatch t:$adlatch t:$dlatchsr",
        "log MARK_FAST_DEAD",
        "select -count w:fast_result w:fast_a w:fast_b w:fast_opcode",
        "log MARK_DEAD_REGS",
        "select -count w:op_a w:op_code",
        "stat",
    ])
    pre_log, pre_sec = run_yosys(yosys_bin, pre_script)

    if f"Parameter \\WIDTH = {width}" not in pre_log:
        raise AssertionError(f"{top} W{width}: missing Parameter \\WIDTH = {width} in elaboration log")

    divmod_count = parse_select_count(pre_log, "MARK_DIVMOD")
    mul_count = parse_select_count(pre_log, "MARK_MUL")
    latch_count = parse_select_count(pre_log, "MARK_LATCH")
    fast_dead_count = parse_select_count(pre_log, "MARK_FAST_DEAD")
    dead_regs_count = parse_select_count(pre_log, "MARK_DEAD_REGS")
    _, rtl_cells = parse_stat_cells(pre_log, top)

    # Pass 2: Standard generic gate-level synthesis (comparable across all modules & widths)
    gate_script = "; ".join([
        f"read_verilog -sv {rtl_arg}",
        f"chparam -set WIDTH {width} {top}",
        f"hierarchy -check -top {top}",
        f"synth -noabc -top {top}",
        "clean -purge",
        "check -assert",
        "stat",
        "ltp -noff",
    ])
    gate_log, gate_sec = run_yosys(yosys_bin, gate_script)

    total_cells, cell_map = parse_stat_cells(gate_log, top)
    seq_cells = {k: v for k, v in cell_map.items() if "DFF" in k or "LATCH" in k}
    comb_cells = {k: v for k, v in cell_map.items() if k not in seq_cells}
    seq_total = sum(seq_cells.values())
    comb_total = sum(comb_cells.values())
    gate_latches = sum(v for k, v in cell_map.items() if "LATCH" in k)

    ltp_len, ltp_start, ltp_end = parse_ltp(gate_log)
    warnings = sorted(set(re.findall(r"^Warning:.*$", gate_log, re.M)))
    check_ok = "Found and reported 0 problems." in gate_log

    if not check_ok or latch_count != 0 or gate_latches != 0:
        raise AssertionError(f"{top} W{width}: check_ok={check_ok} latches={latch_count}/{gate_latches}")
    if top == "execution_unit":
        if divmod_count != 0:
            raise AssertionError(f"execution_unit W{width}: unexpected combinational $div/$mod ({divmod_count})")
        if fast_dead_count != 0:
            raise AssertionError(f"execution_unit W{width}: fast_result not eliminated ({fast_dead_count})")

    return {
        "module": top,
        "width": width,
        "rtl_cells": rtl_cells,
        "divmod_ops": divmod_count,
        "mul_ops": mul_count,
        "latches": latch_count + gate_latches,
        "fast_dead_wires": fast_dead_count,
        "dead_op_a_opcode_wires": dead_regs_count,
        "total_cells": total_cells,
        "comb_cells": comb_total,
        "seq_cells": seq_total,
        "cell_breakdown": dict(sorted(cell_map.items())),
        "ltp_levels": ltp_len,
        "ltp_start": ltp_start,
        "ltp_end": ltp_end,
        "warnings": warnings,
        "seconds": round(pre_sec + gate_sec, 2),
    }


LATENCY_TB = r"""`timescale 1ns/1ps
module tb_arch_eval #(parameter int WIDTH = 8);
    localparam int N_BURST = 8;
    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg rst_n = 1'b1;
    reg req_valid = 1'b0;
    reg [WIDTH-1:0] req_a = '0, req_b = '0;
    reg [2:0] req_opcode = 3'd0;
    reg resp_ready = 1'b0;

    wire req_ready, resp_valid;
    wire [2*WIDTH-1:0] resp_result;

    execution_unit #(.WIDTH(WIDTH)) dut (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_a(req_a), .req_b(req_b), .req_opcode(req_opcode),
        .resp_valid(resp_valid), .resp_ready(resp_ready), .resp_result(resp_result)
    );

    integer cyc = 0;
    always @(posedge clk) cyc <= cyc + 1;

    task automatic do_reset;
        begin
            #1 rst_n = 1'b0;
            req_valid = 1'b0;
            resp_ready = 1'b0;
            #2 rst_n = 1'b1;
            @(posedge clk); #1;
        end
    endtask

    // Measure a burst of N_BURST back-to-back transactions with fixed stall cycles S.
    task automatic measure_burst(
        input [127:0] tag,
        input [WIDTH-1:0] a_in,
        input [WIDTH-1:0] b_in,
        input [2:0] op_in,
        input integer stall_s
    );
        integer k, acc_c, avail_c, xfer_c, first_acc, last_acc, prev_acc;
        integer avail_lat, xfer_lat, ii_cycles, saw_avail, stalled;
        begin
            do_reset();
            first_acc = -1;
            last_acc  = -1;
            prev_acc  = -1;
            ii_cycles = -1;

            for (k = 0; k < N_BURST; k = k + 1) begin
                // Wait until IDLE/ready and assert request immediately (back-to-back)
                @(negedge clk);
                while (!req_ready) @(negedge clk);
                req_a = a_in; req_b = b_in; req_opcode = op_in;
                req_valid = 1'b1;
                resp_ready = 1'b0;
                @(posedge clk);
                acc_c = cyc;
                if (first_acc < 0) first_acc = acc_c;
                if (prev_acc >= 0) ii_cycles = acc_c - prev_acc;
                prev_acc = acc_c;
                last_acc = acc_c;
                #1;
                req_valid = 1'b0;

                // Wait for availability, then hold stall_s cycles, then transfer
                saw_avail = 0;
                stalled = 0;
                while (!saw_avail) begin
                    @(negedge clk);
                    if (resp_valid && stall_s == 0)
                        resp_ready = 1'b1;
                    else
                        resp_ready = 1'b0;
                    @(posedge clk);
                    if (resp_valid) begin
                        saw_avail = 1;
                        avail_c = cyc;
                        if (resp_ready) begin
                            xfer_c = cyc;
                        end else begin
                            stalled = 1;
                        end
                    end
                    #1;
                end

                if (stall_s > 0) begin
                    while (stalled < stall_s) begin
                        @(negedge clk);
                        resp_ready = 1'b0;
                        @(posedge clk);
                        stalled = stalled + 1;
                        #1;
                    end
                    @(negedge clk);
                    resp_ready = 1'b1;
                    @(posedge clk);
                    xfer_c = cyc;
                    #1;
                end
                resp_ready = 1'b0;
                avail_lat = avail_c - acc_c;
                xfer_lat  = xfer_c - acc_c;
            end

            $display("ARCH,%0d,%0s,%0d,%0d,%0d,%0d,%0d",
                     WIDTH, tag, stall_s, avail_lat, xfer_lat, ii_cycles, (last_acc - first_acc));
        end
    endtask

    initial begin
        measure_burst("FAST_ADD", {WIDTH{1'b1}}, 1, 3'd0, 0);
        measure_burst("FAST_MUL", {WIDTH{1'b1}}, {WIDTH{1'b1}}, 3'd2, 0);
        measure_burst("FAST_ADD", {WIDTH{1'b1}}, 1, 3'd0, 4);
        measure_burst("DIV_ZERO", {WIDTH{1'b1}}, 0, 3'd3, 0);
        measure_burst("DIV_ZERO", {WIDTH{1'b1}}, 0, 3'd3, 4);
        measure_burst("DIV_NONZ", {WIDTH{1'b1}}, 3, 3'd3, 0);
        measure_burst("DIV_NONZ", {WIDTH{1'b1}}, 3, 3'd3, 4);
        measure_burst("DIV_NONZ", {WIDTH{1'b1}}, 3, 3'd3, 10);
        $finish;
    end
endmodule
"""


def validate_architecture_sim(widths: list[int]):
    rows = []
    with tempfile.TemporaryDirectory(prefix="arch_eval_") as tmp:
        tb_file = Path(tmp) / "tb_arch_eval.sv"
        tb_file.write_text(LATENCY_TB)
        for w in widths:
            img = Path(tmp) / f"arch_w{w}.vvp"
            comp = subprocess.run(
                ["iverilog", "-g2012", "-s", "tb_arch_eval",
                 f"-Ptb_arch_eval.WIDTH={w}", "-o", str(img),
                 str(ROOT / "rtl/execution_unit.sv"), str(tb_file)],
                cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            )
            if comp.returncode != 0:
                raise RuntimeError(f"Icarus compile failed W{w}:\n{comp.stdout}")
            sim = subprocess.run(["vvp", str(img)], cwd=tmp, text=True,
                                 stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            if sim.returncode != 0:
                raise RuntimeError(f"Icarus sim failed W{w}:\n{sim.stdout}")
            for line in sim.stdout.splitlines():
                if not line.startswith("ARCH,"):
                    continue
                _, sw, tag, s_str, avail_s, xfer_s, ii_s, span_s = line.split(",")
                width_i = int(sw)
                stall_i = int(s_str)
                avail_i = int(avail_s)
                xfer_i = int(xfer_s)
                ii_i = int(ii_s)
                span_i = int(span_s)
                tag = tag.strip()

                exp_avail = (width_i + 1) if tag == "DIV_NONZ" else 1
                exp_xfer = exp_avail + stall_i
                exp_ii = exp_avail + 1 + stall_i
                if (avail_i, xfer_i, ii_i) != (exp_avail, exp_xfer, exp_ii):
                    raise AssertionError(
                        f"W{width_i} {tag} S={stall_i}: got avail={avail_i} xfer={xfer_i} ii={ii_i}, "
                        f"expected {exp_avail}/{exp_xfer}/{exp_ii}"
                    )
                if span_i != 7 * exp_ii:
                    raise AssertionError(f"W{width_i} {tag}: burst span {span_i} != {7 * exp_ii}")
                rows.append({
                    "width": width_i, "op_class": tag, "stall": stall_i,
                    "avail_lat": avail_i, "xfer_lat": xfer_i,
                    "ii": ii_i, "throughput": round(1.0 / ii_i, 4),
                })
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--yosys", default=None)
    parser.add_argument("--widths", default="8,16,32")
    parser.add_argument("--skip-sim", action="store_true")
    args = parser.parse_args()

    yosys_bin = find_yosys(args.yosys)
    widths = [int(x) for x in args.widths.split(",")]

    print("=== Generic Yosys Synthesis (synth -noabc) ===", flush=True)
    synth_results = []
    for top, rel_rtl in MODULES:
        for w in widths:
            res = synthesize_module(yosys_bin, top, rel_rtl, w)
            synth_results.append(res)
            print(
                f"{res['module']:15s} W={w:2d} | total={res['total_cells']:6d} "
                f"comb={res['comb_cells']:6d} seq={res['seq_cells']:3d} "
                f"ltp={res['ltp_levels']:3d} | $div/$mod={res['divmod_ops']} $mul={res['mul_ops']} "
                f"latches={res['latches']} fast_dead={res['fast_dead_wires']} "
                f"dead_opa_op={res['dead_op_a_opcode_wires']} | {res['seconds']}s",
                flush=True,
            )
            print(f"    cells: {res['cell_breakdown']}", flush=True)
            print(f"    ltp_path: {res['ltp_start']}  -->  {res['ltp_end']}", flush=True)
            if res["warnings"]:
                print(f"    warnings: {res['warnings']}", flush=True)

    if not args.skip_sim:
        print("\n=== Icarus Latency & Throughput Validation (rtl/execution_unit.sv) ===", flush=True)
        arch_rows = validate_architecture_sim(widths)
        for r in arch_rows:
            print(
                f"W={r['width']:2d} {r['op_class']:8s} stall={r['stall']:2d} | "
                f"avail={r['avail_lat']:2d}c xfer={r['xfer_lat']:2d}c II={r['ii']:2d}c "
                f"throughput={r['throughput']:.4f} tx/cyc",
                flush=True,
            )


if __name__ == "__main__":
    main()
