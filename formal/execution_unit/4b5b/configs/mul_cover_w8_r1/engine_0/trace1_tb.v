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
  reg [0:0] PI_req_valid;
  reg [7:0] PI_req_b;
  reg [2:0] PI_req_opcode;
  reg [0:0] PI_rst_n;
  reg [7:0] PI_req_a;
  reg [0:0] PI_resp_ready;
  wire [0:0] PI_clk = clock;
  mul_cover UUT (
    .req_valid(PI_req_valid),
    .req_b(PI_req_b),
    .req_opcode(PI_req_opcode),
    .rst_n(PI_rst_n),
    .req_a(PI_req_a),
    .resp_ready(PI_resp_ready),
    .clk(PI_clk)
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
    UUT.dut._witness_.anyinit_procdff_359 = 16'b0000000100000001;
    UUT.dut._witness_.anyinit_procdff_364 = 2'b10;
    UUT.dut._witness_.anyinit_procdff_369 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_374 = 8'b00000000;
    UUT.dut._witness_.anyinit_procdff_379 = 3'b000;
    UUT.dut._witness_.anyinit_procdff_384 = 9'b000000010;
    UUT.dut._witness_.anyinit_procdff_389 = 8'b10000001;
    UUT.dut._witness_.anyinit_procdff_394 = 8'b00000010;
    UUT.dut._witness_.anyinit_procdff_399 = 6'b000000;

    // state 0
    PI_req_valid = 1'b0;
    PI_req_b = 8'b10010110;
    PI_req_opcode = 3'b010;
    PI_rst_n = 1'b0;
    PI_req_a = 8'b10010010;
    PI_resp_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_valid <= 1'b1;
      PI_req_b <= 8'b11101111;
      PI_req_opcode <= 3'b010;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b00110001;
      PI_resp_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_valid <= 1'b0;
      PI_req_b <= 8'b11100011;
      PI_req_opcode <= 3'b010;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b11000010;
      PI_resp_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_req_valid <= 1'b0;
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b010;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b00000000;
      PI_resp_ready <= 1'b0;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
