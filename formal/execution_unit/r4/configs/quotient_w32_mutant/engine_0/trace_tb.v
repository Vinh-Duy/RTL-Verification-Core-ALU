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
  wire [0:0] PI_clk = clock;
  reg [31:0] PI_req_a;
  reg [0:0] PI_req_valid;
  reg [0:0] PI_resp_ready;
  reg [31:0] PI_req_b;
  reg [0:0] PI_rst_n;
  reg [2:0] PI_req_opcode;
  quotient_transition_r4 UUT (
    .clk(PI_clk),
    .req_a(PI_req_a),
    .req_valid(PI_req_valid),
    .resp_ready(PI_resp_ready),
    .req_b(PI_req_b),
    .rst_n(PI_rst_n),
    .req_opcode(PI_req_opcode)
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
    // UUT.$auto$async2sync.\cc:107:execute$426  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$430  = 1'b1;
    UUT._witness_.anyinit_procdff_393 = 1'b1;
    UUT._witness_.anyinit_procdff_394 = 2'b00;
    UUT._witness_.anyinit_procdff_395 = 3'b000;
    UUT._witness_.anyinit_procdff_396 = 32'b00000000000000000000000000000000;
    UUT._witness_.anyinit_procdff_397 = 32'b00000000000000000000000000000000;
    UUT._witness_.anyinit_procdff_398 = 1'b0;
    UUT._witness_.anyinit_procdff_399 = 32'b00000000000000000000000000000000;
    UUT._witness_.anyinit_procdff_400 = 31'b0000000000000000000000000000000;
    UUT._witness_.anyinit_procdff_401 = 31'b0000000000000000000000000000000;
    UUT.dut._witness_.anyinit_procdff_350 = 64'b0000000000000000000000000000000100000000000000000000000000000001;
    UUT.dut._witness_.anyinit_procdff_355 = 2'b10;
    UUT.dut._witness_.anyinit_procdff_360 = 32'b00000000000000000000001000000000;
    UUT.dut._witness_.anyinit_procdff_365 = 32'b00000000000000000000000000000010;
    UUT.dut._witness_.anyinit_procdff_370 = 3'b001;
    UUT.dut._witness_.anyinit_procdff_375 = 33'b010000000000000000000000000000001;
    UUT.dut._witness_.anyinit_procdff_380 = 32'b10000000000000000000000000000010;
    UUT.dut._witness_.anyinit_procdff_385 = 32'b00000000000000100000000000000000;
    UUT.dut._witness_.anyinit_procdff_390 = 6'b000001;

    // state 0
    PI_req_a = 32'b00000000000000000000000000000001;
    PI_req_valid = 1'b1;
    PI_resp_ready = 1'b0;
    PI_req_b = 32'b00000000000000000000000000000001;
    PI_rst_n = 1'b0;
    PI_req_opcode = 3'b011;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_a <= 32'b11000000000000000000000000000000;
      PI_req_valid <= 1'b1;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 32'b00000000000000000000000000000001;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_a <= 32'b00000000000000000000000000000000;
      PI_req_valid <= 1'b1;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 32'b00000000000000000000000000000001;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
    end

    // state 3
    if (cycle == 2) begin
      PI_req_a <= 32'b00000000000000010000000000000000;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 32'b00000000000000000000000000000000;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
    end

    // state 4
    if (cycle == 3) begin
      PI_req_a <= 32'b00000000000000000000000000000000;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 32'b00000000000000000000000000000000;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
    end

    genclock <= cycle < 4;
    cycle <= cycle + 1;
  end
endmodule
