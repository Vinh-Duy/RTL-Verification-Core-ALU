#!/usr/bin/env python3
"""Functional simulation validation and synthesis comparison for execution_unit_iter_mul.

1. Validates rtl/execution_unit_iter_mul.sv across WIDTH=8, 16, 32 in Icarus Verilog
   using an independent passive external-pin handshake monitor and Python arbitrary-
   precision reference arithmetic (verification.sequential_model.execute).
   Covers zero/max/full-width/random MUL operands, exact MUL latency & throughput,
   backpressure, reset during MULTIPLY (early/mid/final-iter) & DIVIDE, stalled-response
   reset, recovery, and mixed traffic across all 8 opcodes.
2. Runs identical Yosys generic synthesis (synth -noabc; clean -purge; check -assert;
   ltp -noff) on baseline rtl/execution_unit.sv and rtl/execution_unit_iter_mul.sv,
   reporting exact cell/FF/depth/latency/throughput deltas.

All intermediate files are placed in auto-cleaned OS temporary directories.
"""

import argparse
import json
import random
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from verification.sequential_model import execute  # noqa: E402
from scripts.run_synthesis_eval import find_yosys, synthesize_module  # noqa: E402

OPS = {"ADD": 0, "SUB": 1, "MUL": 2, "DIV": 3, "AND": 4, "OR": 5, "XOR": 6, "SHL": 7}

