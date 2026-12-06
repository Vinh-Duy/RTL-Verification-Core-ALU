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
  reg [2:0] PI_req_opcode;
  reg [0:0] PI_resp_ready;
  reg [0:0] PI_rst_n;
  wire [0:0] PI_clk = clock;
  reg [31:0] PI_req_b;
  reg [31:0] PI_req_a;
  mul_transition_local UUT (
    .req_valid(PI_req_valid),
    .req_opcode(PI_req_opcode),
    .resp_ready(PI_resp_ready),
    .rst_n(PI_rst_n),
    .clk(PI_clk),
    .req_b(PI_req_b),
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
    // UUT.$auto$async2sync.\cc:107:execute$418  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$436  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$422  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$440  = 1'b1;
    UUT.accepted_q = 1'b0;
    UUT.dut._witness_.anyinit_procdff_329 = 64'b0000000100000000000000000000001001000000000000000000000000000000;
    UUT.dut._witness_.anyinit_procdff_334 = 2'b00;
    UUT.dut._witness_.anyinit_procdff_339 = 32'b00000000000000000000000001000000;
    UUT.dut._witness_.anyinit_procdff_344 = 32'b00111110111001000010011000000110;
    UUT.dut._witness_.anyinit_procdff_349 = 3'b010;
    UUT.dut._witness_.anyinit_procdff_354 = 33'b000000000100000000000000000000001;
    UUT.dut._witness_.anyinit_procdff_359 = 32'b00000000000000000000000000000001;
    UUT.dut._witness_.anyinit_procdff_364 = 32'b00000000000000000000000000000001;
    UUT.dut._witness_.anyinit_procdff_369 = 6'b000001;

    // state 0
    PI_req_valid = 1'b1;
    PI_req_opcode = 3'b010;
    PI_resp_ready = 1'b0;
    PI_rst_n = 1'b1;
    PI_req_b = 32'b00000000001100000100101001010011;
    PI_req_a = 32'b01000000000000000000000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_valid <= 1'b0;
      PI_req_opcode <= 3'b010;
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_b <= 32'b00000001100000000000000100001100;
      PI_req_a <= 32'b01010000000100000001000000100011;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_valid <= 1'b0;
      PI_req_opcode <= 3'b010;
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_b <= 32'b00000000000000000000000000000000;
      PI_req_a <= 32'b00000000000000000000000000000000;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
