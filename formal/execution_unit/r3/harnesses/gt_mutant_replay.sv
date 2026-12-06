`timescale 1ns/1ps
module gt_mutant_replay;
    parameter WIDTH = 8;
    reg clk=0; always #5 clk=~clk;
    reg rst_n=0, req_valid=0, resp_ready=0;
    reg [WIDTH-1:0] req_a=0, req_b=0;
    reg [2:0] req_opcode=0;
    wire req_ready, resp_valid;
    wire [2*WIDTH-1:0] resp_result;
    wire [1:0] state_dbg;
    wire [WIDTH-1:0] dividend_dbg, quotient_dbg;
    wire [WIDTH:0] remainder_dbg;
    wire [5:0] division_count_dbg;
    execution_unit #(.WIDTH(WIDTH)) dut (
      .clk(clk),.rst_n(rst_n),.req_valid(req_valid),.req_ready(req_ready),
      .req_a(req_a),.req_b(req_b),.req_opcode(req_opcode),
      .resp_valid(resp_valid),.resp_ready(resp_ready),.resp_result(resp_result),
      .state_dbg(state_dbg),.op_a_dbg(),.op_b_dbg(),.op_code_dbg(),
      .remainder_dbg(remainder_dbg),.dividend_dbg(dividend_dbg),
      .quotient_dbg(quotient_dbg),.division_count_dbg(division_count_dbg));
    integer i;
    initial begin
      repeat(2) @(negedge clk); rst_n=1;
      req_valid=1; req_a=(1 << (WIDTH-1)); req_b=1; req_opcode=3'd3;
      @(negedge clk); req_valid=0;
      for(i=0;i<WIDTH;i=i+1) begin @(posedge clk); #1; end
      $display("WIDTH=%0d quotient=%0d remainder=%0d result=%0h",WIDTH,quotient_dbg,remainder_dbg,resp_result);
      $finish;
    end
endmodule
