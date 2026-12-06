module alu_parametric_miter_independent #(
    parameter int WIDTH = 8,
    parameter [2:0] OPCODE = 3'd0
) (
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    output wire [2*WIDTH-1:0] dut_result,
    output wire [2*WIDTH-1:0] ref_result,
    output wire mismatch
);
    alu_parametric #(.WIDTH(WIDTH)) dut (.a(a), .b(b), .opcode(OPCODE), .result(dut_result));
    alu_parametric_reference #(.WIDTH(WIDTH)) ref_dut (.a(a), .b(b), .opcode(OPCODE), .result(ref_result));
    assign mismatch = (dut_result !== ref_result);
endmodule
