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
  reg [7:0] PI_req_b;
  wire [0:0] PI_clk = clock;
  reg [7:0] PI_req_a;
  reg [0:0] PI_req_valid;
  reg [0:0] PI_rst_n;
  reg [2:0] PI_req_opcode;
  reg [0:0] PI_resp_ready;
  quotient_transition_w8 UUT (
    .req_b(PI_req_b),
    .clk(PI_clk),
    .req_a(PI_req_a),
    .req_valid(PI_req_valid),
    .rst_n(PI_rst_n),
    .req_opcode(PI_req_opcode),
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
    // UUT.$auto$async2sync.\cc:107:execute$441  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$453  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$445  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$457  = 1'b1;
    UUT._witness_.anyinit_procdff_406 = 1'b1;
    UUT._witness_.anyinit_procdff_407 = 2'b00;
    UUT._witness_.anyinit_procdff_408 = 3'b000;
    UUT._witness_.anyinit_procdff_409 = 8'b00000000;
    UUT._witness_.anyinit_procdff_412 = 8'b00000000;
    UUT._witness_.anyinit_procdff_413 = 1'b0;
    UUT._witness_.anyinit_procdff_414 = 8'b00000000;
    UUT._witness_.anyinit_procdff_415 = 7'b0000000;
    UUT._witness_.anyinit_procdff_416 = 7'b0000001;
    UUT.dut._witness_.anyinit_procdff_365 = 16'b0000000100000001;
    UUT.dut._witness_.anyinit_procdff_370 = 2'b10;
    UUT.dut._witness_.anyinit_procdff_375 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_380 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_385 = 3'b001;
    UUT.dut._witness_.anyinit_procdff_390 = 9'b010000001;
    UUT.dut._witness_.anyinit_procdff_395 = 8'b10000000;
    UUT.dut._witness_.anyinit_procdff_400 = 8'b00000001;
    UUT.dut._witness_.anyinit_procdff_405 = 6'b000001;

    // state 0
    PI_req_b = 8'b00000001;
    PI_req_a = 8'b00000001;
    PI_req_valid = 1'b1;
    PI_rst_n = 1'b0;
    PI_req_opcode = 3'b011;
    PI_resp_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_req_b <= 8'b00000001;
      PI_req_a <= 8'b10000000;
      PI_req_valid <= 1'b1;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_resp_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_req_b <= 8'b00000000;
      PI_req_a <= 8'b00000001;
      PI_req_valid <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_resp_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_req_b <= 8'b00000000;
      PI_req_a <= 8'b00000001;
      PI_req_valid <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_resp_ready <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_req_b <= 8'b00000000;
      PI_req_a <= 8'b00000000;
      PI_req_valid <= 1'b0;
      PI_rst_n <= 1'b0;
      PI_req_opcode <= 3'b011;
      PI_resp_ready <= 1'b0;
    end

    genclock <= cycle < 4;
    cycle <= cycle + 1;
  end
endmodule
