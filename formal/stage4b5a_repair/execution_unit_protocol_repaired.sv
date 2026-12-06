`timescale 1ns/1ps
module execution_unit_protocol_repaired #(
    parameter int WIDTH = 8
) (
    input logic clk,
    input logic rst_n,
    input logic req_valid,
    input logic [WIDTH-1:0] req_a,
    input logic [WIDTH-1:0] req_b,
    input logic [2:0] req_opcode,
    input logic resp_ready
);
    wire req_ready, resp_valid;
    wire [2*WIDTH-1:0] resp_result;
    wire [1:0] state_dbg;
    wire [WIDTH-1:0] op_a_dbg, op_b_dbg, dividend_dbg, quotient_dbg;
    wire [2:0] op_code_dbg;
    wire [WIDTH:0] remainder_dbg;
    wire [5:0] division_count_dbg;

    execution_unit #(.WIDTH(WIDTH)) dut (.*,
        .state_dbg(state_dbg), .op_a_dbg(op_a_dbg), .op_b_dbg(op_b_dbg),
        .op_code_dbg(op_code_dbg), .remainder_dbg(remainder_dbg),
        .dividend_dbg(dividend_dbg), .quotient_dbg(quotient_dbg),
        .division_count_dbg(division_count_dbg));

    reg outstanding;
    reg [WIDTH-1:0] ghost_a, ghost_b;
    reg [2:0] ghost_opcode;
    reg [6:0] exec_age;
    wire acceptance = rst_n && req_valid && req_ready;
    wire transfer = rst_n && resp_valid && resp_ready;

    always @(posedge clk) begin
        if (!rst_n) begin
            outstanding <= 0; ghost_a <= 0; ghost_b <= 0;
            ghost_opcode <= 0; exec_age <= 0;
            assert(!resp_valid); assert(req_ready);
        end else begin
            if (acceptance) begin
                assert(!outstanding);
                outstanding <= 1; ghost_a <= req_a; ghost_b <= req_b;
                ghost_opcode <= req_opcode; exec_age <= 0;
            end
            if (transfer) begin
                assert(outstanding);
                outstanding <= 0; exec_age <= 0;
            end else if (outstanding) begin
                assert(exec_age < 127);
                exec_age <= exec_age + 1;
            end
            if (resp_valid) begin
                assert(outstanding);
                if (ghost_opcode == 3'd3 && ghost_b == 0)
                    assert(resp_result == 0);
            end
            if ($past(rst_n) && $past(resp_valid && !resp_ready)) begin
                assert(resp_valid);
                assert(resp_result == $past(resp_result));
            end
        end
        cover(rst_n == 0);
        cover(acceptance);
        cover(state_dbg == 2'd1);
        cover(resp_valid && resp_ready);
        cover(resp_valid && !resp_ready);
    end

    always @(*) assume(req_opcode <= 3'd7);
endmodule