TB_SOURCE = r"""`timescale 1ns/1ps
module tb_iter_mul_eval #(parameter int WIDTH = 8, parameter int N_TX = 1);
    localparam int FULL_WIDTH = 2 * WIDTH;
    localparam int TIMEOUT_CYCLES = WIDTH + 64;

    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg rst_n = 1'b1, req_valid = 1'b0, resp_ready = 1'b0;
    reg [WIDTH-1:0] req_a = '0, req_b = '0;
    reg [2:0] req_opcode = 3'd0;
    wire req_ready, resp_valid;
    wire [FULL_WIDTH-1:0] resp_result;

    execution_unit_iter_mul #(.WIDTH(WIDTH)) dut (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_a(req_a), .req_b(req_b), .req_opcode(req_opcode),
        .resp_valid(resp_valid), .resp_ready(resp_ready), .resp_result(resp_result)
    );

    // Independent passive external-pin handshake monitor
    integer mon_cycle = 0, mon_owner_id = -1, mon_wait = 0;
    integer mon_acc = 0, mon_avail = 0, mon_stall = 0, mon_xfer = 0, mon_flush = 0;
    reg mon_reset_seen = 1'b0, mon_out = 1'b0, mon_rseen = 1'b0;
    reg [FULL_WIDTH-1:0] mon_held = '0;

    always @(negedge rst_n) begin
        mon_reset_seen = 1'b1;
        if (mon_out) begin
            mon_flush = mon_flush + 1;
            $display("MON_FLUSH,%0d,%0d", mon_owner_id, mon_cycle);
            mon_out = 1'b0; mon_rseen = 1'b0; mon_wait = 0;
        end
    end

    always @(negedge rst_n) begin
        #1;
        if (rst_n === 1'b0 && resp_valid !== 1'b0)
            $fatal(1, "MONITOR: resp_valid stayed high during async reset");
    end

    always @(posedge clk) begin : monitor
        reg req_fire, resp_fire;
        mon_cycle = mon_cycle + 1;
        if (!mon_reset_seen) begin
        end else if (rst_n !== 1'b1) begin
            if (resp_valid !== 1'b0)
                $fatal(1, "MONITOR: resp_valid high while rst_n low");
        end else begin
            if (req_ready === 1'bx || resp_valid === 1'bx)
                $fatal(1, "MONITOR: unknown handshake control");
            req_fire  = (req_valid === 1'b1 && req_ready === 1'b1);
            resp_fire = (resp_valid === 1'b1 && resp_ready === 1'b1);
            if (req_fire && resp_fire)
                $fatal(1, "MONITOR: simultaneous accept and transfer");
            if (!mon_out) begin
                if (resp_valid !== 1'b0)
                    $fatal(1, "MONITOR: spurious resp_valid when idle");
                if (req_fire) begin
                    mon_owner_id = mon_acc;
                    mon_acc = mon_acc + 1;
                    mon_out = 1'b1; mon_rseen = 1'b0; mon_wait = 0;
                    $display("MON_ACCEPT,%0d,%0d,%0h,%0h,%0d",
                             mon_owner_id, mon_cycle, req_a, req_b, req_opcode);
                end
            end else begin
                if (req_ready !== 1'b0 || req_fire)
                    $fatal(1, "MONITOR: req_ready asserted while busy");
                if (resp_valid === 1'b1) begin
                    if (!mon_rseen) begin
                        mon_rseen = 1'b1; mon_held = resp_result;
                        mon_avail = mon_avail + 1;
                        $display("MON_AVAIL,%0d,%0d,%0h", mon_owner_id, mon_cycle, resp_result);
                    end else if (resp_result !== mon_held) begin
                        $fatal(1, "MONITOR: resp_result changed during stall");
                    end
                    if (resp_fire) begin
                        mon_xfer = mon_xfer + 1;
                        $display("MON_TRANSFER,%0d,%0d,%0h", mon_owner_id, mon_cycle, resp_result);
                        mon_out = 1'b0; mon_rseen = 1'b0; mon_wait = 0;
                    end else begin
                        mon_stall = mon_stall + 1;
                        $display("MON_STALL,%0d,%0d,%0h", mon_owner_id, mon_cycle, resp_result);
                    end
                end else begin
                    if (mon_rseen) $fatal(1, "MONITOR: resp_valid dropped under stall");
                    mon_wait = mon_wait + 1;
                    if (mon_wait > TIMEOUT_CYCLES) $fatal(1, "MONITOR: response timeout");
                end
            end
        end
    end

    // flush_mode: 0=normal, 1=reset during MULTIPLY (state==1), 2=reset during DIVIDE (state==2),
    //             3=reset during stalled RESPONSE
    reg [WIDTH-1:0] vec_a [0:N_TX-1], vec_b [0:N_TX-1];
    integer vec_op [0:N_TX-1], vec_stall [0:N_TX-1], vec_fmode [0:N_TX-1], vec_rafter [0:N_TX-1];
    reg [1023:0] stim_path;
    reg [31:0] lfsr;
    integer fd, rc, i, j, guard;

    task automatic drive_noise;
        begin
            lfsr = lfsr * 32'd1664525 + 32'd1013904223;
            req_a = lfsr[WIDTH-1:0];
            lfsr = lfsr * 32'd1664525 + 32'd1013904223;
            req_b = lfsr[WIDTH-1:0];
            req_opcode = lfsr[2:0];
            req_valid = lfsr[5];
        end
    endtask

    task automatic pulse_reset;
        begin
            #1 rst_n = 1'b0; req_valid = 1'b0; resp_ready = 1'b0;
            #2 rst_n = 1'b1; #1;
            if (!req_ready || resp_valid) $fatal(1, "DRIVER: bad post-reset outputs");
        end
    endtask

    initial begin
        if (!$value$plusargs("STIMULUS=%s", stim_path)) stim_path = "stimulus.hex";
        fd = $fopen(stim_path, "r");
        if (fd == 0) $fatal(1, "cannot open stimulus");
        for (i = 0; i < N_TX; i = i + 1) begin
            rc = $fscanf(fd, "%h %h %d %d %d %d\n",
                         vec_a[i], vec_b[i], vec_op[i], vec_stall[i], vec_fmode[i], vec_rafter[i]);
            if (rc != 6) $fatal(1, "malformed row %0d", i);
        end
        $fclose(fd);

        pulse_reset();
        @(posedge clk); #1;

        for (i = 0; i < N_TX; i = i + 1) begin
            lfsr = 32'h717e0000 ^ (i * 32'h01020304) ^ WIDTH;
            @(negedge clk);
            if (!req_ready) $fatal(1, "DRIVER: req_ready low before tx=%0d", i);
            req_a = vec_a[i]; req_b = vec_b[i]; req_opcode = vec_op[i][2:0];
            req_valid = 1'b1; resp_ready = 1'b0;
            @(posedge clk); #1;
            req_valid = 1'b0;

            if (vec_fmode[i] == 1 || vec_fmode[i] == 2) begin
                repeat (vec_rafter[i]) begin
                    @(negedge clk); drive_noise();
                    @(posedge clk); #1;
                end
                if (dut.state !== vec_fmode[i][1:0] || resp_valid !== 1'b0 ||
                    dut.iter_count !== vec_rafter[i])
                    $fatal(1, "DRIVER: active-reset precondition mismatch tx=%0d state=%0d cnt=%0d",
                           i, dut.state, dut.iter_count);
                pulse_reset();
                @(posedge clk); #1;
                if (resp_valid !== 1'b0 || !req_ready) $fatal(1, "DRIVER: stale state after flush");
                continue;
            end

            guard = 0;
            while (!resp_valid) begin
                @(negedge clk); drive_noise(); resp_ready = 1'b0;
                @(posedge clk); #1;
                guard = guard + 1;
                if (guard > TIMEOUT_CYCLES) $fatal(1, "DRIVER: timeout waiting for resp_valid");
            end

            if (vec_fmode[i] == 3) begin
                repeat (vec_rafter[i]) begin
                    @(negedge clk); drive_noise(); resp_ready = 1'b0;
                    @(posedge clk); #1;
                end
                pulse_reset();
                @(posedge clk); #1;
                if (resp_valid !== 1'b0 || !req_ready) $fatal(1, "DRIVER: stale stalled response");
                continue;
            end

            for (j = 0; j < vec_stall[i]; j = j + 1) begin
                @(negedge clk); drive_noise(); resp_ready = 1'b0;
                @(posedge clk); #1;
            end
            @(negedge clk); drive_noise(); resp_ready = 1'b1;
            @(posedge clk); #1;
            resp_ready = 1'b0; req_valid = 1'b0;
        end

        @(negedge clk); req_valid = 1'b0; resp_ready = 1'b0;
        @(posedge clk); #1;
        if (mon_out !== 1'b0 || mon_acc != (mon_xfer + mon_flush))
            $fatal(1, "MONITOR: conservation violation");
        $display("ITER_MUL_PASS WIDTH=%0d ACC=%0d XFER=%0d FLUSH=%0d STALL=%0d",
                 WIDTH, mon_acc, mon_xfer, mon_flush, mon_stall);
        $finish;
    end
endmodule
"""


