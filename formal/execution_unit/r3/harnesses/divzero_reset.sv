`timescale 1ns/1ps
module divzero_reset #(
    parameter int WIDTH = 8
) (
    input logic clk,
    input logic rst_n,
    input logic req_valid,
    input logic [WIDTH-1:0] req_a,
    input logic [WIDTH-1:0] req_b,
    input logic [2:0] req_opcode,
    input logic resp_ready,
    output logic req_ready,
    output logic resp_valid,
    output logic [2*WIDTH-1:0] resp_result
);
    wire [1:0] state_dbg;
    wire [WIDTH-1:0] op_a_dbg, op_b_dbg, dividend_dbg, quotient_dbg;
    wire [2:0] op_code_dbg;
    wire [WIDTH:0] remainder_dbg;
    wire [5:0] division_count_dbg;

    execution_unit #(.WIDTH(WIDTH)) dut (
        .clk(clk), .rst_n(rst_n), .req_valid(req_valid), .req_ready(req_ready),
        .req_a(req_a), .req_b(req_b), .req_opcode(req_opcode),
        .resp_valid(resp_valid), .resp_ready(resp_ready), .resp_result(resp_result),
        .state_dbg(state_dbg), .op_a_dbg(op_a_dbg), .op_b_dbg(op_b_dbg),
        .op_code_dbg(op_code_dbg), .remainder_dbg(remainder_dbg),
        .dividend_dbg(dividend_dbg), .quotient_dbg(quotient_dbg),
        .division_count_dbg(division_count_dbg)
    );

    initial assume(rst_n == 1'b0);

    always @(posedge clk) begin
        if (!rst_n) begin
            assert(state_dbg == 2'd0);
            assert(!resp_valid);
            assert(remainder_dbg == '0);
            assert(quotient_dbg == '0);
            assert(division_count_dbg == '0);
        end else if ($past(rst_n)) begin
            if ($past(state_dbg) == 2'd0 && $past(req_valid) && $past(req_ready) &&
                $past(req_opcode) == 3'd3 && $past(req_b) == '0) begin
                assert(state_dbg == 2'd2);
                assert(resp_valid);
                assert(resp_result == '0);
                assert(op_b_dbg == '0);
            end
            if ($past(rst_n) == 1'b0)
                assert(state_dbg == 2'd0);
        end

        cover(rst_n && state_dbg == 2'd1 && division_count_dbg == 0);
        cover(rst_n && state_dbg == 2'd1 && division_count_dbg > 0);
        cover(rst_n && state_dbg == 2'd2);
    end
endmodule
