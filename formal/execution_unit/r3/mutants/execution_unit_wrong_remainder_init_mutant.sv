`timescale 1ns/1ps

module execution_unit #(
    parameter int WIDTH = 8
) (
    input  logic clk,
    input  logic rst_n,

    input  logic req_valid,
    output logic req_ready,
    input  logic [WIDTH-1:0] req_a,
    input  logic [WIDTH-1:0] req_b,
    input  logic [2:0] req_opcode,

    output logic resp_valid,
    input  logic resp_ready,
    output logic [2*WIDTH-1:0] resp_result,
    output logic [1:0] state_dbg,
    output logic [WIDTH-1:0] op_a_dbg,
    output logic [WIDTH-1:0] op_b_dbg,
    output logic [2:0] op_code_dbg,
    output logic [WIDTH:0] remainder_dbg,
    output logic [WIDTH-1:0] dividend_dbg,
    output logic [WIDTH-1:0] quotient_dbg,
    output logic [5:0] division_count_dbg
);
    localparam int FULL_WIDTH = 2 * WIDTH;

    typedef enum logic [1:0] {IDLE, DIVIDE, RESPONSE} state_t;
    state_t state;

    logic [WIDTH-1:0] op_a;
    logic [WIDTH-1:0] op_b;
    logic [2:0] op_code;
    logic [WIDTH:0] remainder;
    logic [WIDTH-1:0] dividend;
    logic [WIDTH-1:0] quotient;
    logic [WIDTH:0] trial;
    logic [5:0] division_count;

    logic [WIDTH-1:0] fast_a;
    logic [WIDTH-1:0] fast_b;
    logic [2:0] fast_opcode;
    logic [FULL_WIDTH-1:0] fast_result;

    always_comb begin
        req_ready = (state == IDLE);
        resp_valid = (rst_n && (state == RESPONSE));

        fast_a = op_a;
        fast_b = op_b;
        fast_opcode = op_code;
        if (state == IDLE) begin
            fast_a = req_a;
            fast_b = req_b;
            fast_opcode = req_opcode;
        end

        fast_result = '0;
        case (fast_opcode)
            3'd0: fast_result = {{(WIDTH){1'b0}}, fast_a} + {{(WIDTH){1'b0}}, fast_b};
            3'd1: fast_result = {{(WIDTH){1'b0}}, fast_a - fast_b};
            3'd2: fast_result = fast_a * fast_b;
            3'd3: fast_result = '0;
            3'd4: fast_result = {{(WIDTH){1'b0}}, fast_a & fast_b};
            3'd5: fast_result = {{(WIDTH){1'b0}}, fast_a | fast_b};
            3'd6: fast_result = {{(WIDTH){1'b0}}, fast_a ^ fast_b};
            3'd7: fast_result = {{(WIDTH){1'b0}}, fast_a << (fast_b % WIDTH)};
            default: fast_result = '0;
        endcase

        trial = remainder << 1;
        trial[0] = dividend[WIDTH-1];
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            op_a <= '0;
            op_b <= '0;
            op_code <= '0;
            remainder <= '0;
            dividend <= '0;
            quotient <= '0;
            division_count <= '0;
            resp_result <= '0;
        end else begin
            case (state)
                IDLE: begin
                    if (req_valid && req_ready) begin
                        op_a <= req_a;
                        op_b <= req_b;
                        op_code <= req_opcode;
                        if (req_opcode == 3'd3) begin
                            if (req_b == '0) begin
                                resp_result <= '0;
                                state <= RESPONSE;
                            end else begin
                                remainder <= {{(WIDTH){1'b0}}, 1'b1};
                                dividend <= req_a;
                                quotient <= '0;
                                division_count <= '0;
                                state <= DIVIDE;
                            end
                        end else begin
                            case (req_opcode)
                                3'd0: resp_result <= {{(WIDTH){1'b0}}, req_a} + {{(WIDTH){1'b0}}, req_b};
                                3'd1: resp_result <= {{(WIDTH){1'b0}}, req_a} - {{(WIDTH){1'b0}}, req_b};
                                3'd2: resp_result <= req_a * req_b;
                                3'd4: resp_result <= {{(WIDTH){1'b0}}, (req_a & req_b)};
                                3'd5: resp_result <= {{(WIDTH){1'b0}}, (req_a | req_b)};
                                3'd6: resp_result <= {{(WIDTH){1'b0}}, (req_a ^ req_b)};
                                3'd7: resp_result <= {{(WIDTH){1'b0}}, req_a} << (req_b % WIDTH);
                                default: resp_result <= '0;
                            endcase
                            state <= RESPONSE;
                        end
                    end
                end

                DIVIDE: begin
                    if (trial >= op_b) begin
                        remainder <= trial - op_b;
                        quotient <= {quotient[WIDTH-2:0], 1'b1};
                        if (division_count == WIDTH-1) begin
                            resp_result[WIDTH-1:0] <= {quotient[WIDTH-2:0], 1'b1};
                            resp_result[FULL_WIDTH-1:WIDTH] <= trial - op_b;
                            state <= RESPONSE;
                        end
                    end else begin
                        remainder <= trial;
                        quotient <= {quotient[WIDTH-2:0], 1'b0};
                        if (division_count == WIDTH-1) begin
                            resp_result[WIDTH-1:0] <= {quotient[WIDTH-2:0], 1'b0};
                            resp_result[FULL_WIDTH-1:WIDTH] <= trial;
                            state <= RESPONSE;
                        end
                    end
                    dividend <= dividend << 1;
                    division_count <= division_count + 1'b1;
                end

                RESPONSE: begin
                    if (resp_ready)
                        state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    resp_result <= '0;
                end
            endcase
        end
    end

    initial begin
        if (WIDTH != 8 && WIDTH != 16 && WIDTH != 32)
            $fatal(1, "execution_unit supports only WIDTH=8,16,32");
    end

    assign state_dbg = state;
    assign op_a_dbg = op_a;
    assign op_b_dbg = op_b;
    assign op_code_dbg = op_code;
    assign remainder_dbg = remainder;
    assign dividend_dbg = dividend;
    assign quotient_dbg = quotient;
    assign division_count_dbg = division_count;
endmodule
