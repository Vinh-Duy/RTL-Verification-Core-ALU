`timescale 1ns/1ps

module tb_execution_unit_scoreboard #(
    parameter int WIDTH = 8,
    parameter int N_TX  = 1
);
    localparam int FULL_WIDTH = 2 * WIDTH;
    localparam int TIMEOUT_CYCLES = WIDTH + 64;

    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg                  rst_n      = 1'b1;
    reg                  req_valid  = 1'b0;
    reg  [WIDTH-1:0]     req_a      = '0;
    reg  [WIDTH-1:0]     req_b      = '0;
    reg  [2:0]           req_opcode = 3'd0;
    reg                  resp_ready = 1'b0;

    wire                  req_ready;
    wire                  resp_valid;
    wire [FULL_WIDTH-1:0] resp_result;

    execution_unit #(.WIDTH(WIDTH)) dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .req_valid  (req_valid),
        .req_ready  (req_ready),
        .req_a      (req_a),
        .req_b      (req_b),
        .req_opcode (req_opcode),
        .resp_valid (resp_valid),
        .resp_ready (resp_ready),
        .resp_result(resp_result)
    );

    // -------------------------------------------------------------------------
    // Independent passive external-pin handshake monitor (F037)
    // Observes only DUT ports (clk, rst_n, req_*, resp_*), independent of driver.
    // -------------------------------------------------------------------------
    integer               mon_cycle          = 0;
    reg                   mon_reset_seen     = 1'b0;
    reg                   mon_outstanding    = 1'b0;
    reg                   mon_resp_seen      = 1'b0;
    reg  [FULL_WIDTH-1:0] mon_held_result    = '0;
    integer               mon_owner_id       = -1;
    integer               mon_accept_cycle   = 0;
    integer               mon_wait_cycles    = 0;
    integer               mon_accept_count   = 0;
    integer               mon_avail_count    = 0;
    integer               mon_stall_count    = 0;
    integer               mon_transfer_count = 0;
    integer               mon_flush_count    = 0;

    // Immediate async-reset flush tracking and resp_valid deassertion check.
    always @(negedge rst_n) begin
        mon_reset_seen = 1'b1;
        if (mon_outstanding) begin
            mon_flush_count = mon_flush_count + 1;
            $display("MON_FLUSH,%0d,%0d", mon_owner_id, mon_cycle);
            mon_outstanding = 1'b0;
            mon_resp_seen   = 1'b0;
            mon_wait_cycles = 0;
        end
    end

    always @(negedge rst_n) begin
        #1;
        if (rst_n === 1'b0 && resp_valid !== 1'b0)
            $fatal(1, "MONITOR: resp_valid remained asserted during async reset");
    end

    always @(posedge clk) begin : handshake_monitor
        reg req_fire;
        reg resp_fire;

        mon_cycle = mon_cycle + 1;

        if (!mon_reset_seen) begin
            // Ignore pre-startup cycles before initial reset has occurred.
        end else if (rst_n !== 1'b1) begin
            if (resp_valid !== 1'b0)
                $fatal(1, "MONITOR: resp_valid asserted while rst_n low at cycle=%0d", mon_cycle);
            if (mon_outstanding) begin
                mon_flush_count = mon_flush_count + 1;
                $display("MON_FLUSH,%0d,%0d", mon_owner_id, mon_cycle);
                mon_outstanding = 1'b0;
                mon_resp_seen   = 1'b0;
                mon_wait_cycles = 0;
            end
        end else begin
            if (req_ready === 1'bx || resp_valid === 1'bx)
                $fatal(1, "MONITOR: unknown handshake control at cycle=%0d req_ready=%b resp_valid=%b",
                       mon_cycle, req_ready, resp_valid);

            req_fire  = (req_valid  === 1'b1 && req_ready  === 1'b1);
            resp_fire = (resp_valid === 1'b1 && resp_ready === 1'b1);

            if (req_fire && resp_fire)
                $fatal(1, "MONITOR: simultaneous request accept and response transfer at cycle=%0d", mon_cycle);

            // Check protocol invariants on the active interface state.
            if (!mon_outstanding) begin
                if (resp_valid !== 1'b0)
                    $fatal(1, "MONITOR: spurious resp_valid with no outstanding owner at cycle=%0d", mon_cycle);
                if (req_fire) begin
                    mon_owner_id     = mon_accept_count;
                    mon_accept_count = mon_accept_count + 1;
                    mon_outstanding  = 1'b1;
                    mon_resp_seen    = 1'b0;
                    mon_accept_cycle = mon_cycle;
                    mon_wait_cycles  = 0;
                    $display("MON_ACCEPT,%0d,%0d,%0h,%0h,%0d",
                             mon_owner_id, mon_cycle, req_a, req_b, req_opcode);
                end
            end else begin
                if (req_ready !== 1'b0)
                    $fatal(1, "MONITOR: req_ready asserted while owner=%0d outstanding at cycle=%0d",
                           mon_owner_id, mon_cycle);
                if (req_fire)
                    $fatal(1, "MONITOR: second request accepted while owner=%0d outstanding at cycle=%0d",
                           mon_owner_id, mon_cycle);

                if (resp_valid === 1'b1) begin
                    if (!mon_resp_seen) begin
                        mon_resp_seen   = 1'b1;
                        mon_held_result = resp_result;
                        mon_avail_count = mon_avail_count + 1;
                        $display("MON_AVAIL,%0d,%0d,%0h", mon_owner_id, mon_cycle, resp_result);
                    end else begin
                        if (resp_result !== mon_held_result)
                            $fatal(1, "MONITOR: resp_result mutated under stall owner=%0d cycle=%0d got=%0h held=%0h",
                                   mon_owner_id, mon_cycle, resp_result, mon_held_result);
                    end

                    if (resp_fire) begin
                        mon_transfer_count = mon_transfer_count + 1;
                        $display("MON_TRANSFER,%0d,%0d,%0h", mon_owner_id, mon_cycle, resp_result);
                        mon_outstanding = 1'b0;
                        mon_resp_seen   = 1'b0;
                        mon_wait_cycles = 0;
                    end else begin
                        mon_stall_count = mon_stall_count + 1;
                        $display("MON_STALL,%0d,%0d,%0h", mon_owner_id, mon_cycle, resp_result);
                    end
                end else begin
                    if (mon_resp_seen)
                        $fatal(1, "MONITOR: resp_valid dropped before transfer owner=%0d cycle=%0d",
                               mon_owner_id, mon_cycle);
                    mon_wait_cycles = mon_wait_cycles + 1;
                    if (mon_wait_cycles > TIMEOUT_CYCLES)
                        $fatal(1, "MONITOR: response timeout owner=%0d after %0d cycles",
                               mon_owner_id, mon_wait_cycles);
                end
            end
        end
    end

    // -------------------------------------------------------------------------
    // Stimulus driver
    // flush_mode:
    //   0 = normal transaction (with optional stall cycles)
    //   1 = async reset during DIVIDE after reset_after iteration edges
    //   2 = async reset during stalled RESPONSE after reset_after stall edges
    //   3 = async reset during DIVIDE followed by repeated back-to-back reset pulse
    // -------------------------------------------------------------------------
    reg [WIDTH-1:0] vec_a [0:N_TX-1];
    reg [WIDTH-1:0] vec_b [0:N_TX-1];
    integer         vec_op          [0:N_TX-1];
    integer         vec_stall       [0:N_TX-1];
    integer         vec_flush_mode  [0:N_TX-1];
    integer         vec_reset_after [0:N_TX-1];

    reg [1023:0] stimulus_path;
    reg [31:0]   noise_lfsr;
    integer      fd, rc, i, j, guard;

    task automatic drive_noise;
        begin
            noise_lfsr = noise_lfsr * 32'd1664525 + 32'd1013904223;
            req_a      = noise_lfsr[WIDTH-1:0];
            noise_lfsr = noise_lfsr * 32'd1664525 + 32'd1013904223;
            req_b      = noise_lfsr[WIDTH-1:0];
            req_opcode = noise_lfsr[2:0];
            req_valid  = noise_lfsr[5];
        end
    endtask

    task automatic pulse_async_reset_between_edges(input integer repeat_pulses);
        integer p;
        begin
            for (p = 0; p < repeat_pulses; p = p + 1) begin
                #1 rst_n = 1'b0;
                req_valid  = 1'b0;
                resp_ready = 1'b0;
                #2 rst_n = 1'b1;
                #1;
                if (!req_ready || resp_valid)
                    $fatal(1, "DRIVER: post-reset outputs invalid req_ready=%b resp_valid=%b",
                           req_ready, resp_valid);
            end
        end
    endtask

    initial begin
        if (!$value$plusargs("STIMULUS=%s", stimulus_path))
            stimulus_path = "stimulus.hex";

        fd = $fopen(stimulus_path, "r");
        if (fd == 0)
            $fatal(1, "DRIVER: cannot open stimulus file %0s", stimulus_path);
        for (i = 0; i < N_TX; i = i + 1) begin
            rc = $fscanf(fd, "%h %h %d %d %d %d\n",
                         vec_a[i], vec_b[i], vec_op[i],
                         vec_stall[i], vec_flush_mode[i], vec_reset_after[i]);
            if (rc != 6)
                $fatal(1, "DRIVER: malformed stimulus row %0d (rc=%0d)", i, rc);
        end
        $fclose(fd);

        // Startup race-free async reset and known IDLE verification.
        #1 rst_n = 1'b0;
        req_valid  = 1'b0;
        resp_ready = 1'b0;
        #2 rst_n = 1'b1;
        @(posedge clk);
        #1;
        if (!req_ready || resp_valid)
            $fatal(1, "DRIVER: initial reset failed to establish IDLE");

        for (i = 0; i < N_TX; i = i + 1) begin
            noise_lfsr = 32'h5c0b0000 ^ (i * 32'h01020304) ^ WIDTH;

            // Present request cleanly at negedge clk when DUT is ready.
            @(negedge clk);
            guard = 0;
            while (!req_ready) begin
                @(negedge clk);
                guard = guard + 1;
                if (guard > 8)
                    $fatal(1, "DRIVER: req_ready remained low before tx=%0d", i);
            end
            req_a      = vec_a[i];
            req_b      = vec_b[i];
            req_opcode = vec_op[i][2:0];
            req_valid  = 1'b1;
            // Allow immediate zero-stall transfer for fast/div-zero ops only on the cycle
            // AFTER acceptance (keep resp_ready=0 on the acceptance edge).
            resp_ready = 1'b0;

            @(posedge clk);
            #1;
            req_valid = 1'b0;

            if (vec_flush_mode[i] == 1 || vec_flush_mode[i] == 3) begin
                // Flush active nonzero division between edges after vec_reset_after[i] iterations.
                repeat (vec_reset_after[i]) begin
                    @(negedge clk);
                    drive_noise();
                    @(posedge clk);
                    #1;
                end
                if (dut.state !== 2'd1 || resp_valid !== 1'b0 ||
                    dut.division_count !== vec_reset_after[i])
                    $fatal(1, "DRIVER: DIV flush precondition mismatch tx=%0d state=%0d count=%0d resp_valid=%b",
                           i, dut.state, dut.division_count, resp_valid);
                pulse_async_reset_between_edges(vec_flush_mode[i] == 3 ? 2 : 1);
                // Observe one clean idle clock edge after flush to verify no stale response emerges.
                @(posedge clk);
                #1;
                if (resp_valid !== 1'b0 || !req_ready)
                    $fatal(1, "DRIVER: stale response or busy state after DIV flush tx=%0d", i);
                continue;
            end

            // Wait until response becomes available while driving live request-input noise.
            guard = 0;
            while (!resp_valid) begin
                @(negedge clk);
                drive_noise();
                resp_ready = 1'b0;
                @(posedge clk);
                #1;
                guard = guard + 1;
                if (guard > TIMEOUT_CYCLES)
                    $fatal(1, "DRIVER: timed out waiting for resp_valid tx=%0d", i);
            end

            if (vec_flush_mode[i] == 2) begin
                // Hold valid response under backpressure, then flush via between-edge async reset.
                repeat (vec_reset_after[i]) begin
                    @(negedge clk);
                    drive_noise();
                    resp_ready = 1'b0;
                    @(posedge clk);
                    #1;
                end
                if (resp_valid !== 1'b1)
                    $fatal(1, "DRIVER: response dropped before stalled-response reset tx=%0d", i);
                pulse_async_reset_between_edges(1);
                @(posedge clk);
                #1;
                if (resp_valid !== 1'b0 || !req_ready)
                    $fatal(1, "DRIVER: stale response after stalled-response flush tx=%0d", i);
                continue;
            end

            // Hold response for vec_stall[i] backpressure cycles while scrambling request inputs.
            for (j = 0; j < vec_stall[i]; j = j + 1) begin
                @(negedge clk);
                drive_noise();
                resp_ready = 1'b0;
                @(posedge clk);
                #1;
            end

            // Transfer response on the next posedge clk while request inputs continue scrambling.
            @(negedge clk);
            drive_noise();
            resp_ready = 1'b1;
            @(posedge clk);
            #1;
            resp_ready = 1'b0;
            req_valid  = 1'b0;
        end

        // Final idle observation edge catches any post-transfer duplicate response on the last tx.
        @(negedge clk);
        req_valid  = 1'b0;
        resp_ready = 1'b0;
        @(posedge clk);
        #1;

        if (mon_outstanding !== 1'b0)
            $fatal(1, "MONITOR: transaction still outstanding at end of simulation");
        if (mon_accept_count != (mon_transfer_count + mon_flush_count))
            $fatal(1, "MONITOR: conservation violation accepted=%0d transferred=%0d flushed=%0d",
                   mon_accept_count, mon_transfer_count, mon_flush_count);

        $display("MON_SUMMARY,WIDTH=%0d,ACCEPTED=%0d,AVAILABLE=%0d,TRANSFERRED=%0d,FLUSHED=%0d,STALLS=%0d",
                 WIDTH, mon_accept_count, mon_avail_count, mon_transfer_count,
                 mon_flush_count, mon_stall_count);
        $display("SCOREBOARD_PASS WIDTH=%0d", WIDTH);
        $finish;
    end
endmodule
