`timescale 1ns/1ps

module tb_execution_unit;
    parameter WIDTH = 8;
    localparam FULL_WIDTH = 2 * WIDTH;

    logic clk = 0;
    logic rst_n = 0;
    logic req_valid = 0;
    logic req_ready;
    logic [WIDTH-1:0] req_a = '0;
    logic [WIDTH-1:0] req_b = '0;
    logic [2:0] req_opcode = '0;
    logic resp_valid;
    logic resp_ready = 1;
    logic [FULL_WIDTH-1:0] resp_result;

    integer vectors_file;
    integer output_file;
    integer rc;
    integer count;
    integer i;
    integer id;
    reg [WIDTH-1:0] a;
    reg [WIDTH-1:0] b;
    reg [2:0] op;
    reg [FULL_WIDTH-1:0] held_result;
    reg [1023:0] vectors_name;
    reg [1023:0] output_name;

    execution_unit #(.WIDTH(WIDTH)) dut (.*);

    always #5 clk = ~clk;

    task automatic pulse_backpressure;
        integer k;
        begin
            resp_ready = 0;
            for (k = 0; k < 3; k = k + 1) begin
                @(posedge clk);
                #1;
                if (!resp_valid)
                    $fatal(1, "response_valid deasserted under backpressure");
                if (resp_result !== held_result)
                    $fatal(1, "response payload changed under backpressure");
            end
            resp_ready = 1;
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        if (!$value$plusargs("VECTORS=%s", vectors_name))
            $fatal(1, "missing +VECTORS");
        if (!$value$plusargs("OUTPUT=%s", output_name))
            $fatal(1, "missing +OUTPUT");
        if (!$value$plusargs("COUNT=%d", count))
            count = 0;

        vectors_file = $fopen(vectors_name, "r");
        output_file = $fopen(output_name, "w");
        if (!vectors_file || !output_file)
            $fatal(1, "could not open transaction files");

        repeat (3) @(posedge clk);
        #2 rst_n = 1;

        for (i = 0; i < count; i = i + 1) begin
            rc = $fscanf(vectors_file, "%d %h %h %d\n", id, a, b, op);
            if (rc != 4)
                $fatal(1, "malformed vectors at transaction %0d", i);

            @(posedge clk);
            while (!req_ready) @(posedge clk);
            req_a = a;
            req_b = b;
            req_opcode = op;
            req_valid = 1;
            @(posedge clk);
            req_valid = 0;

            while (!resp_valid) begin
                @(posedge clk);
                #1;
            end

            held_result = resp_result;
            $display("TB id=%0d resp_valid=%b req_a=%h req_b=%h op=%0d result=%h", i, resp_valid, req_a, req_b, op, resp_result);
            if ((i % 5) == 4)
                pulse_backpressure();
            else begin
                resp_ready = 1;
                @(posedge clk);
                #1;
            end

            $fwrite(output_file, "%0d %0h\n", id, held_result);
        end

        // Reset interruption: flush a divider transaction.
        @(posedge clk);
        req_a = 'h12345678;
        req_b = 'h00000003;
        req_opcode = 3'd3;
        req_valid = 1;
        @(posedge clk);
        req_valid = 0;
        repeat (2) @(posedge clk);
        rst_n = 0;
        repeat (2) @(posedge clk);
        #1;
        if (resp_valid)
            $fatal(1, "reset did not flush response");

        $fclose(vectors_file);
        $fclose(output_file);
        $display("STATUS=PASS");
        $finish;
    end
endmodule
