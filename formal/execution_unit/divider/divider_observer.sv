module divider_observer #(
    parameter int WIDTH = 8
) (
    input logic clk,
    input logic rst_n,
    input logic req_valid,
    input logic req_ready,
    input logic [WIDTH-1:0] req_a,
    input logic [WIDTH-1:0] req_b,
    input logic [2:0] req_opcode,
    input logic resp_valid,
    input logic resp_ready,
    input logic [2*WIDTH-1:0] resp_result,
    input logic [1:0] state,
    input logic [WIDTH-1:0] op_a,
    input logic [WIDTH-1:0] op_b,
    input logic [2:0] op_code,
    input logic [WIDTH:0] remainder,
    input logic [WIDTH-1:0] dividend,
    input logic [WIDTH-1:0] quotient,
    input logic [WIDTH:0] trial,
    input logic [5:0] division_count
);
    logic [WIDTH-1:0] ghost_n;
    logic [WIDTH-1:0] ghost_d;
    logic [2*WIDTH:0] prefix;
    logic [2*WIDTH:0] identity;

    initial assume(rst_n == 1'b0);

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            ghost_n <= '0;
            ghost_d <= '0;
        end else if (req_valid && req_ready) begin
            ghost_n <= req_a;
            ghost_d <= req_b;
        end
    end

    always_comb begin
        prefix = '0;
        identity = '0;
        if (division_count < WIDTH)
            prefix = ghost_n >> (WIDTH - division_count);
        identity = quotient * ghost_d + remainder;
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            assert(state == 2'd0);
            assert(!resp_valid);
            assert(req_ready);
        end else begin
            if (state == 2'd1 && op_code == 3'd3 && op_b != '0) begin
                assert(remainder < op_b);
                assert(division_count <= WIDTH);
                assert(identity == prefix);
            end

            if ($past(rst_n) && $past(state == 2'd1) &&
                $past(division_count == WIDTH-1)) begin
                assert(state == 2'd2);
                assert(resp_valid);
                assert(resp_result[WIDTH-1:0] == quotient);
                assert(resp_result[2*WIDTH-1:WIDTH] == remainder);
                assert(remainder < op_b);
            end

            if ($past(rst_n) && $past(resp_valid && !resp_ready)) begin
                assert(resp_valid);
                assert(resp_result == $past(resp_result));
            end

            cover(state == 2'd1 && division_count == 0);
            cover(state == 2'd1 && division_count > 0 && division_count < WIDTH-1);
            cover(state == 2'd1 && division_count == WIDTH-1);
            cover(state == 2'd2);
            cover(resp_valid && resp_ready);
        end
    end
endmodule

bind execution_unit divider_observer #(.WIDTH(WIDTH)) divider_observation (
    .clk(clk), .rst_n(rst_n),
    .req_valid(req_valid), .req_ready(req_ready),
    .req_a(req_a), .req_b(req_b), .req_opcode(req_opcode),
    .resp_valid(resp_valid), .resp_ready(resp_ready),
    .resp_result(resp_result),
    .state(state), .op_a(op_a), .op_b(op_b), .op_code(op_code),
    .remainder(remainder), .dividend(dividend), .quotient(quotient),
    .trial(trial), .division_count(division_count)
);
