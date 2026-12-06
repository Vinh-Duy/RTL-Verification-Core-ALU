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
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_resp_ready;
  reg [0:0] PI_rst_n;
  reg [7:0] PI_req_b;
  reg [2:0] PI_req_opcode;
  reg [0:0] PI_req_valid;
  mul_transition_w8 UUT (
    .req_a(PI_req_a),
    .clk(PI_clk),
    .resp_ready(PI_resp_ready),
    .rst_n(PI_rst_n),
    .req_b(PI_req_b),
    .req_opcode(PI_req_opcode),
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
    // UUT.$auto$async2sync.\cc:107:execute$439  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$457  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$469  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$437  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$443  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$449  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$455  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$461  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$467  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$479  = 1'b1;
    UUT._witness_.anyinit_procdff_396 = 1'b1;
    UUT._witness_.anyinit_procdff_397 = 2'b00;
    UUT._witness_.anyinit_procdff_398 = 1'b1;
    UUT._witness_.anyinit_procdff_399 = 1'b1;
    UUT._witness_.anyinit_procdff_400 = 3'b010;
    UUT._witness_.anyinit_procdff_401 = 8'b11001100;
    UUT._witness_.anyinit_procdff_402 = 8'b01000100;
    UUT._witness_.anyinit_procdff_403 = 1'b1;
    UUT._witness_.anyinit_procdff_404 = 2'b00;
    UUT._witness_.anyinit_procdff_405 = 1'b0;
    UUT._witness_.anyinit_procdff_406 = 1'b0;
    UUT._witness_.anyinit_procdff_407 = 16'b0000000000000001;
    UUT.dut._witness_.anyinit_procdff_354 = 16'b0000000100000001;
    UUT.dut._witness_.anyinit_procdff_359 = 2'b10;
    UUT.dut._witness_.anyinit_procdff_364 = 8'b00000100;
    UUT.dut._witness_.anyinit_procdff_369 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_374 = 3'b001;
    UUT.dut._witness_.anyinit_procdff_379 = 9'b010000001;
    UUT.dut._witness_.anyinit_procdff_384 = 8'b10010000;
    UUT.dut._witness_.anyinit_procdff_389 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_394 = 6'b000001;

    // state 0
    PI_req_a = 8'b10000010;
    PI_resp_ready = 1'b0;
    PI_rst_n = 1'b0;
    PI_req_b = 8'b11000000;
    PI_req_opcode = 3'b010;
    PI_req_valid = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_a <= 8'b11011110;
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_b <= 8'b01001000;
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_a <= 8'b00000010;
      PI_resp_ready <= 1'b1;
      PI_rst_n <= 1'b1;
      PI_req_b <= 8'b00111000;
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_req_a <= 8'b00000000;
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b0;
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b010;
      PI_req_valid <= 1'b0;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
