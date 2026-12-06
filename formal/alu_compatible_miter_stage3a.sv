module alu_compatible_miter_stage3a (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [2:0] opcode,
    output wire mismatch
);
    wire [15:0] legacy_result;
    wire [15:0] parametric_result;

    alu_8bit legacy_dut (
        .a(a), .b(b), .opcode(opcode), .result(legacy_result)
    );

    alu_parametric #(.WIDTH(8)) parametric_dut (
        .a(a), .b(b), .opcode(opcode), .result(parametric_result)
    );

    assign mismatch = (opcode != 3'd3) && (legacy_result != parametric_result);
endmodule
