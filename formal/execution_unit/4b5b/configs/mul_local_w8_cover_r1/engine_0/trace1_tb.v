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
  reg [2:0] PI_req_opcode;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_req_valid;
  reg [7:0] PI_req_b;
  reg [7:0] PI_req_a;
  reg [0:0] PI_rst_n;
  reg [0:0] PI_resp_ready;
  mul_transition_local UUT (
    .req_opcode(PI_req_opcode),
    .clk(PI_clk),
    .req_valid(PI_req_valid),
    .req_b(PI_req_b),
    .req_a(PI_req_a),
    .rst_n(PI_rst_n),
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
    // UUT.$auto$async2sync.\cc:107:execute$418  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$436  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$422  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$440  = 1'b1;
    UUT.accepted_q = 1'b0;
    UUT.dut._witness_.anyinit_procdff_329 = 16'b0000000100000000;
    UUT.dut._witness_.anyinit_procdff_334 = 2'b00;
    UUT.dut._witness_.anyinit_procdff_339 = 8'b00100000;
    UUT.dut._witness_.anyinit_procdff_344 = 8'b10101111;
    UUT.dut._witness_.anyinit_procdff_349 = 3'b000;
    UUT.dut._witness_.anyinit_procdff_354 = 9'b010000000;
    UUT.dut._witness_.anyinit_procdff_359 = 8'b00000100;
    UUT.dut._witness_.anyinit_procdff_364 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_369 = 6'b000111;

    // state 0
    PI_req_opcode = 3'b010;
    PI_req_valid = 1'b1;
    PI_req_b = 8'b10111111;
    PI_req_a = 8'b01001001;
    PI_rst_n = 1'b1;
    PI_resp_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b0;
      PI_req_b <= 8'b01000011;
      PI_req_a <= 8'b11000111;
      PI_rst_n <= 1'b1;
      PI_resp_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b0;
      PI_req_b <= 8'b00000000;
      PI_req_a <= 8'b00000000;
      PI_rst_n <= 1'b1;
      PI_resp_ready <= 1'b0;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
