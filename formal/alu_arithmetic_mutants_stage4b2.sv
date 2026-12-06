module alu_arithmetic_mutant_mul (
    input wire [7:0] a, input wire [7:0] b, input wire [2:0] opcode,
    output reg [15:0] result
);
    wire [7:0] product_low = a * b;
    always @* begin
        result='0;
        if(opcode==3'd2) result={8'b0,product_low};
        else if(opcode==3'd0) result={8'b0,a}+{8'b0,b};
        else if(opcode==3'd4) result={8'b0,a & b};
        else if(opcode==3'd5) result={8'b0,a | b};
        else if(opcode==3'd6) result={8'b0,a ^ b};
        else if(opcode==3'd7) result={8'b0,a} << (b%8);
        else if(opcode==3'd1) result={8'b0,a}-{8'b0,b};
        else if(opcode==3'd3) result=(b==0)?16'b0:{8'b0,a/b};
    end
endmodule

module alu_arithmetic_mutant_divzero (
    input wire [7:0] a, input wire [7:0] b, input wire [2:0] opcode,
    output reg [15:0] result
);
    wire [15:0] ae={8'b0,a}; wire [15:0] be={8'b0,b};
    always @* begin
        result='0;
        if(opcode==3'd3) result=(b==0)?16'hffff:ae/b;
        else result=ae;
    end
endmodule
