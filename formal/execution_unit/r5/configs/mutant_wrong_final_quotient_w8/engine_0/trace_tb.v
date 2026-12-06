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
  wire [0:0] PI_clk = clock;
  reg [7:0] PI_req_a;
  reg [0:0] PI_req_valid;
  reg [0:0] PI_resp_ready;
  reg [7:0] PI_req_b;
  divider_transition_r4 UUT (
    .rst_n(PI_rst_n),
    .req_opcode(PI_req_opcode),
    .clk(PI_clk),
    .req_a(PI_req_a),
    .req_valid(PI_req_valid),
    .resp_ready(PI_resp_ready),
    .req_b(PI_req_b)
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
    // UUT.$auto$async2sync.\cc:107:execute$1038  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$1062  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$1068  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$1086  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$948  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$996  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$1000  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1006  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1012  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1018  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1024  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1030  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1036  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1042  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1048  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1060  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1066  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1072  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1078  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1084  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1090  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$946  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$952  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$958  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$964  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$982  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$988  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$994  = 1'b1;
    UUT._witness_.anyinit_procdff_890 = 1'b1;
    UUT._witness_.anyinit_procdff_891 = 2'b01;
    UUT._witness_.anyinit_procdff_892 = 1'b0;
    UUT._witness_.anyinit_procdff_893 = 1'b0;
    UUT._witness_.anyinit_procdff_894 = 8'b00000000;
    UUT._witness_.anyinit_procdff_895 = 8'b00001000;
    UUT._witness_.anyinit_procdff_896 = 8'b00000000;
    UUT._witness_.anyinit_procdff_897 = 8'b00000001;
    UUT._witness_.anyinit_procdff_898 = 2'b01;
    UUT._witness_.anyinit_procdff_899 = 3'b011;
    UUT._witness_.anyinit_procdff_900 = 8'b10111111;
    UUT._witness_.anyinit_procdff_901 = 8'b00000000;
    UUT._witness_.anyinit_procdff_902 = 1'b0;
    UUT._witness_.anyinit_procdff_903 = 8'b10000000;
    UUT._witness_.anyinit_procdff_904 = 6'b000000;
    UUT._witness_.anyinit_procdff_905 = 7'b0001000;
    UUT._witness_.anyinit_procdff_906 = 6'b010000;
    UUT._witness_.anyinit_procdff_907 = 8'b10111111;
    UUT._witness_.anyinit_procdff_908 = 8'b10111111;
    UUT._witness_.anyinit_procdff_909 = 7'b0000000;
    UUT._witness_.anyinit_procdff_910 = 7'b0000000;
    UUT._witness_.anyinit_procdff_911 = 6'b000000;
    UUT._witness_.anyinit_procdff_912 = 8'b00000001;
    UUT._witness_.anyinit_procdff_913 = 2'b01;
    UUT._witness_.anyinit_procdff_914 = 1'b0;
    UUT._witness_.anyinit_procdff_915 = 1'b0;
    UUT._witness_.anyinit_procdff_916 = 16'b0000000000000000;
    UUT.dut._witness_.anyinit_procdff_846 = 16'b0010000000010000;
    UUT.dut._witness_.anyinit_procdff_851 = 2'b00;
    UUT.dut._witness_.anyinit_procdff_856 = 8'b01000000;
    UUT.dut._witness_.anyinit_procdff_861 = 8'b00001000;
    UUT.dut._witness_.anyinit_procdff_866 = 3'b000;
    UUT.dut._witness_.anyinit_procdff_871 = 9'b000000010;
    UUT.dut._witness_.anyinit_procdff_876 = 8'b00010000;
    UUT.dut._witness_.anyinit_procdff_881 = 8'b01000000;
    UUT.dut._witness_.anyinit_procdff_886 = 6'b000000;

    // state 0
    PI_rst_n = 1'b0;
    PI_req_opcode = 3'b011;
    PI_req_a = 8'b00000001;
    PI_req_valid = 1'b0;
    PI_resp_ready = 1'b0;
    PI_req_b = 8'b00000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b11000000;
      PI_req_valid <= 1'b1;
      PI_resp_ready <= 1'b1;
      PI_req_b <= 8'b10111111;
    end

    // state 2
    if (cycle == 1) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b10000001;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b1;
      PI_req_b <= 8'b00000100;
    end

    // state 3
    if (cycle == 2) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b00000001;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b1;
      PI_req_b <= 8'b00000000;
    end

    // state 4
    if (cycle == 3) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b00000100;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 8'b00000000;
    end

    // state 5
    if (cycle == 4) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b00001000;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 8'b00000100;
    end

    // state 6
    if (cycle == 5) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b00001000;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 8'b00000000;
    end

    // state 7
    if (cycle == 6) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b00000010;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 8'b00000000;
    end

    // state 8
    if (cycle == 7) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b01000000;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 8'b00000000;
    end

    // state 9
    if (cycle == 8) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b00100000;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 8'b00000000;
    end

    // state 10
    if (cycle == 9) begin
      PI_rst_n <= 1'b1;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b00000001;
      PI_req_valid <= 1'b1;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 8'b00001000;
    end

    // state 11
    if (cycle == 10) begin
      PI_rst_n <= 1'b0;
      PI_req_opcode <= 3'b011;
      PI_req_a <= 8'b00000000;
      PI_req_valid <= 1'b0;
      PI_resp_ready <= 1'b0;
      PI_req_b <= 8'b00000000;
    end

    genclock <= cycle < 11;
    cycle <= cycle + 1;
  end
endmodule