def build_vectors(width: int, seed: int, random_count: int):
    m = (1 << width) - 1
    msb = 1 << (width - 1)
    alt_a = int("aa" * (width // 8), 16)
    alt_b = int("55" * (width // 8), 16)
    tx = [
        # Targeted MUL boundary & full-width product cases (including back-to-back zero-stall)
        (0, 0, OPS["MUL"], 0, 0, 0, "mul-0x0"),
        (0, m, OPS["MUL"], 0, 0, 0, "mul-0xmax"),
        (m, 0, OPS["MUL"], 0, 0, 0, "mul-maxx0"),
        (1, m, OPS["MUL"], 0, 0, 0, "mul-1xmax"),
        (m, 1, OPS["MUL"], 0, 0, 0, "mul-maxx1"),
        (m, m, OPS["MUL"], 0, 0, 0, "mul-maxxmax-zero-stall"),
        (m, m, OPS["MUL"], 8, 0, 0, "mul-maxxmax-stalled"),
        (msb, msb, OPS["MUL"], 0, 0, 0, "mul-msbxmsb"),
        (msb, 2, OPS["MUL"], 1, 0, 0, "mul-msbx2"),
        (alt_a, alt_b, OPS["MUL"], 3, 0, 0, "mul-alternating"),
        (m, 2, OPS["MUL"], 0, 0, 0, "mul-maxx2"),
        # All other opcodes + mixed transitions
        (m, 1, OPS["ADD"], 0, 0, 0, "add-carry"),
        (0, 1, OPS["SUB"], 2, 0, 0, "sub-underflow"),
        (m, 0, OPS["DIV"], 0, 0, 0, "div-zero"),
        (m, 3, OPS["DIV"], 5, 0, 0, "div-max-by-3"),
        (13, 3, OPS["MUL"], 0, 0, 0, "mul-after-div"),
        (13, 3, OPS["DIV"], 0, 0, 0, "div-after-mul"),
        (alt_a, alt_b, OPS["AND"], 0, 0, 0, "and"),
        (alt_a, alt_b, OPS["OR"], 1, 0, 0, "or"),
        (alt_a, alt_b, OPS["XOR"], 0, 0, 0, "xor"),
        (m, width - 1, OPS["SHL"], 0, 0, 0, "shl-max-by-w-1"),
        (m, width, OPS["SHL"], 2, 0, 0, "shl-max-by-w"),
        # Reset during MULTIPLY (early, mid, final-iteration boundary) + recovery
        (m, m, OPS["MUL"], 0, 1, 1, "reset-mul-early"),
        (alt_a, 7, OPS["MUL"], 0, 0, 0, "recover-mul-after-early-reset"),
        (m, alt_b, OPS["MUL"], 0, 1, width // 2, "reset-mul-mid"),
        (19, 11, OPS["ADD"], 0, 0, 0, "recover-add-after-mid-mul-reset"),
        (m, m, OPS["MUL"], 0, 1, width - 1, "reset-mul-final-iter"),
        (m, 3, OPS["MUL"], 0, 0, 0, "recover-mul-after-final-iter-reset"),
        # Reset during stalled MUL response & during DIVIDE + recovery
        (m, m, OPS["MUL"], 0, 3, 3, "reset-stalled-mul-response"),
        (13, 3, OPS["DIV"], 0, 0, 0, "recover-div-after-stalled-mul-reset"),
        (m, 3, OPS["DIV"], 0, 2, width - 1, "reset-div-final-iter"),
        (m, 5, OPS["MUL"], 2, 0, 0, "recover-mul-after-div-reset"),
    ]
    rng = random.Random(seed ^ (width * 0x517CC1B7))
    for n in range(random_count):
        # 50% MUL + 50% mixed across all 8 opcodes
        op = OPS["MUL"] if (n % 2 == 0) else (n % 8)
        a = rng.getrandbits(width)
        b = rng.getrandbits(width)
        if op == OPS["DIV"] and n % 9 == 0:
            b = 0
        stall = rng.choice([0, 0, 1, 4, 15])
        tx.append((a, b, op, stall, 0, 0, f"rand-{n:03d}"))
    return tx


def validate_sim(width: int, seed: int, random_count: int):
    rows = build_vectors(width, seed, random_count)
    with tempfile.TemporaryDirectory(prefix=f"iter_mul_w{width}_") as tmp:
        tdir = Path(tmp)
        tb = tdir / "tb_iter_mul_eval.sv"
        tb.write_text(TB_SOURCE)
        stim = tdir / "stimulus.hex"
        stim.write_text(
            "".join(f"{a:x} {b:x} {op} {st} {fm} {ra}\n" for a, b, op, st, fm, ra, _ in rows)
        )
        img = tdir / "sim.vvp"
        comp = subprocess.run(
            ["iverilog", "-g2012", "-s", "tb_iter_mul_eval",
             f"-Ptb_iter_mul_eval.WIDTH={width}", f"-Ptb_iter_mul_eval.N_TX={len(rows)}",
             "-o", str(img), str(ROOT / "rtl/execution_unit_iter_mul.sv"), str(tb)],
            cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        )
        if comp.returncode != 0:
            raise RuntimeError(f"W{width} compile failed:\n{comp.stdout}")
        sim = subprocess.run(["vvp", str(img), f"+STIMULUS={stim}"], cwd=tdir,
                             text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if sim.returncode != 0:
            raise RuntimeError(f"W{width} sim failed:\n{sim.stdout[-2000:]}")

    accepts, avails, transfers, flushes, stalls = {}, {}, {}, {}, {}
    for ln in sim.stdout.splitlines():
        if not ln.startswith("MON_"):
            continue
        p = ln.split(",")
        k, tid = p[0], int(p[1])
        if k == "MON_ACCEPT":
            accepts[tid] = (int(p[2]), int(p[3], 16), int(p[4], 16), int(p[5]))
        elif k == "MON_AVAIL":
            avails[tid] = (int(p[2]), int(p[3], 16))
        elif k == "MON_TRANSFER":
            transfers[tid] = (int(p[2]), int(p[3], 16))
        elif k == "MON_FLUSH":
            flushes[tid] = int(p[2])
        elif k == "MON_STALL":
            stalls.setdefault(tid, []).append((int(p[2]), int(p[3], 16)))

    if len(accepts) != len(rows):
        raise AssertionError(f"W{width}: accept count {len(accepts)} != {len(rows)}")

    mul_back2back_ii = []
    mul_count = 0
    for i, (a, b, op, stall, fm, ra, label) in enumerate(rows):
        acc_c, acc_a, acc_b, acc_op = accepts[i]
        if (acc_a, acc_b, acc_op) != (a, b, op):
            raise AssertionError(f"W{width} tx{i} ({label}): accepted identity mismatch")
        if op == OPS["MUL"]:
            mul_count += 1
        if fm in (1, 2):
            if i in avails or i in transfers or i not in flushes:
                raise AssertionError(f"W{width} tx{i} ({label}): active flush error")
            continue
        want = execute(a, b, op, width)
        avail_c, avail_d = avails[i]
        is_iter = (op == OPS["MUL"]) or (op == OPS["DIV"] and b != 0)
        exp_lat = (width + 1) if is_iter else 1
        if avail_c - acc_c != exp_lat:
            raise AssertionError(f"W{width} tx{i} ({label}): latency {avail_c - acc_c} != {exp_lat}")
        if avail_d != want:
            raise AssertionError(f"W{width} tx{i} ({label}): avail {avail_d:#x} != {want:#x}")
        obs_stalls = stalls.get(i, [])
        if fm == 3:
            if len(obs_stalls) != ra or i not in flushes or i in transfers:
                raise AssertionError(f"W{width} tx{i} ({label}): stalled flush mismatch")
            continue
        if len(obs_stalls) != stall:
            raise AssertionError(f"W{width} tx{i} ({label}): stalls {len(obs_stalls)} != {stall}")
        xfer_c, xfer_d = transfers[i]
        if xfer_d != want or xfer_c != avail_c + stall:
            raise AssertionError(f"W{width} tx{i} ({label}): transfer mismatch")
        if i > 0 and rows[i - 1][2] == OPS["MUL"] and rows[i - 1][3] == 0 and rows[i - 1][4] == 0:
            mul_back2back_ii.append(acc_c - accepts[i - 1][0])

    if not mul_back2back_ii or any(ii != width + 2 for ii in mul_back2back_ii):
        raise AssertionError(f"W{width}: unexpected MUL II values {mul_back2back_ii}")

    return {
        "width": width, "transactions": len(rows), "mul_tx": mul_count,
        "accepted": len(accepts), "transferred": len(transfers), "flushed": len(flushes),
        "stalls": sum(len(v) for v in stalls.values()),
        "mul_avail_lat": width + 1, "mul_min_ii": width + 2,
        "mul_max_tp": round(1.0 / (width + 2), 4),
        "verdict": "PASS",
    }


def pct(new: float, old: float) -> str:
    return f"{((new - old) / old) * 100.0:+.1f}%"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--yosys", default=None)
    parser.add_argument("--widths", default="8,16,32")
    parser.add_argument("--seed", type=int, default=2026)
    parser.add_argument("--random-count", type=int, default=100)
    parser.add_argument("--skip-synth", action="store_true")
    args = parser.parse_args()

    widths = [int(x) for x in args.widths.split(",")]

    print("=== 1. Functional Simulation Validation (rtl/execution_unit_iter_mul.sv) ===", flush=True)
    for w in widths:
        sim_res = validate_sim(w, args.seed, args.random_count)
        print(json.dumps(sim_res), flush=True)

    if args.skip_synth:
        return

    yosys_bin = find_yosys(args.yosys)

    print("\n=== 2. Generic Synthesis Comparison (synth -noabc; clean -purge; check -assert; ltp -noff) ===", flush=True)
    for w in widths:
        base = synthesize_module(yosys_bin, "execution_unit", "rtl/execution_unit.sv", w)
        exp = synthesize_module(yosys_bin, "execution_unit_iter_mul", "rtl/execution_unit_iter_mul.sv", w)
        if exp["mul_ops"] != 0 or exp["divmod_ops"] != 0 or exp["latches"] != 0:
            raise AssertionError(f"W{w}: unexpected ops/latches in iter_mul: {exp}")
        base_mul_lat, exp_mul_lat = 1, w + 1
        base_mul_ii, exp_mul_ii = 2, w + 2
        base_mul_tp, exp_mul_tp = 1.0 / base_mul_ii, 1.0 / exp_mul_ii
        print(
            f"\n--- WIDTH = {w} ---\n"
            f"  Total cells : {base['total_cells']:5d} -> {exp['total_cells']:5d} ({pct(exp['total_cells'], base['total_cells'])})\n"
            f"  Comb. cells : {base['comb_cells']:5d} -> {exp['comb_cells']:5d} ({pct(exp['comb_cells'], base['comb_cells'])})\n"
            f"  Flip-flops  : {base['seq_cells']:5d} -> {exp['seq_cells']:5d} ({pct(exp['seq_cells'], base['seq_cells'])})\n"
            f"  Logic depth : {base['ltp_levels']:5d} -> {exp['ltp_levels']:5d} ({pct(exp['ltp_levels'], base['ltp_levels'])})  [ltp -noff]\n"
            f"  MUL avail   : {base_mul_lat:5d}c -> {exp_mul_lat:5d}c ({exp_mul_lat / base_mul_lat:.1f}x)\n"
            f"  MUL min II  : {base_mul_ii:5d}c -> {exp_mul_ii:5d}c ({exp_mul_ii / base_mul_ii:.1f}x)\n"
            f"  MUL max TP  : {base_mul_tp:.4f} -> {exp_mul_tp:.4f} tx/cyc ({pct(exp_mul_tp, base_mul_tp)})\n"
            f"  exp $mul={exp['mul_ops']} $div/$mod={exp['divmod_ops']} latches={exp['latches']} warnings={len(exp['warnings'])}\n"
            f"  exp cells   : {exp['cell_breakdown']}\n"
            f"  exp ltp_path: {exp['ltp_start']}  -->  {exp['ltp_end']}",
            flush=True,
        )


if __name__ == "__main__":
    main()
