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
  reg [7:0] PI_req_a;
  reg [2:0] PI_req_opcode;
  reg [0:0] PI_resp_ready;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_rst_n;
  reg [7:0] PI_req_b;
  reg [0:0] PI_req_valid;
  mul_transition UUT (
    .req_a(PI_req_a),
    .req_opcode(PI_req_opcode),
    .resp_ready(PI_resp_ready),
    .clk(PI_clk),
    .rst_n(PI_rst_n),
    .req_b(PI_req_b),
    .req_valid(PI_req_valid)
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
    UUT._witness_.anyinit_procdff_512 = 1'b1;
    UUT._witness_.anyinit_procdff_513 = 1'b1;
    UUT._witness_.anyinit_procdff_514 = 3'b010;
    UUT._witness_.anyinit_procdff_515 = 8'b10011111;
    UUT._witness_.anyinit_procdff_516 = 8'b01011001;
    UUT._witness_.anyinit_procdff_517 = 1'b1;
    UUT._witness_.anyinit_procdff_518 = 2'b00;
    UUT._witness_.anyinit_procdff_519 = 1'b0;
    UUT._witness_.anyinit_procdff_520 = 1'b0;
    UUT._witness_.anyinit_procdff_521 = 16'b0000000000000001;
    UUT.dut._witness_.anyinit_procdff_468 = 16'b0000000100000010;
    UUT.dut._witness_.anyinit_procdff_473 = 2'b10;
    UUT.dut._witness_.anyinit_procdff_478 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_483 = 8'b00000100;
    UUT.dut._witness_.anyinit_procdff_488 = 3'b001;
    UUT.dut._witness_.anyinit_procdff_493 = 9'b010100000;
    UUT.dut._witness_.anyinit_procdff_498 = 8'b10001000;
    UUT.dut._witness_.anyinit_procdff_503 = 8'b00000100;
    UUT.dut._witness_.anyinit_procdff_508 = 6'b000001;

    // state 0
    PI_req_a = 8'b00010001;
    PI_req_opcode = 3'b010;
    PI_resp_ready = 1'b0;
    PI_rst_n = 1'b0;
    PI_req_b = 8'b00000001;
    PI_req_valid = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_a <= 8'b01000100;
      PI_req_opcode <= 3'b010;
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_b <= 8'b11001100;
      PI_req_valid <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_a <= 8'b00000000;
      PI_req_opcode <= 3'b010;
      PI_resp_ready <= 1'b1;
      PI_rst_n <= 1'b1;
      PI_req_b <= 8'b00000000;
      PI_req_valid <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      PI_req_a <= 8'b00000000;
      PI_req_opcode <= 3'b010;
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b0;
      PI_req_b <= 8'b00000000;
      PI_req_valid <= 1'b0;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
