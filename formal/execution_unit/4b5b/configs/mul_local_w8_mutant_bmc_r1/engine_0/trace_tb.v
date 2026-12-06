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
  reg [7:0] PI_req_b;
  reg [2:0] PI_req_opcode;
  reg [7:0] PI_req_a;
  reg [0:0] PI_req_valid;
  reg [0:0] PI_resp_ready;
  reg [0:0] PI_rst_n;
  mul_transition_local UUT (
    .clk(PI_clk),
    .req_b(PI_req_b),
    .req_opcode(PI_req_opcode),
    .req_a(PI_req_a),
    .req_valid(PI_req_valid),
    .resp_ready(PI_resp_ready),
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
    // UUT.$auto$async2sync.\cc:107:execute$414  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$412  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$418  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$424  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$430  = 1'b1;
    UUT.accepted_q = 1'b0;
    UUT.dut._witness_.anyinit_procdff_345 = 16'b0100000000000010;
    UUT.dut._witness_.anyinit_procdff_350 = 2'b00;
    UUT.dut._witness_.anyinit_procdff_355 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_360 = 8'b11000000;
    UUT.dut._witness_.anyinit_procdff_365 = 3'b010;
    UUT.dut._witness_.anyinit_procdff_370 = 9'b000000000;
    UUT.dut._witness_.anyinit_procdff_375 = 8'b00110000;
    UUT.dut._witness_.anyinit_procdff_380 = 8'b00011100;
    UUT.dut._witness_.anyinit_procdff_385 = 6'b000110;
    UUT.req_a_q = 8'b00110000;
    UUT.req_b_q = 8'b00011011;

    // state 0
    PI_req_b = 8'b10100000;
    PI_req_opcode = 3'b010;
    PI_req_a = 8'b11001000;
    PI_req_valid = 1'b1;
    PI_resp_ready = 1'b0;
    PI_rst_n = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_b <= 8'b00010001;
      PI_req_opcode <= 3'b010;
      PI_req_a <= 8'b00000011;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b010;
      PI_req_a <= 8'b00000000;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
