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
  reg [0:0] PI_resp_ready;
  reg [15:0] PI_req_a;
  reg [2:0] PI_req_opcode;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_req_valid;
  reg [0:0] PI_rst_n;
  mul_transition UUT (
    .req_b(PI_req_b),
    .resp_ready(PI_resp_ready),
    .req_a(PI_req_a),
    .req_opcode(PI_req_opcode),
    .clk(PI_clk),
    .req_valid(PI_req_valid),
    .rst_n(PI_rst_n)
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
    // UUT.$auto$async2sync.\cc:107:execute$553  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$559  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$589  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$551  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$557  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$563  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$575  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$581  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$587  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$593  = 1'b1;
    UUT._witness_.anyinit_procdff_510 = 1'b1;
    UUT._witness_.anyinit_procdff_511 = 2'b00;
    UUT._witness_.anyinit_procdff_512 = 1'b0;
    UUT._witness_.anyinit_procdff_513 = 1'b1;
    UUT._witness_.anyinit_procdff_514 = 3'b010;
    UUT._witness_.anyinit_procdff_515 = 16'b1011111010100011;
    UUT._witness_.anyinit_procdff_516 = 16'b0010001110000000;
    UUT._witness_.anyinit_procdff_517 = 1'b1;
    UUT._witness_.anyinit_procdff_518 = 2'b00;
    UUT._witness_.anyinit_procdff_519 = 1'b0;
    UUT._witness_.anyinit_procdff_520 = 1'b0;
    UUT._witness_.anyinit_procdff_521 = 32'b00000000000000000000000000000001;
    UUT.dut._witness_.anyinit_procdff_468 = 32'b00000001000000000000000000000001;
    UUT.dut._witness_.anyinit_procdff_473 = 2'b00;
    UUT.dut._witness_.anyinit_procdff_478 = 16'b0000000000100000;
    UUT.dut._witness_.anyinit_procdff_483 = 16'b0000010000000000;
    UUT.dut._witness_.anyinit_procdff_488 = 3'b001;
    UUT.dut._witness_.anyinit_procdff_493 = 17'b01000001000000000;
    UUT.dut._witness_.anyinit_procdff_498 = 16'b1000000000001000;
    UUT.dut._witness_.anyinit_procdff_503 = 16'b0000000000001000;
    UUT.dut._witness_.anyinit_procdff_508 = 6'b000000;

    // state 0
    PI_req_b = 16'b0000000000000001;
    PI_resp_ready = 1'b0;
    PI_req_a = 16'b0000000000000001;
    PI_req_opcode = 3'b010;
    PI_req_valid = 1'b0;
    PI_rst_n = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_b <= 16'b0100001101111101;
      PI_resp_ready <= 1'b0;
      PI_req_a <= 16'b1100010101000000;
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b1;
      PI_rst_n <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_b <= 16'b0100001101111101;
      PI_resp_ready <= 1'b1;
      PI_req_a <= 16'b0000000000000000;
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b0;
      PI_rst_n <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      PI_req_b <= 16'b0000000000000000;
      PI_resp_ready <= 1'b0;
      PI_req_a <= 16'b0000000000000000;
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b0;
      PI_rst_n <= 1'b0;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
