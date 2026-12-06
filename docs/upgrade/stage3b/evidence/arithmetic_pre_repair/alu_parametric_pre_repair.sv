`timescale 1ns/1ps

module alu_parametric #(
    parameter int WIDTH = 8
) (
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic [2:0] opcode,
    output logic [2*WIDTH-1:0] result
);
    localparam logic [2:0] ADD = 3'd0;
    localparam logic [2:0] SUB = 3'd1;
    localparam logic [2:0] MUL = 3'd2;
    localparam logic [2:0] DIV = 3'd3;
    localparam logic [2:0] AND_OP = 3'd4;
    localparam logic [2:0] OR_OP = 3'd5;
    localparam logic [2:0] XOR_OP = 3'd6;
    localparam logic [2:0] SHL = 3'd7;

    localparam int FULL_WIDTH = 2 * WIDTH;
    logic [FULL_WIDTH-1:0] a_extended;
    logic [FULL_WIDTH-1:0] b_extended;
    logic [WIDTH-1:0] shift_amount;

    always_comb begin
        a_extended = {{(WIDTH){1'b0}}, a};
        b_extended = {{(WIDTH){1'b0}}, b};
        shift_amount = b;
        result = '0;

        case (opcode)
            ADD:
                result = a_extended + b_extended;
            SUB:
                result = {{(WIDTH){1'b0}}, a} - {{(WIDTH){1'b0}}, b};
            MUL:
                result = a * b;
            DIV:
                if (b == '0)
                    result = '0;
                else begin
                    result[WIDTH-1:0] = a / b;
                    result[FULL_WIDTH-1:WIDTH] = a % b;
                end
            AND_OP:
                result = {{(WIDTH){1'b0}}, (a & b)};
            OR_OP:
                result = {{(WIDTH){1'b0}}, (a | b)};
            XOR_OP:
                result = {{(WIDTH){1'b0}}, (a ^ b)};
            SHL:
                result = {{(WIDTH){1'b0}}, (a << (shift_amount % WIDTH))};
            default:
                result = '0;
        endcase
    end

    initial begin
        if (WIDTH != 8 && WIDTH != 16 && WIDTH != 32)
            $fatal(1, "alu_parametric supports only WIDTH=8,16,32");
    end
endmodule
