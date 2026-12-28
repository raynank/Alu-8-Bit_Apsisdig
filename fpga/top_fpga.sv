module top_fpga (
    input  logic       clk,
    input  logic       reset,
    input  logic       start,
    input  logic [7:0] A,
    input  logic [7:0] B,
    input  logic [2:0] opcode,
    output logic [7:0] result,
    output logic [3:0] flags,
    output logic       done
);

    design_alu u_alu (
        .clk    (clk),
        .reset  (reset),
        .start  (start),
        .A      (A),
        .B      (B),
        .opcode (opcode),
        .result (result),
        .flags  (flags),
        .done   (done)
    );

endmodule
