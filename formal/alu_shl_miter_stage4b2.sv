module alu_shl_miter_stage4b2 (
    input wire [7:0] a,
    input wire [7:0] b,
    output wire [15:0] dut_result,
    output wire [15:0] ref_result,
    output wire mismatch
);
    alu_parametric #(.WIDTH(8)) dut (.a(a), .b(b), .opcode(3'd7), .result(dut_result));
    alu_parametric_reference #(.WIDTH(8)) ref_dut (.a(a), .b(b), .opcode(3'd7), .result(ref_result));
    assign mismatch = dut_result !== ref_result;
endmodule
