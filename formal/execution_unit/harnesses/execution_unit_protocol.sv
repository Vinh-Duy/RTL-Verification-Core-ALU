`timescale 1ns/1ps
module execution_unit_protocol #(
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
    wire req_ready;
    wire resp_valid;
    wire [2*WIDTH-1:0] resp_result;

    execution_unit #(.WIDTH(WIDTH)) dut (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_a(req_a), .req_b(req_b), .req_opcode(req_opcode),
        .resp_valid(resp_valid), .resp_ready(resp_ready),
        .resp_result(resp_result)
    );

    reg outstanding;
    reg [WIDTH-1:0] ghost_a;
    reg [WIDTH-1:0] ghost_b;
    reg [2:0] ghost_opcode;

    wire acceptance = rst_n && req_valid && req_ready;
    wire transfer = rst_n && resp_valid && resp_ready;

    initial begin
        assume(rst_n == 1'b0);
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            outstanding <= 1'b0;
            ghost_a <= '0;
            ghost_b <= '0;
            ghost_opcode <= '0;
        end else begin
            if (transfer) begin
                assert(outstanding);
                outstanding <= 1'b0;
            end else if (acceptance) begin
                outstanding <= 1'b1;
                ghost_a <= req_a;
                ghost_b <= req_b;
                ghost_opcode <= req_opcode;
            end
        end

        if (!rst_n) begin
            assert(!resp_valid);
            assert(req_ready);
        end else begin
            assert(!(acceptance && transfer));
            if (resp_valid)
                assert(outstanding);

            if ($past(rst_n) && $past(resp_valid && !resp_ready)) begin
                assert(resp_valid);
                assert(resp_result == $past(resp_result));
            end

            if (transfer)
                assert(outstanding);

            if (acceptance) begin
                assert(!outstanding);
            end

        end

        cover(rst_n == 1'b0);
        cover(acceptance);
        cover(acceptance && req_opcode == 3'd0);
        cover(acceptance && req_opcode == 3'd3);
        cover(acceptance && req_opcode == 3'd7);
        cover(resp_valid && resp_ready);
        cover(resp_valid && !resp_ready);
        cover(acceptance && req_opcode == 3'd1);
        cover(acceptance && req_opcode == 3'd2);
        cover(acceptance && req_opcode == 3'd4);
        cover(acceptance && req_opcode == 3'd5);
        cover(acceptance && req_opcode == 3'd6);
    end

    always @(*) begin
        assume(req_opcode <= 3'd7);
    end

    initial begin
        if (WIDTH != 8 && WIDTH != 16 && WIDTH != 32)
            $fatal(1, "unsupported formal WIDTH");
    end
endmodule
