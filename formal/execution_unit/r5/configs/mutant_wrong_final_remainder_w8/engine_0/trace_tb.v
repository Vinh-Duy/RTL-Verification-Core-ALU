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
  reg [0:0] PI_rst_n;
  reg [7:0] PI_req_a;
  reg [7:0] PI_req_b;
  reg [2:0] PI_req_opcode;
  reg [0:0] PI_req_valid;
  wire [0:0] PI_clk = clock;
  divider_transition_r4 UUT (
    .resp_ready(PI_resp_ready),
    .rst_n(PI_rst_n),
    .req_a(PI_req_a),
    .req_b(PI_req_b),
    .req_opcode(PI_req_opcode),
    .req_valid(PI_req_valid),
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
    // UUT.$auto$async2sync.\cc:107:execute$1036  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$1060  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$1066  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$1084  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$946  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$994  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$1004  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1010  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1016  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1022  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1028  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1034  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1040  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1046  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1058  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1064  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1070  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1076  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1082  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1088  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$944  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$950  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$956  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$962  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$980  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$986  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$992  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$998  = 1'b1;
    UUT._witness_.anyinit_procdff_888 = 1'b1;
    UUT._witness_.anyinit_procdff_889 = 2'b01;
    UUT._witness_.anyinit_procdff_890 = 1'b0;
    UUT._witness_.anyinit_procdff_891 = 1'b0;
    UUT._witness_.anyinit_procdff_892 = 8'b00000000;
    UUT._witness_.anyinit_procdff_893 = 8'b10000000;
    UUT._witness_.anyinit_procdff_894 = 8'b10000000;
    UUT._witness_.anyinit_procdff_895 = 8'b00000000;
    UUT._witness_.anyinit_procdff_896 = 2'b01;
    UUT._witness_.anyinit_procdff_897 = 3'b011;
    UUT._witness_.anyinit_procdff_898 = 8'b00100001;
    UUT._witness_.anyinit_procdff_899 = 8'b00000000;
    UUT._witness_.anyinit_procdff_900 = 1'b0;
    UUT._witness_.anyinit_procdff_901 = 8'b10000000;
    UUT._witness_.anyinit_procdff_902 = 6'b101000;
    UUT._witness_.anyinit_procdff_903 = 7'b0100000;
    UUT._witness_.anyinit_procdff_904 = 6'b010000;
    UUT._witness_.anyinit_procdff_905 = 8'b00100001;
    UUT._witness_.anyinit_procdff_906 = 8'b00100001;
    UUT._witness_.anyinit_procdff_907 = 7'b0000000;
    UUT._witness_.anyinit_procdff_908 = 7'b0000000;
    UUT._witness_.anyinit_procdff_909 = 6'b000000;
    UUT._witness_.anyinit_procdff_910 = 8'b00000100;
    UUT._witness_.anyinit_procdff_911 = 2'b01;
    UUT._witness_.anyinit_procdff_912 = 1'b0;
    UUT._witness_.anyinit_procdff_913 = 1'b0;
    UUT._witness_.anyinit_procdff_914 = 16'b0000000000000100;
    UUT.dut._witness_.anyinit_procdff_844 = 16'b0000100000001000;
    UUT.dut._witness_.anyinit_procdff_849 = 2'b00;
    UUT.dut._witness_.anyinit_procdff_854 = 8'b00001000;
    UUT.dut._witness_.anyinit_procdff_859 = 8'b00000100;
    UUT.dut._witness_.anyinit_procdff_864 = 3'b100;
    UUT.dut._witness_.anyinit_procdff_869 = 9'b010000010;
    UUT.dut._witness_.anyinit_procdff_874 = 8'b10000000;
    UUT.dut._witness_.anyinit_procdff_879 = 8'b00001000;
    UUT.dut._witness_.anyinit_procdff_884 = 6'b010000;

    // state 0
    PI_resp_ready = 1'b0;
    PI_rst_n = 1'b0;
    PI_req_a = 8'b00000100;
    PI_req_b = 8'b10000000;
    PI_req_opcode = 3'b011;
    PI_req_valid = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b10000011;
      PI_req_b <= 8'b00100001;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b01000000;
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b10000011;
      PI_req_b <= 8'b00100010;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b1;
    end

    // state 4
    if (cycle == 3) begin
      PI_resp_ready <= 1'b1;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b00010010;
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b10000000;
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b01000000;
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b0;
    end

    // state 7
    if (cycle == 6) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b00000000;
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b0;
    end

    // state 8
    if (cycle == 7) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b00000010;
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b0;
    end

    // state 9
    if (cycle == 8) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b01000000;
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b0;
    end

    // state 10
    if (cycle == 9) begin
      PI_resp_ready <= 1'b1;
      PI_rst_n <= 1'b1;
      PI_req_a <= 8'b10000011;
      PI_req_b <= 8'b00000010;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b1;
    end

    // state 11
    if (cycle == 10) begin
      PI_resp_ready <= 1'b0;
      PI_rst_n <= 1'b0;
      PI_req_a <= 8'b00000000;
      PI_req_b <= 8'b00000000;
      PI_req_opcode <= 3'b011;
      PI_req_valid <= 1'b0;
    end

    genclock <= cycle < 11;
    cycle <= cycle + 1;
  end
endmodule
