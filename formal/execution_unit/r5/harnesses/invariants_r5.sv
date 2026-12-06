`timescale 1ns/1ps
module invariants_r5 #(
    parameter int WIDTH=8
) (
    input logic clk, rst_n, req_valid, resp_ready,
    input logic [WIDTH-1:0] req_a, req_b,
    input logic [2:0] req_opcode,
    output logic req_ready, resp_valid,
    output logic [2*WIDTH-1:0] resp_result
);
    wire [1:0] state_dbg;
    wire [WIDTH-1:0] op_a_dbg,op_b_dbg,dividend_dbg,quotient_dbg;
    wire [2:0] op_code_dbg;
    wire [WIDTH:0] remainder_dbg;
    wire [5:0] division_count_dbg;
    execution_unit #(.WIDTH(WIDTH)) dut (
      .clk(clk),.rst_n(rst_n),.req_valid(req_valid),.req_ready(req_ready),
      .req_a(req_a),.req_b(req_b),.req_opcode(req_opcode),
      .resp_valid(resp_valid),.resp_ready(resp_ready),.resp_result(resp_result),
      .state_dbg(state_dbg),.op_a_dbg(op_a_dbg),.op_b_dbg(op_b_dbg),
      .op_code_dbg(op_code_dbg),.remainder_dbg(remainder_dbg),
      .dividend_dbg(dividend_dbg),.quotient_dbg(quotient_dbg),
      .division_count_dbg(division_count_dbg));

    logic [WIDTH-1:0] accepted_n, accepted_d;
    logic history_valid;
    always_ff @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin accepted_n<=0; accepted_d<=0; history_valid<=0; end
      else begin
        if (req_valid && req_ready) begin
          accepted_n<=req_a; accepted_d<=req_b;
          history_valid<=((req_opcode==3'd3)&&(req_b!=0));
        end
      end
    end
    initial assume(rst_n==0);

    always @(posedge clk) begin
      if (!rst_n) begin
        assert(state_dbg==2'd0); assert(!resp_valid);
      end else begin
        if (state_dbg==2'd1 && history_valid) begin
          assert(op_code_dbg==3'd3);
          assert(op_b_dbg!=0);
          assert(op_b_dbg==accepted_d);
          assert(op_a_dbg==accepted_n);
          assert(division_count_dbg<WIDTH);
          assert(remainder_dbg < zero_extended(op_b_dbg));

          logic [WIDTH:0] trial_w;
          logic [WIDTH:0] d_w;
          trial_w=(remainder_dbg<<1); trial_w[0]=dividend_dbg[WIDTH-1];
          d_w='0; d_w[WIDTH-1:0]=op_b_dbg;
          assert(trial_w < (d_w<<1));
          if (trial_w >= d_w)
            assert((trial_w-d_w) < d_w);
          else
            assert(trial_w < d_w);

          if (division_count_dbg==0)
            assert(dividend_dbg==accepted_n);
          else
            assert(dividend_dbg==(accepted_n << division_count_dbg));
        end

        if ($past(rst_n) && $past(state_dbg)==2'd1 && $past(op_b_dbg)!=0) begin
          assert(division_count_dbg==$past(division_count_dbg)+1'b1);
          if ($past(division_count_dbg)==WIDTH-1) begin
            assert(state_dbg==2'd2); assert(resp_valid);
          end else begin
            assert(state_dbg==2'd1);
          end
        end

        if ($past(rst_n) && $past(state_dbg)==2'd2 && $past(resp_valid) && !$past(resp_ready)) begin
          assert(resp_valid); assert(resp_result==$past(resp_result));
        end
      end

      cover(req_valid && req_ready && req_opcode==3'd3 && req_b!=0);
      cover(state_dbg==2'd1 && remainder_dbg==0);
      cover(state_dbg==2'd1 && remainder_dbg!=0);
      cover(state_dbg==2'd1 && division_count_dbg==0);
      cover(state_dbg==2'd1 && division_count_dbg>0 && division_count_dbg<WIDTH-1);
      cover(state_dbg==2'd1 && division_count_dbg==WIDTH-1);
      cover(resp_valid && !resp_ready);
      cover(resp_valid && resp_ready);
    end

    function automatic [WIDTH:0] zero_extended(input logic [WIDTH-1:0] x);
      zero_extended='0; zero_extended[WIDTH-1:0]=x;
    endfunction
endmodule
