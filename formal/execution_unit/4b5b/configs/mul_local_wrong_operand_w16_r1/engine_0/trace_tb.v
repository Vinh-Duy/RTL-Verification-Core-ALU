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
  reg [15:0] PI_req_a;
  reg [0:0] PI_rst_n;
  reg [15:0] PI_req_b;
  reg [0:0] PI_req_valid;
  reg [0:0] PI_resp_ready;
  reg [2:0] PI_req_opcode;
  mul_transition_local UUT (
    .clk(PI_clk),
    .req_a(PI_req_a),
    .rst_n(PI_rst_n),
    .req_b(PI_req_b),
    .req_valid(PI_req_valid),
    .resp_ready(PI_resp_ready),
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
    // UUT.$auto$async2sync.\cc:107:execute$447  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$465  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$433  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$445  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$451  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$463  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$469  = 1'b1;
    UUT.accepted_q = 1'b0;
    UUT.dut._witness_.anyinit_procdff_364 = 32'b00000000000000000000000100000000;
    UUT.dut._witness_.anyinit_procdff_369 = 2'b00;
    UUT.dut._witness_.anyinit_procdff_374 = 16'b0000000000000010;
    UUT.dut._witness_.anyinit_procdff_379 = 16'b0101111111111010;
    UUT.dut._witness_.anyinit_procdff_384 = 3'b000;
    UUT.dut._witness_.anyinit_procdff_389 = 17'b01011000000000000;
    UUT.dut._witness_.anyinit_procdff_394 = 16'b1000000000000000;
    UUT.dut._witness_.anyinit_procdff_399 = 16'b0000000000000000;
    UUT.dut._witness_.anyinit_procdff_404 = 6'b001111;
    UUT.held_result_q = 32'b00000000000000000000000000000000;
    UUT.req_a_q = 16'b0000000000000001;
    UUT.req_b_q = 16'b0000000000001000;
    UUT.stalled_q = 1'b0;

    // state 0
    PI_req_a = 16'b0000000010000000;
    PI_rst_n = 1'b1;
    PI_req_b = 16'b0001000000000001;
    PI_req_valid = 1'b1;
    PI_resp_ready = 1'b0;
    PI_req_opcode = 3'b010;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_a <= 16'b0100001000000000;
      PI_rst_n <= 1'b1;
      PI_req_b <= 16'b0000000000000000;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_opcode <= 3'b010;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_a <= 16'b0000000000000000;
      PI_rst_n <= 1'b1;
      PI_req_b <= 16'b0000000000000000;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_opcode <= 3'b010;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
