`timescale 1ns/1ps
module pilot(
  input clk,
  input rst_n,
  input req_valid,
  input [7:0] req_a,
  input [7:0] req_b,
  input [2:0] req_opcode,
  input resp_ready
);
  wire req_ready;
  wire resp_valid;
  wire [15:0] resp_result;

  execution_unit #(.WIDTH(8)) dut (
    .clk(clk), .rst_n(rst_n),
    .req_valid(req_valid), .req_ready(req_ready),
    .req_a(req_a), .req_b(req_b), .req_opcode(req_opcode),
    .resp_valid(resp_valid), .resp_ready(resp_ready), .resp_result(resp_result)
  );

  initial begin
    assume(!rst_n);
  end

  always @(posedge clk) begin
    if (!rst_n) begin
      assert(!resp_valid);
    end else begin
      assume(req_opcode <= 7);
      if ($past(rst_n) && $past(resp_valid && !resp_ready)) begin
        assert(resp_valid);
        assert(resp_result == $past(resp_result));
      end
    end
    cover(req_valid && req_ready);
    cover(resp_valid && resp_ready);
  end
endmodule
