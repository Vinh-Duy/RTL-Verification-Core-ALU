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
  reg [15:0] PI_req_a;
  reg [0:0] PI_req_valid;
  wire [0:0] PI_clk = clock;
  reg [15:0] PI_req_b;
  reg [0:0] PI_rst_n;
  reg [2:0] PI_req_opcode;
  mul_transition_local UUT (
    .resp_ready(PI_resp_ready),
    .req_a(PI_req_a),
    .req_valid(PI_req_valid),
    .clk(PI_clk),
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
    // UUT.$auto$async2sync.\cc:107:execute$452  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$470  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$438  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$450  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$456  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$468  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$474  = 1'b1;
    UUT.accepted_q = 1'b0;
    UUT.dut._witness_.anyinit_procdff_367 = 32'b00010000000000000000000010000000;
    UUT.dut._witness_.anyinit_procdff_372 = 2'b00;
    UUT.dut._witness_.anyinit_procdff_377 = 16'b0000010000000000;
    UUT.dut._witness_.anyinit_procdff_382 = 16'b1111111111111111;
    UUT.dut._witness_.anyinit_procdff_387 = 3'b000;
    UUT.dut._witness_.anyinit_procdff_392 = 17'b01000000000000000;
    UUT.dut._witness_.anyinit_procdff_397 = 16'b0000100000000000;
    UUT.dut._witness_.anyinit_procdff_402 = 16'b0000000000010000;
    UUT.dut._witness_.anyinit_procdff_407 = 6'b001111;
    UUT.held_result_q = 32'b00000000000000000000000000000000;
    UUT.req_a_q = 16'b0000000000000000;
    UUT.req_b_q = 16'b0000000000000000;
    UUT.stalled_q = 1'b0;

    // state 0
    PI_resp_ready = 1'b0;
    PI_req_a = 16'b0000100000000000;
    PI_req_valid = 1'b1;
    PI_req_b = 16'b0000100000100000;
    PI_rst_n = 1'b1;
    PI_req_opcode = 3'b010;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_resp_ready <= 1'b1;
      PI_req_a <= 16'b0000000000000000;
      PI_req_valid <= 1'b0;
      PI_req_b <= 16'b0000000000000000;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b010;
    end

    // state 2
    if (cycle == 1) begin
      PI_resp_ready <= 1'b0;
      PI_req_a <= 16'b0000000000000000;
      PI_req_valid <= 1'b0;
      PI_req_b <= 16'b0000000000000000;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b010;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
