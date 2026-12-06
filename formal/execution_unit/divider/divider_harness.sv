`timescale 1ns/1ps
module divider_harness #(
    parameter int WIDTH = 8
) (
    input  logic clk,
    input  logic rst_n,
    input  logic req_valid,
    input  logic [WIDTH-1:0] req_a,
    input  logic [WIDTH-1:0] req_b,
    input  logic [2:0] req_opcode,
    input  logic resp_ready
);
    localparam int FULL_WIDTH = 2*WIDTH;
    wire req_ready;
    wire resp_valid;
    wire [FULL_WIDTH-1:0] resp_result;

    execution_unit #(.WIDTH(WIDTH)) dut (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_a(req_a), .req_b(req_b), .req_opcode(req_opcode),
        .resp_valid(resp_valid), .resp_ready(resp_ready),
        .resp_result(resp_result)
    );

    logic [WIDTH-1:0] ghost_n;
    logic [WIDTH-1:0] ghost_d;
    logic [2*WIDTH:0] prefix;
    logic [2*WIDTH:0] identity;

    wire acceptance = rst_n && req_valid && req_ready;
    wire division_start = acceptance && req_opcode == 3'd3 && req_b != '0;

    initial assume(rst_n == 1'b0);

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            ghost_n <= '0;
            ghost_d <= '0;
        end else begin
            if (acceptance) begin
                ghost_n <= req_a;
                ghost_d <= req_b;
            end
        end
    end

    always_comb begin
        prefix = '0;
        identity = '0;
        if (dut.division_count < WIDTH)
            prefix = ghost_n >> (WIDTH - dut.division_count);
        identity = dut.quotient * ghost_d + dut.remainder;
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            assert(dut.state == 2'd0);
            assert(!resp_valid);
            assert(req_ready);
        end else begin
            if (dut.state == 2'd1 && dut.op_code == 3'd3 && dut.op_b != '0) begin
                assert(dut.remainder < dut.op_b);
                assert(dut.division_count <= WIDTH);
                assert(identity == prefix);
            end

            if ($past(rst_n) && $past(dut.state == 2'd1) &&
                $past(dut.division_count == WIDTH-1)) begin
                assert(dut.state == 2'd2);
                assert(resp_valid);
                assert(resp_result[WIDTH-1:0] == dut.quotient);
                assert(resp_result[FULL_WIDTH-1:WIDTH] == dut.remainder);
                assert(dut.remainder < dut.op_b);
            end

            if ($past(rst_n) && $past(dut.state == 2'd2) && $past(resp_valid && !resp_ready)) begin
                assert(resp_valid);
                assert(resp_result == $past(resp_result));
            end

            cover(dut.state == 2'd1 && dut.division_count == 0);
            cover(dut.state == 2'd1 && dut.division_count > 0 && dut.division_count < WIDTH-1);
            cover(dut.state == 2'd1 && dut.division_count == WIDTH-1);
            cover(dut.state == 2'd2);
            cover(resp_valid && resp_ready);
        end
    end

    always @(*) begin
        assume(req_opcode == 3'd3 || req_opcode == 3'd0);
    end
endmodule
