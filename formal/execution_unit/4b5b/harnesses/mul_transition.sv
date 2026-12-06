`timescale 1ns/1ps
module mul_transition #(
    parameter int WIDTH=8
) (
    input logic clk,rst_n,req_valid,
    input logic [WIDTH-1:0] req_a,req_b,
    input logic [2:0] req_opcode,
    input logic resp_ready,
    output logic req_ready,resp_valid,
    output logic [2*WIDTH-1:0] resp_result
);
    wire [1:0] state_dbg;
    wire [WIDTH-1:0] op_a_dbg,op_b_dbg,dividend_dbg,quotient_dbg;
    wire [2:0] op_code_dbg; wire [WIDTH:0] remainder_dbg; wire [5:0] division_count_dbg;
    execution_unit #(.WIDTH(WIDTH)) dut (
      .clk(clk),.rst_n(rst_n),.req_valid(req_valid),.req_ready(req_ready),
      .req_a(req_a),.req_b(req_b),.req_opcode(req_opcode),
      .resp_valid(resp_valid),.resp_ready(resp_ready),.resp_result(resp_result),
      .state_dbg(state_dbg),.op_a_dbg(op_a_dbg),.op_b_dbg(op_b_dbg),
      .op_code_dbg(op_code_dbg),.remainder_dbg(remainder_dbg),
      .dividend_dbg(dividend_dbg),.quotient_dbg(quotient_dbg),
      .division_count_dbg(division_count_dbg));
    logic [2*WIDTH-1:0] expected_product;
    always @(posedge clk) if($initstate) assume(rst_n==0);
    always @(*) assume(req_opcode==3'd2);
    always @(posedge clk) begin
      if(!rst_n) begin assert(state_dbg==2'd0); assert(!resp_valid); end
      else if(rst_n && $past(rst_n) && $past(state_dbg)==2'd0 &&
              $past(req_valid) && $past(req_ready) && $past(req_opcode)==3'd2) begin
        expected_product = $past(req_a) * $past(req_b);
        assert(state_dbg==2'd2); assert(resp_valid);
        assert(resp_result==expected_product); assert(op_code_dbg==3'd2);
      end
      if(rst_n && $past(rst_n) && $past(state_dbg)==2'd2 && $past(resp_valid) && !$past(resp_ready)) begin
        assert(resp_valid); assert(resp_result==$past(resp_result));
      end
      cover(req_valid && req_ready && req_opcode==3'd2);
      cover(resp_valid && resp_ready);
      cover(resp_valid && !resp_ready);
    end
endmodule
