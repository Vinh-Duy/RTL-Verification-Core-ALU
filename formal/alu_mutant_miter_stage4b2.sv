module alu_mutant_miter_mul (
 input wire [7:0] a,b,input wire [2:0] opcode,
 output wire [15:0] dut_result,ref_result, mismatch
);
 alu_arithmetic_mutant_mul dut(.a(a),.b(b),.opcode(opcode),.result(dut_result));
 alu_parametric_reference #(.WIDTH(8)) ref_dut(.a(a),.b(b),.opcode(opcode),.result(ref_result));
 assign mismatch=(opcode==3'd2)&&(dut_result!=ref_result);
endmodule

module alu_mutant_miter_divzero (
 input wire [7:0] a,b,input wire [2:0] opcode,
 output wire [15:0] dut_result,ref_result, mismatch
);
 alu_arithmetic_mutant_divzero dut(.a(a),.b(b),.opcode(opcode),.result(dut_result));
 alu_parametric_reference #(.WIDTH(8)) ref_dut(.a(a),.b(b),.opcode(opcode),.result(ref_result));
 assign mismatch=(opcode==3'd3)&&(dut_result!=ref_result);
endmodule
