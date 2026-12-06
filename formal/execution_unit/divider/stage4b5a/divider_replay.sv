`timescale 1ns/1ps
module divider_replay;
  parameter WIDTH = 8;
  reg clk=0, rst_n=1;
  always #5 clk=~clk;
  reg req_valid=0, resp_ready=1;
  reg [WIDTH-1:0] req_a=0, req_b=0;
  reg [2:0] req_opcode=0;
  wire req_ready, resp_valid;
  wire [2*WIDTH-1:0] resp_result;

  execution_unit #(.WIDTH(WIDTH)) dut(.*);

  task request(input [WIDTH-1:0] n, input [WIDTH-1:0] d);
    integer cycles;
    begin
      cycles=0;
      @(posedge clk); req_a=n; req_b=d; req_opcode=3'd3; req_valid=1;
      @(posedge clk); req_valid=0;
      while (!resp_valid && cycles < 100) begin
        @(posedge clk); cycles=cycles+1;
      end
      if (!resp_valid) begin
        $display("STAGE4B5A_REPLAY_TIMEOUT width=%0d state=%0d count=%0d", WIDTH, dut.state, dut.division_count);
        $fatal(1, "divider response timeout");
      end
    end
  endtask

  integer i;
  integer failures;
  initial begin
    failures=0;
    rst_n=0; #1 rst_n=1;
    request({WIDTH{1'b0}} | 8'd13, {WIDTH{1'b0}} | 8'd3);
    if (resp_result[WIDTH-1:0] != 13/3 || resp_result[2*WIDTH-1:WIDTH] != 13%3) failures=failures+1;
    request({WIDTH{1'b0}} | 8'd7, {WIDTH{1'b0}} | 8'd16);
    if (resp_result[WIDTH-1:0] != 0 || resp_result[2*WIDTH-1:WIDTH] != 7) failures=failures+1;
    request({WIDTH{1'b0}} | 8'd255, {WIDTH{1'b0}} | 8'd1);
    if (resp_result[WIDTH-1:0] != 255 || resp_result[2*WIDTH-1:WIDTH] != 0) failures=failures+1;
    $display("STAGE4B5A_REPLAY width=%0d failures=%0d", WIDTH, failures);
    if (failures != 0) $fatal(1, "divider replay mismatch");
    $finish;
  end
endmodule
