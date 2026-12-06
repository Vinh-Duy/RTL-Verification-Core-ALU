module alu_parametric_miter_stage3a (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [2:0] opcode,
    output wire [15:0] legacy_result,
    output wire [15:0] parametric_result,
    output wire mismatch
);
    alu_8bit legacy_dut (
        .a(a), .b(b), .opcode(opcode), .result(legacy_result)
    );

    alu_parametric #(.WIDTH(8)) parametric_dut (
        .a(a), .b(b), .opcode(opcode), .result(parametric_result)
    );

    assign mismatch = (legacy_result != parametric_result);
endmodule
