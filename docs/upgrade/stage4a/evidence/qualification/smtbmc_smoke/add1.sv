module add1(input clk, input a, input b, output wire y);
  assign y = a ^ b;
  always @(posedge clk) begin
    assert(y == (a ^ b));
    cover(a == 1'b1 && b == 1'b1);
  end
endmodule
