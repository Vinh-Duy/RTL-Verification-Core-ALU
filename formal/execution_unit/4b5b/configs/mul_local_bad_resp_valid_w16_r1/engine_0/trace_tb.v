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
  reg [0:0] PI_rst_n;
  reg [2:0] PI_req_opcode;
  reg [0:0] PI_req_valid;
  reg [15:0] PI_req_b;
  reg [0:0] PI_resp_ready;
  wire [0:0] PI_clk = clock;
  reg [15:0] PI_req_a;
  mul_transition_local UUT (
    .rst_n(PI_rst_n),
    .req_opcode(PI_req_opcode),
    .req_valid(PI_req_valid),
    .req_b(PI_req_b),
    .resp_ready(PI_resp_ready),
    .clk(PI_clk),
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
    // UUT.$auto$async2sync.\cc:107:execute$447  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$465  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$433  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$445  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$451  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$463  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$469  = 1'b1;
    UUT.accepted_q = 1'b0;
    UUT.dut._witness_.anyinit_procdff_364 = 32'b00001010010010000000000000000000;
    UUT.dut._witness_.anyinit_procdff_369 = 2'b00;
    UUT.dut._witness_.anyinit_procdff_374 = 16'b0000000000000010;
    UUT.dut._witness_.anyinit_procdff_379 = 16'b0000001001111111;
    UUT.dut._witness_.anyinit_procdff_384 = 3'b001;
    UUT.dut._witness_.anyinit_procdff_389 = 17'b00000000111000000;
    UUT.dut._witness_.anyinit_procdff_394 = 16'b0100000000000000;
    UUT.dut._witness_.anyinit_procdff_399 = 16'b0000000000011000;
    UUT.dut._witness_.anyinit_procdff_404 = 6'b010101;
    UUT.held_result_q = 32'b00000000010000000000000000100000;
    UUT.req_a_q = 16'b1100010010100000;
    UUT.req_b_q = 16'b0111000000000111;
    UUT.stalled_q = 1'b0;

    // state 0
    PI_rst_n = 1'b1;
    PI_req_opcode = 3'b010;
    PI_req_valid = 1'b1;
    PI_req_b = 16'b0010100100100000;
    PI_resp_ready = 1'b0;
    PI_req_a = 16'b0100000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b0;
      PI_req_b <= 16'b0000000100000010;
      PI_resp_ready <= 1'b1;
      PI_req_a <= 16'b0000000000000001;
    end

    // state 2
    if (cycle == 1) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b0;
      PI_req_b <= 16'b0000000000000000;
      PI_resp_ready <= 1'b0;
      PI_req_a <= 16'b0000000000000000;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
