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
  reg [2:0] PI_req_opcode;
  reg [0:0] PI_req_valid;
  reg [15:0] PI_req_a;
  reg [0:0] PI_rst_n;
  reg [15:0] PI_req_b;
  wire [0:0] PI_clk = clock;
  mul_transition_local UUT (
    .resp_ready(PI_resp_ready),
    .req_opcode(PI_req_opcode),
    .req_valid(PI_req_valid),
    .req_a(PI_req_a),
    .rst_n(PI_rst_n),
    .req_b(PI_req_b),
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
    // UUT.$auto$async2sync.\cc:107:execute$446  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$464  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$432  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$444  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$450  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$462  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$468  = 1'b1;
    UUT.accepted_q = 1'b0;
    UUT.dut._witness_.anyinit_procdff_363 = 32'b01000000000000000000000000111011;
    UUT.dut._witness_.anyinit_procdff_368 = 2'b00;
    UUT.dut._witness_.anyinit_procdff_373 = 16'b0000000000000001;
    UUT.dut._witness_.anyinit_procdff_378 = 16'b0110110000000110;
    UUT.dut._witness_.anyinit_procdff_383 = 3'b001;
    UUT.dut._witness_.anyinit_procdff_388 = 17'b00000000000000010;
    UUT.dut._witness_.anyinit_procdff_393 = 16'b0000010000000000;
    UUT.dut._witness_.anyinit_procdff_398 = 16'b0000000010000000;
    UUT.dut._witness_.anyinit_procdff_403 = 6'b001111;
    UUT.held_result_q = 32'b00000000000000000000000000000000;
    UUT.req_a_q = 16'b1001010000100001;
    UUT.req_b_q = 16'b1000110100101000;
    UUT.stalled_q = 1'b0;

    // state 0
    PI_resp_ready = 1'b0;
    PI_req_opcode = 3'b010;
    PI_req_valid = 1'b1;
    PI_req_a = 16'b1010110101101001;
    PI_rst_n = 1'b1;
    PI_req_b = 16'b0000000000000011;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_resp_ready <= 1'b1;
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b0;
      PI_req_a <= 16'b0000000000000000;
      PI_rst_n <= 1'b1;
      PI_req_b <= 16'b0000000000000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_resp_ready <= 1'b0;
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b0;
      PI_req_a <= 16'b0000000000000000;
      PI_rst_n <= 1'b1;
      PI_req_b <= 16'b0000000000000000;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
