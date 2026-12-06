`ifndef VERILATOR
module testbench;
  reg [4095:0] vcdfile;
  reg clock;
`else
module testbench(input clock, output reg genclock);
  initial genclock = 1;
`endif
  reg genclock = 1;
  reg [31:0] cycle = 0;
  reg [0:0] PI_resp_ready;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_rst_n;
  reg [31:0] PI_req_b;
  reg [0:0] PI_req_valid;
  reg [2:0] PI_req_opcode;
  reg [31:0] PI_req_a;
  mul_cover UUT (
    .resp_ready(PI_resp_ready),
    .clk(PI_clk),
    .rst_n(PI_rst_n),
    .req_b(PI_req_b),
    .req_valid(PI_req_valid),
    .req_opcode(PI_req_opcode),
    .req_a(PI_req_a)
  );
`ifndef VERILATOR
  initial begin
    if ($value$plusargs("vcd=%s", vcdfile)) begin
      $dumpfile(vcdfile);
      $dumpvars(0, testbench);
    end
    #5 clock = 0;
    while (genclock) begin
      #5 clock = 0;
      #5 clock = 1;
    end
  end
`endif
  initial begin
`ifndef VERILATOR
    #1;
`endif
    // UUT.$auto$async2sync.\cc:107:execute$441  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$439  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$445  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$451  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$457  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$463  = 1'b1;
    UUT._witness_.anyinit_procdff_400 = 1'b1;
    UUT._witness_.anyinit_procdff_401 = 1'b0;
    UUT._witness_.anyinit_procdff_402 = 1'b1;
    UUT._witness_.anyinit_procdff_403 = 1'b0;
    UUT.dut._witness_.anyinit_procdff_359 = 64'b0000000000000000000000000000010000000000000100000000000000000000;
    UUT.dut._witness_.anyinit_procdff_364 = 2'b10;
    UUT.dut._witness_.anyinit_procdff_369 = 32'b00000000000000000000000000000100;
    UUT.dut._witness_.anyinit_procdff_374 = 32'b00000000000001000000000000000000;
    UUT.dut._witness_.anyinit_procdff_379 = 3'b001;
    UUT.dut._witness_.anyinit_procdff_384 = 33'b000000000000100000000000000000000;
    UUT.dut._witness_.anyinit_procdff_389 = 32'b10000010000000000000000000000000;
    UUT.dut._witness_.anyinit_procdff_394 = 32'b00001000000000000000000000000000;
    UUT.dut._witness_.anyinit_procdff_399 = 6'b000100;

    // state 0
    PI_resp_ready = 1'b0;
    PI_rst_n = 1'b0;
    PI_req_b = 32'b10000001011000000000000100010100;
    PI_req_valid = 1'b0;
    PI_req_opcode = 3'b010;
    PI_req_a = 32'b10101010000101101101001000111110;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_b <= 32'b11010101100001111010111100111001;
      PI_req_valid <= 1'b1;
      PI_req_opcode <= 3'b010;
      PI_req_a <= 32'b10011000110100010001000000000101;
    end

    // state 2
    if (cycle == 1) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_b <= 32'b01100101111011001110110001111000;
      PI_req_valid <= 1'b0;
      PI_req_opcode <= 3'b010;
      PI_req_a <= 32'b01000001111001000011010010001000;
    end

    // state 3
    if (cycle == 2) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b0;
      PI_req_b <= 32'b00000000000000000000000000000000;
      PI_req_valid <= 1'b0;
      PI_req_opcode <= 3'b010;
      PI_req_a <= 32'b00000000000000000000000000000000;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
