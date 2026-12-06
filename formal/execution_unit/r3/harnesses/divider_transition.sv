`timescale 1ns/1ps
module divider_transition #(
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
    always @(*) assume(req_opcode == 3'd3);

    always @(posedge clk) begin
        if (!rst_n) begin
            assert(state_dbg == 2'd0);
            assert(!resp_valid);
        end else if ($past(rst_n)) begin
            if ($past(state_dbg) == 2'd0 && $past(req_valid) && $past(req_ready) &&
                $past(req_opcode) == 3'd3 && $past(req_b) != '0) begin
                assert(op_a_dbg == $past(req_a));
                assert(op_b_dbg == $past(req_b));
                assert(op_code_dbg == 3'd3);
                assert(state_dbg == 2'd1);
                assert(remainder_dbg == '0);
                assert(dividend_dbg == $past(req_a));
                assert(quotient_dbg == '0);
                assert(division_count_dbg == '0);
            end

            if ($past(state_dbg) == 2'd1 && $past(op_code_dbg) == 3'd3 &&
                $past(op_b_dbg) != '0) begin
                logic [WIDTH:0] trial;
                logic [WIDTH-1:0] next_quotient;
                logic [WIDTH:0] next_remainder;
                trial = $past(remainder_dbg) << 1;
                trial[0] = $past(dividend_dbg[WIDTH-1]);

                assert(op_a_dbg == $past(op_a_dbg));
                assert(op_b_dbg == $past(op_b_dbg));
                assert(op_code_dbg == 3'd3);
                assert(division_count_dbg == $past(division_count_dbg) + 1'b1);
                assert(dividend_dbg == ($past(dividend_dbg) << 1));
                assert(division_count_dbg <= WIDTH);

                if (trial >= $past(op_b_dbg)) begin
                    next_remainder = trial - $past(op_b_dbg);
                    next_quotient = {$past(quotient_dbg[WIDTH-2:0]), 1'b1};
                end else begin
                    next_remainder = trial;
                    next_quotient = {$past(quotient_dbg[WIDTH-2:0]), 1'b0};
                end
                assert(remainder_dbg == next_remainder);
                assert(quotient_dbg == next_quotient);

                if ($past(division_count_dbg) == WIDTH-1) begin
                    assert(state_dbg == 2'd2);
                    assert(resp_valid);
                    assert(resp_result[WIDTH-1:0] == next_quotient);
                    assert(resp_result[2*WIDTH-1:WIDTH] == next_remainder);
                end else begin
                    assert(state_dbg == 2'd1);
                    assert(remainder_dbg < op_b_dbg);
                end
            end

            if ($past(state_dbg) == 2'd2 && $past(resp_valid) && $past(resp_ready))
                assert(state_dbg == 2'd0);

            if ($past(rst_n) == 1'b0)
                assert(state_dbg == 2'd0);
        end
    end
endmodule
