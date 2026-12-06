`timescale 1ns/1ps
module active_state_r6 #(
    parameter int WIDTH=8
) (
    input logic clk, rst_n, req_valid,
    input logic [WIDTH-1:0] req_a, req_b,
    input logic [2:0] req_opcode,
    input logic resp_ready,
    output logic req_ready, resp_valid,
    output logic [2*WIDTH-1:0] resp_result
);
    wire [1:0] state_dbg;
    wire [WIDTH-1:0] op_a_dbg, op_b_dbg, dividend_dbg, quotient_dbg;
    wire [2:0] op_code_dbg;
    wire [WIDTH:0] remainder_dbg;
    wire [5:0] division_count_dbg;
    execution_unit #(.WIDTH(WIDTH)) dut (
      .clk(clk),.rst_n(rst_n),.req_valid(req_valid),.req_ready(req_ready),
      .req_a(req_a),.req_b(req_b),.req_opcode(req_opcode),
      .resp_valid(resp_valid),.resp_ready(resp_ready),.resp_result(resp_result),
      .state_dbg(state_dbg),.op_a_dbg(op_a_dbg),.op_b_dbg(op_b_dbg),
      .op_code_dbg(op_code_dbg),.remainder_dbg(remainder_dbg),
      .dividend_dbg(dividend_dbg),.quotient_dbg(quotient_dbg),
      .division_count_dbg(division_count_dbg));

    initial assume(rst_n==0);
    always @(posedge clk) begin
      if (!rst_n) begin
        assert(state_dbg==2'd0); assert(remainder_dbg==0);
      end else begin
        if (state_dbg==2'd1) begin
          assert(op_code_dbg==3'd3);
          assert(op_b_dbg!=0);
          assert(division_count_dbg<WIDTH);
          assert(remainder_dbg < zero_extended(op_b_dbg));
        end
        if ($past(rst_n) && $past(state_dbg)==2'd1) begin
          assert(op_b_dbg==$past(op_b_dbg));
          assert(op_code_dbg==$past(op_code_dbg));
        end
      end
      cover(state_dbg==2'd1 && division_count_dbg==0);
      cover(state_dbg==2'd1 && division_count_dbg>0 && division_count_dbg<WIDTH-1);
      cover(state_dbg==2'd1 && division_count_dbg==WIDTH-1);
    end
    function automatic [WIDTH:0] zero_extended(input logic [WIDTH-1:0] x);
      zero_extended='0; zero_extended[WIDTH-1:0]=x;
    endfunction
endmodule
