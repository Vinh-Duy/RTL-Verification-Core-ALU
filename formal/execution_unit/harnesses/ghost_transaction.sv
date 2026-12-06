`timescale 1ns/1ps
module ghost_transaction #(
  parameter int WIDTH=8
)(
  input logic clk,
  input logic rst_n,
  input logic req_valid,
  input logic req_ready,
  input logic [WIDTH-1:0] req_a,
  input logic [WIDTH-1:0] req_b,
  input logic [2:0] req_opcode,
  input logic resp_valid,
  input logic resp_ready,
  input logic [2*WIDTH-1:0] resp_result
);
  logic outstanding;
  logic [WIDTH-1:0] ghost_a;
  logic [WIDTH-1:0] ghost_b;
  logic [2:0] ghost_opcode;

  wire acceptance = req_valid && req_ready && rst_n;
  wire transfer = resp_valid && resp_ready && rst_n;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      outstanding <= 0;
      ghost_a <= '0;
      ghost_b <= '0;
      ghost_opcode <= '0;
    end else begin
      if (transfer) begin
        assert(outstanding);
        outstanding <= 0;
      end else if (acceptance) begin
        outstanding <= 1;
        ghost_a <= req_a;
        ghost_b <= req_b;
        ghost_opcode <= req_opcode;
      end
    end
  end

  always @(posedge clk) begin
    if (!rst_n)
      assert(!resp_valid);
    if (rst_n) begin
      if (resp_valid)
        assert(outstanding);
      if ($past(rst_n) && $past(resp_valid && !resp_ready)) begin
        assert(resp_valid);
        assert(resp_result == $past(resp_result));
      end
    end
  end
endmodule
