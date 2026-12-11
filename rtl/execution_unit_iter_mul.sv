`timescale 1ns/1ps

// Experimental execution-unit variant replacing the single-cycle combinational
// multiplier with a multi-cycle unsigned shift-and-add multiplier (W iterations).
// Preserves the external ready/valid interface and 2*WIDTH-bit arithmetic
// semantics of rtl/execution_unit.sv across WIDTH=8, 16, 32.
// Note: simulation-validated experimental variant; baseline formal proofs do
// not transfer automatically to this modified microarchitecture.
module execution_unit_iter_mul #(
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
    output logic [2*WIDTH-1:0] resp_result
);
    localparam int FULL_WIDTH = 2 * WIDTH;

    typedef enum logic [1:0] {IDLE, MULTIPLY, DIVIDE, RESPONSE} state_t;
    state_t state;

    // Shared operand register (multiplicand during MULTIPLY, divisor during DIVIDE)
    logic [WIDTH-1:0] op_b;
    logic [5:0] iter_count;

    // Iterative restoring divider registers
    logic [WIDTH:0] remainder;
    logic [WIDTH-1:0] dividend;
    logic [WIDTH-1:0] quotient;
    logic [WIDTH:0] trial;

    // Iterative unsigned shift-and-add multiplier accumulator & step logic
    logic [FULL_WIDTH-1:0] mul_acc;
    logic [WIDTH:0] mul_sum;
    logic [FULL_WIDTH-1:0] mul_next;

    always_comb begin
        req_ready  = (state == IDLE);
        resp_valid = (rst_n && (state == RESPONSE));

        // Restoring divider trial step
        trial    = remainder << 1;
        trial[0] = dividend[WIDTH-1];

        // Refined right-shift unsigned shift-and-add multiplier step:
        // Upper WIDTH bits hold running partial sum; lower WIDTH bits shift out multiplier.
        mul_sum  = {1'b0, mul_acc[FULL_WIDTH-1:WIDTH]} +
                   (mul_acc[0] ? {1'b0, op_b} : {(WIDTH+1){1'b0}});
        mul_next = {mul_sum, mul_acc[WIDTH-1:1]};
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= IDLE;
            op_b        <= '0;
            iter_count  <= '0;
            remainder   <= '0;
            dividend    <= '0;
            quotient    <= '0;
            mul_acc     <= '0;
            resp_result <= '0;
        end else begin
            case (state)
                IDLE: begin
                    if (req_valid && req_ready) begin
                        case (req_opcode)
                            3'd2: begin
                                // Multi-cycle unsigned shift-and-add multiplication (WIDTH cycles)
                                op_b       <= req_a;
                                mul_acc    <= {{(WIDTH){1'b0}}, req_b};
                                iter_count <= '0;
                                state      <= MULTIPLY;
                            end

                            3'd3: begin
                                op_b <= req_b;
                                if (req_b == '0) begin
                                    resp_result <= '0;
                                    state       <= RESPONSE;
                                end else begin
                                    remainder  <= '0;
                                    dividend   <= req_a;
                                    quotient   <= '0;
                                    iter_count <= '0;
                                    state      <= DIVIDE;
                                end
                            end

                            3'd0: begin
                                resp_result <= {{(WIDTH){1'b0}}, req_a} + {{(WIDTH){1'b0}}, req_b};
                                state       <= RESPONSE;
                            end
                            3'd1: begin
                                resp_result <= {{(WIDTH){1'b0}}, req_a} - {{(WIDTH){1'b0}}, req_b};
                                state       <= RESPONSE;
                            end
                            3'd4: begin
                                resp_result <= {{(WIDTH){1'b0}}, (req_a & req_b)};
                                state       <= RESPONSE;
                            end
                            3'd5: begin
                                resp_result <= {{(WIDTH){1'b0}}, (req_a | req_b)};
                                state       <= RESPONSE;
                            end
                            3'd6: begin
                                resp_result <= {{(WIDTH){1'b0}}, (req_a ^ req_b)};
                                state       <= RESPONSE;
                            end
                            3'd7: begin
                                resp_result <= {{(WIDTH){1'b0}}, req_a} << (req_b % WIDTH);
                                state       <= RESPONSE;
                            end
                            default: begin
                                resp_result <= '0;
                                state       <= RESPONSE;
                            end
                        endcase
                    end
                end

                MULTIPLY: begin
                    mul_acc    <= mul_next;
                    iter_count <= iter_count + 1'b1;
                    if (iter_count == WIDTH - 1) begin
                        resp_result <= mul_next;
                        state       <= RESPONSE;
                    end
                end

                DIVIDE: begin
                    if (trial >= op_b) begin
                        remainder <= trial - op_b;
                        quotient  <= {quotient[WIDTH-2:0], 1'b1};
                        if (iter_count == WIDTH - 1) begin
                            resp_result[WIDTH-1:0]          <= {quotient[WIDTH-2:0], 1'b1};
                            resp_result[FULL_WIDTH-1:WIDTH] <= trial - op_b;
                            state                           <= RESPONSE;
                        end
                    end else begin
                        remainder <= trial;
                        quotient  <= {quotient[WIDTH-2:0], 1'b0};
                        if (iter_count == WIDTH - 1) begin
                            resp_result[WIDTH-1:0]          <= {quotient[WIDTH-2:0], 1'b0};
                            resp_result[FULL_WIDTH-1:WIDTH] <= trial;
                            state                           <= RESPONSE;
                        end
                    end
                    dividend   <= dividend << 1;
                    iter_count <= iter_count + 1'b1;
                end

                RESPONSE: begin
                    if (resp_ready)
                        state <= IDLE;
                end

                default: begin
                    state       <= IDLE;
                    resp_result <= '0;
                end
            endcase
        end
    end

    initial begin
        if (WIDTH != 8 && WIDTH != 16 && WIDTH != 32)
            $fatal(1, "execution_unit_iter_mul supports only WIDTH=8,16,32");
    end
endmodule
