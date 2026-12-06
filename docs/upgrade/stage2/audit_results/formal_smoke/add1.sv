module add1(input clk, input [3:0] a, output reg [3:0] y);
reg [3:0] prev;
always @(posedge clk) begin
  y <= a + 1'b1;
  prev <= y;
  assert(y == prev + 1'b1);
end
endmodule
