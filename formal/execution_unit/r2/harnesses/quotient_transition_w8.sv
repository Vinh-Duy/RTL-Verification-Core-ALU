`timescale 1ns/1ps

module quotient_transition_w8 (
    input logic clk,
    input logic rst_n,
    input logic req_valid,
    input logic [7:0] req_a,
    input logic [7:0] req_b,
    input logic [2:0] req_opcode,
    input logic resp_ready,
    output logic req_ready,
    output logic resp_valid,
    output logic [15:0] resp_result
);
    wire [1:0] state_dbg;
    wire [7:0] op_a_dbg;
    wire [7:0] op_b_dbg;
    wire [2:0] op_code_dbg;
    wire [8:0] remainder_dbg;
    wire [7:0] dividend_dbg;
    wire [7:0] quotient_dbg;
    wire [5:0] division_count_dbg;

    execution_unit #(.WIDTH(8)) dut (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_a(req_a), .req_b(req_b), .req_opcode(req_opcode),
        .resp_valid(resp_valid), .resp_ready(resp_ready),
        .resp_result(resp_result),
        .state_dbg(state_dbg), .op_a_dbg(op_a_dbg),
        .op_b_dbg(op_b_dbg), .op_code_dbg(op_code_dbg),
        .remainder_dbg(remainder_dbg), .dividend_dbg(dividend_dbg),
        .quotient_dbg(quotient_dbg),
        .division_count_dbg(division_count_dbg)
    );

    initial assume(rst_n == 1'b0);

    always @(posedge clk) begin
        if (rst_n) begin
            if ($past(rst_n) &&
                $past(state_dbg) == 2'd1 &&
                $past(op_code_dbg) == 3'd3 &&
                $past(op_b_dbg) != '0) begin
                logic [8:0] prev_trial;
                logic [7:0] expected_quotient;
                prev_trial = $past(remainder_dbg) << 1;
                prev_trial[0] = $past(dividend_dbg[7]);
                if (prev_trial >= $past(op_b_dbg)) begin
                    expected_quotient = {$past(quotient_dbg[6:0]), 1'b1};
                    assert(quotient_dbg == expected_quotient);
                    cover(1'b1);
                end else begin
                    expected_quotient = {$past(quotient_dbg[6:0]), 1'b0};
                    assert(quotient_dbg == expected_quotient);
                    cover(1'b1);
                end
            end
        end
    end

    always @(*) assume(req_opcode == 3'd3);
endmodule
