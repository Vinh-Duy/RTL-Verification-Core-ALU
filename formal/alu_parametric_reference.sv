module alu_parametric_reference #(
    parameter int WIDTH = 8
) (
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire [2:0] opcode,
    output reg  [2*WIDTH-1:0] result
);
    localparam int FULL_WIDTH = 2*WIDTH;
    reg [FULL_WIDTH-1:0] ae;
    reg [FULL_WIDTH-1:0] be;
    integer shift_i;

    always @* begin
        ae = '0;
        be = '0;
        ae[WIDTH-1:0] = a;
        be[WIDTH-1:0] = b;
        result = '0;

        case (opcode)
            3'd0: result = ae + be;
            3'd1: begin
                result = ae - be;
            end
            3'd2: begin
                result = '0;
                result = ae * be;
            end
            3'd3:
                if (b == '0) result = '0;
                else begin
                    result[WIDTH-1:0] = a / b;
                    result[FULL_WIDTH-1:WIDTH] = a % b;
                end
            3'd4: result = ae & be;
            3'd5: result = ae | be;
            3'd6: result = ae ^ be;
            3'd7: begin
                result = '0;
                shift_i = b % WIDTH;
                result = ae << shift_i;
            end
            default: result = '0;
        endcase
    end
endmodule
