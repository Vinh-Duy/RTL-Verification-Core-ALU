`timescale 1ns/1ps

module tb_alu_parametric_audit;
    parameter WIDTH = 8;
    localparam FULL_WIDTH = 2 * WIDTH;
    logic [WIDTH-1:0] a;
    logic [WIDTH-1:0] b;
    logic [2:0] opcode;
    logic [FULL_WIDTH-1:0] result;
    integer vector_file;
    integer rc;
    integer id;
    integer count;
    integer i;
    integer failures;
    reg [1023:0] vector_name;
    reg [WIDTH-1:0] a_read;
    reg [WIDTH-1:0] b_read;
    reg [2:0] opcode_read;
    reg [FULL_WIDTH-1:0] expected_read;

    alu_parametric #(.WIDTH(WIDTH)) dut(.a(a), .b(b), .opcode(opcode), .result(result));

    initial begin
        if (!$value$plusargs("VECTORS=%s", vector_name))
            $fatal(1, "missing +VECTORS");
        if (!$value$plusargs("COUNT=%d", count))
            count = 0;
        vector_file = $fopen(vector_name, "r");
        failures = 0;
        for (i = 0; i < count; i = i + 1) begin
            rc = $fscanf(vector_file, "%d %h %h %d %h\n", id, a_read, b_read, opcode_read, expected_read);
            if (rc != 5)
                $fatal(1, "malformed vector %0d", i);
            a = a_read;
            b = b_read;
            opcode = opcode_read;
            #1;
            if (result !== expected_read) begin
                failures = failures + 1;
                if (failures <= 20)
                    $display("AUDIT_MISMATCH id=%0d a=%h b=%h op=%0d expected=%h actual=%h", id, a, b, opcode, expected_read, result);
            end
        end
        $fclose(vector_file);
        $display("AUDIT failures=%0d checked=%0d", failures, count);
        if (failures != 0)
            $fatal(1, "independent arithmetic audit failed");
        $finish;
    end
endmodule
