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
  reg [0:0] PI_rst_n;
  reg [0:0] PI_req_valid;
  reg [2:0] PI_req_opcode;
  reg [7:0] PI_req_b;
  reg [7:0] PI_req_a;
  reg [0:0] PI_resp_ready;
  quotient_transition UUT (
    .clk(PI_clk),
    .rst_n(PI_rst_n),
    .req_valid(PI_req_valid),
    .req_opcode(PI_req_opcode),
    .req_b(PI_req_b),
    .req_a(PI_req_a),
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
    // UUT.$auto$async2sync.\cc:107:execute$385  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$389  = 1'b1;
    UUT._witness_.anyinit_procdff_350 = 1'b1;
    UUT._witness_.anyinit_procdff_351 = 2'b00;
    UUT._witness_.anyinit_procdff_352 = 3'b000;
    UUT._witness_.anyinit_procdff_353 = 8'b00000000;
    UUT._witness_.anyinit_procdff_356 = 8'b00000000;
    UUT._witness_.anyinit_procdff_357 = 1'b0;
    UUT._witness_.anyinit_procdff_358 = 8'b00000000;
    UUT._witness_.anyinit_procdff_359 = 7'b0000000;
    UUT._witness_.anyinit_procdff_360 = 7'b0000000;
    UUT.dut._witness_.anyinit_procdff_309 = 16'b0000000100000001;
    UUT.dut._witness_.anyinit_procdff_314 = 2'b10;
    UUT.dut._witness_.anyinit_procdff_319 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_324 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_329 = 3'b001;
    UUT.dut._witness_.anyinit_procdff_334 = 9'b010000001;
    UUT.dut._witness_.anyinit_procdff_339 = 8'b10000001;
    UUT.dut._witness_.anyinit_procdff_344 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_349 = 6'b000001;

    // state 0
    PI_rst_n = 1'b0;
    PI_req_valid = 1'b1;
    PI_req_opcode = 3'b011;
    PI_req_b = 8'b00000001;
    PI_req_a = 8'b00000001;
    PI_resp_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rst_n <= 1'b1;
      PI_req_valid <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_b <= 8'b00000001;
      PI_req_a <= 8'b11000000;
      PI_resp_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_rst_n <= 1'b1;
      PI_req_valid <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_b <= 8'b00000001;
      PI_req_a <= 8'b11000000;
      PI_resp_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_rst_n <= 1'b1;
      PI_req_valid <= 1'b0;
      PI_req_opcode <= 3'b011;
      PI_req_b <= 8'b00000000;
      PI_req_a <= 8'b00000001;
      PI_resp_ready <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_rst_n <= 1'b0;
      PI_req_valid <= 1'b0;
      PI_req_opcode <= 3'b011;
      PI_req_b <= 8'b00000000;
      PI_req_a <= 8'b00000000;
      PI_resp_ready <= 1'b0;
    end

    genclock <= cycle < 4;
    cycle <= cycle + 1;
  end
endmodule
