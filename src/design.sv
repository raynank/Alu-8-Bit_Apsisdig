`timescale 1ns/1ps

module design_alu (
    input  logic clk, reset, start,
    input  logic [7:0] A, B,
    input  logic [2:0] opcode,
    output logic [7:0] result,
    output logic [3:0] flags,
    output logic done
);
    typedef enum logic [1:0] {IDLE, LOAD, EXECUTE, DONE} state_t;
    state_t state;
    logic [7:0] a_reg, b_reg, value, b_eff;
    logic [2:0] op_reg;
    logic sub, carry, overflow;
    logic [8:0] sum;

    // Satu rumus untuk ADD dan SUB.
    assign sub   = (op_reg == 3'd1);
    assign b_eff = sub ? ~b_reg : b_reg;
    assign sum   = {1'b0, a_reg} + {1'b0, b_eff} + {8'b0, sub};
    assign done  = (state == DONE);

    always_comb begin
        value = 0;
        carry = 0;
        overflow = 0;
        case (op_reg)
            3'd0, 3'd1: begin  // ADD, SUB
                value = sum[7:0];
                carry = sum[8];
                overflow = (a_reg[7] == b_eff[7]) && (value[7] != a_reg[7]);
            end
            3'd2: value = a_reg & b_reg;
            3'd3: value = a_reg | b_reg;
            3'd4: value = a_reg ^ b_reg;
            3'd5: value = ~a_reg;
            3'd6: {carry, value} = {a_reg, 1'b0};
            3'd7: {value, carry} = {1'b0, a_reg};
            default: value = 0;
        endcase
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            {a_reg, b_reg, op_reg} <= '0;
            {result, flags} <= '0;
        end else begin
            case (state)
                IDLE: if (start) state <= LOAD;
                LOAD: begin
                    {a_reg, b_reg, op_reg} <= {A, B, opcode};
                    state <= EXECUTE;
                end
                EXECUTE: begin
                    result <= value;
                    flags <= {(value == 0), carry, value[7], overflow};
                    state <= DONE;
                end
                default: state <= IDLE; // DONE kembali ke IDLE
            endcase
        end
    end
endmodule
