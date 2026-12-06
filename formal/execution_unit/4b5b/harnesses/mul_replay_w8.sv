`timescale 1ns/1ps
module mul_replay_w8;
  reg clk=0; always #5 clk=~clk;
  reg rst_n=0,req_valid=0,resp_ready=0;
  reg [7:0] req_a=0,req_b=0;
  reg [2:0] req_opcode=0;
  wire req_ready,resp_valid; wire [15:0] resp_result;
  wire [1:0] state_dbg;
  execution_unit #(.WIDTH(8)) dut (
    .clk(clk),.rst_n(rst_n),.req_valid(req_valid),.req_ready(req_ready),
    .req_a(req_a),.req_b(req_b),.req_opcode(req_opcode),
    .resp_valid(resp_valid),.resp_ready(resp_ready),.resp_result(resp_result),
    .state_dbg(state_dbg),.op_a_dbg(),.op_b_dbg(),.op_code_dbg(),
    .remainder_dbg(),.dividend_dbg(),.quotient_dbg(),.division_count_dbg());
  initial begin
    repeat(2) @(negedge clk); rst_n=1;
    req_valid=1; req_a=8'd222; req_b=8'd72; req_opcode=3'd2;
    @(negedge clk); req_valid=0;
    @(posedge clk); #1;
    $display("req_a=%0d req_b=%0d expected=%0d actual=%0d state=%0d",req_a,req_b,222*72,resp_result,state_dbg);
    $finish;
  end
endmodule
