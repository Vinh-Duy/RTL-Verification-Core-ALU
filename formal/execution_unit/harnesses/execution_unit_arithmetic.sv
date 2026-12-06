module execution_unit_arithmetic #(
    parameter int WIDTH = 8,
    parameter [2:0] OPCODE = 3'd0
) (
    input logic clk,
    input logic rst_n,
    input logic req_valid,
    input logic [WIDTH-1:0] req_a,
    input logic [WIDTH-1:0] req_b,
    input logic resp_ready
);
    wire req_ready;
    wire resp_valid;
    wire [2*WIDTH-1:0] resp_result;

    execution_unit #(.WIDTH(WIDTH)) dut (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_a(req_a), .req_b(req_b), .req_opcode(OPCODE),
        .resp_valid(resp_valid), .resp_ready(resp_ready),
        .resp_result(resp_result)
    );

    reg [WIDTH-1:0] captured_a;
    reg [WIDTH-1:0] captured_b;
    wire [2*WIDTH-1:0] ref_result;
    alu_parametric_reference #(.WIDTH(WIDTH)) ref_dut (
        .a(captured_a), .b(captured_b), .opcode(OPCODE), .result(ref_result)
    );

    wire [2*WIDTH-1:0] exp_result;
    assign exp_result = (OPCODE == 3'd0) ? ({ {(WIDTH){1'b0}}, req_a } + { {(WIDTH){1'b0}}, req_b }) :
                        (OPCODE == 3'd1) ? ({ {(WIDTH){1'b0}}, req_a } - { {(WIDTH){1'b0}}, req_b }) :
                        (OPCODE == 3'd2) ? (req_a * req_b) :
                        (OPCODE == 3'd4) ? ({ {(WIDTH){1'b0}}, (req_a & req_b) }) :
                        (OPCODE == 3'd5) ? ({ {(WIDTH){1'b0}}, (req_a | req_b) }) :
                        (OPCODE == 3'd6) ? ({ {(WIDTH){1'b0}}, (req_a ^ req_b) }) :
                        (OPCODE == 3'd7) ? ({ {(WIDTH){1'b0}}, req_a } << (req_b % WIDTH)) : '0;

    initial assume(rst_n == 1'b0);

    always @(*) begin
        assume(OPCODE != 3'd3 || req_b == '0);
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            captured_a <= '0;
            captured_b <= '0;
            assert(!resp_valid);
        end else begin
            if (req_valid && req_ready) begin
                captured_a <= req_a;
                captured_b <= req_b;
            end
            if ($past(rst_n) && $past(req_valid && req_ready)) begin
                assert(resp_valid);
                assert(resp_result == ref_result);
            end
            if ($past(rst_n) && $past(resp_valid && !resp_ready)) begin
                assert(resp_valid);
                assert(resp_result == $past(resp_result));
            end
        end
    end
endmodule
