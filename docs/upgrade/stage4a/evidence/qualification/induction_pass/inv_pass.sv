module inv_pass(input clk, input rst_n);
  reg [2:0] count;
  initial count = 0;
  always @(posedge clk) begin
    if (!rst_n) count <= 0;
    else if (count != 7) count <= count + 1'b1;
  end
  always @(posedge clk) begin
    if (rst_n) assert(count <= 7);
  end
endmodule
