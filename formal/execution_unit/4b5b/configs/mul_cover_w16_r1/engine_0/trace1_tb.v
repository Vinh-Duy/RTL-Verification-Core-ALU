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
  reg [15:0] PI_req_b;
  reg [15:0] PI_req_a;
  reg [0:0] PI_req_valid;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_rst_n;
  reg [2:0] PI_req_opcode;
  reg [0:0] PI_resp_ready;
  mul_cover UUT (
    .req_b(PI_req_b),
    .req_a(PI_req_a),
    .req_valid(PI_req_valid),
    .clk(PI_clk),
    .rst_n(PI_rst_n),
    .req_opcode(PI_req_opcode),
    .resp_ready(PI_resp_ready)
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
    UUT.dut._witness_.anyinit_procdff_359 = 32'b00010000000000000000000000100000;
    UUT.dut._witness_.anyinit_procdff_364 = 2'b10;
    UUT.dut._witness_.anyinit_procdff_369 = 16'b0000000000001000;
    UUT.dut._witness_.anyinit_procdff_374 = 16'b0000000001000000;
    UUT.dut._witness_.anyinit_procdff_379 = 3'b010;
    UUT.dut._witness_.anyinit_procdff_384 = 17'b01000000000000100;
    UUT.dut._witness_.anyinit_procdff_389 = 16'b1000000000001000;
    UUT.dut._witness_.anyinit_procdff_394 = 16'b0000000000000010;
    UUT.dut._witness_.anyinit_procdff_399 = 6'b000000;

    // state 0
    PI_req_b = 16'b0100001100001100;
    PI_req_a = 16'b1011111011101110;
    PI_req_valid = 1'b0;
    PI_rst_n = 1'b0;
    PI_req_opcode = 3'b010;
    PI_resp_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_b <= 16'b0000011111100110;
      PI_req_a <= 16'b0111001000001010;
      PI_req_valid <= 1'b1;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b010;
      PI_resp_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_b <= 16'b0111000000000011;
      PI_req_a <= 16'b0011000000000001;
      PI_req_valid <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b010;
      PI_resp_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_req_b <= 16'b0000000000000000;
      PI_req_a <= 16'b0000000000000000;
      PI_req_valid <= 1'b0;
      PI_rst_n <= 1'b0;
      PI_req_opcode <= 3'b010;
      PI_resp_ready <= 1'b0;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
