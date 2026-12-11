`timescale 1ns/1ps
module mul_replay #(
    parameter int WIDTH = 8,
    parameter bit EXPECT_MATCH = 1'b1
);
    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg rst_n = 1'b0;
    reg req_valid = 1'b0;
    reg resp_ready = 1'b0;
    reg [WIDTH-1:0] req_a = '0;
    reg [WIDTH-1:0] req_b = '0;
    reg [2:0] req_opcode = 3'd2;
    wire req_ready, resp_valid;
    wire [2*WIDTH-1:0] resp_result;
    reg [2*WIDTH-1:0] expected_product;
    reg [2*WIDTH-1:0] held_result;
    reg [WIDTH-1:0] witness_a, witness_b;

    execution_unit #(.WIDTH(WIDTH)) dut (
        .clk(clk), .rst_n(rst_n), .req_valid(req_valid), .req_ready(req_ready),
        .req_a(req_a), .req_b(req_b), .req_opcode(req_opcode),
        .resp_valid(resp_valid), .resp_ready(resp_ready), .resp_result(resp_result)
    );

    initial begin
        case (WIDTH)
            8: begin
                req_a = '0;
                req_b = '0;
                witness_a = 8'h44;
                witness_b = 8'hcc;
                expected_product = 16'h3630;
            end
            16: begin
                req_a = 16'h0001;
                req_b = 16'h0001;
                witness_a = 16'hc540;
                witness_b = 16'h437d;
                expected_product = 32'h34001040;
            end
            32: begin
                req_a = 32'hd8437200;
                req_b = 32'h004e0300;
                // Corrected from mul_w32_mutant_bmc_r1/engine_0/trace_tb.v.
                witness_a = 32'h71b681c2;
                witness_b = 32'h01200005;
                expected_product = 64'h007fed5432d088ca;
            end
            default: $fatal(1, "Unsupported WIDTH=%0d", WIDTH);
        endcase

        @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        req_valid = 1'b1;
        req_a = witness_a;
        req_b = witness_b;
        if (!req_ready)
            $fatal(1, "Request was not ready at acceptance");

        @(posedge clk);
        #1;
        if (!resp_valid)
            $fatal(1, "Accepted MUL did not produce an available response");
        if (EXPECT_MATCH && resp_result !== expected_product)
            $fatal(1, "Production mismatch WIDTH=%0d expected=%h actual=%h",
                   WIDTH, expected_product, resp_result);
        if (!EXPECT_MATCH && resp_result === expected_product)
            $fatal(1, "Truncation mutant unexpectedly matched WIDTH=%0d", WIDTH);

        @(negedge clk);
        req_valid = 1'b0;
        held_result = resp_result;
        repeat (2) begin
            @(posedge clk);
            #1;
            if (!resp_valid || resp_result !== held_result)
                $fatal(1, "Response did not remain available under backpressure");
        end

        $display("WIDTH=%0d req_a=%h req_b=%h expected=%h actual=%h match=%0d",
                 WIDTH, req_a, req_b, expected_product, resp_result,
                 resp_result === expected_product);
        $finish;
    end
endmodule
