`timescale 1ns/1ps
module race_free_divider_replay;
    parameter WIDTH = 8;
    reg clk = 0;
    reg rst_n = 0;
    reg req_valid = 0;
    wire req_ready;
    reg [WIDTH-1:0] req_a = 0;
    reg [WIDTH-1:0] req_b = 0;
    reg [2:0] req_opcode = 0;
    wire resp_valid;
    reg resp_ready = 1;
    wire [2*WIDTH-1:0] resp_result;

    execution_unit #(.WIDTH(WIDTH)) dut (.*);

    always #5 clk = ~clk;

    task reset_cycle;
        begin
            @(negedge clk); rst_n = 0; req_valid = 0;
            @(posedge clk); #1;
            @(negedge clk); rst_n = 1;
            @(posedge clk); #1;
        end
    endtask

    task run_div(input [WIDTH-1:0] a, input [WIDTH-1:0] b);
        integer cycles;
        begin
            @(negedge clk); req_a = a; req_b = b; req_opcode = 3'd3; req_valid = 1;
            if (!req_ready) begin $display("FAIL: request not accepted a=%0d b=%0d req_ready=%0d state=%0d",a,b,req_ready,dut.state); $finish; end
            @(posedge clk); #1;
            @(negedge clk); req_valid = 0;
            cycles = 0;
            while (!resp_valid && cycles < 256) begin
                @(posedge clk); #1; cycles = cycles + 1;
            end
            if (!resp_valid) begin $display("FAIL: timeout a=%0d b=%0d",a,b); $finish; end
            if (b == 0) begin
                if (resp_result !== 0) begin $display("FAIL: divzero a=%0d",a); $finish; end
            end else begin
                if (resp_result[WIDTH-1:0] !== a/b) begin $display("FAIL: quotient a=%0d b=%0d got=%0d",a,b,resp_result[WIDTH-1:0]); $finish; end
                if (resp_result[2*WIDTH-1:WIDTH] !== a%b) begin $display("FAIL: remainder a=%0d b=%0d got=%0d",a,b,resp_result[2*WIDTH-1:WIDTH]); $finish; end
            end
            @(negedge clk); resp_ready = 1;
        end
    endtask

    initial begin
        reset_cycle();
        run_div(13,3);
        run_div(7,16);
        run_div(255,1);
        run_div(13,0);
        $display("PASS: race-free replay WIDTH=%0d",WIDTH);
        $finish;
    end
endmodule
