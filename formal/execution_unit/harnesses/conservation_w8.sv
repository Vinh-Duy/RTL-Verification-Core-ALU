module conservation_w8 (
    input logic clk,
    input logic rst_n,
    input logic req_valid,
    output logic req_ready,
    input logic [7:0] req_a,
    input logic [7:0] req_b,
    input logic [2:0] req_opcode,
    input logic resp_ready,
    output logic resp_valid,
    output logic [15:0] resp_result
);
    execution_unit #(.WIDTH(8)) dut (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_a(req_a), .req_b(req_b), .req_opcode(req_opcode),
        .resp_valid(resp_valid), .resp_ready(resp_ready),
        .resp_result(resp_result)
    );

    reg outstanding;
    wire acceptance = rst_n && req_valid && req_ready;
    wire transfer = rst_n && resp_valid && resp_ready;

    initial assume(rst_n == 1'b0);

    always @(posedge clk) begin
        if (!rst_n) outstanding <= 0;
        else if (transfer) begin
            assert(outstanding);
            outstanding <= 0;
        end else if (acceptance)
            outstanding <= 1;

        if (rst_n && resp_valid)
            assert(outstanding);
        if (!rst_n)
            assert(!resp_valid);
    end
endmodule
