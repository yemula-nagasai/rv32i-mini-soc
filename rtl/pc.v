`timescale 1ns/1ps
// pc.v - program counter register
// on reset PC = 0, otherwise PC takes next_pc every clock
module pc (
    input  wire        clk,
    input  wire        rst,        // synchronous, active high
    input  wire [31:0] next_pc,
    output reg  [31:0] pc_out
);
    always @(posedge clk) begin
        if (rst)
            pc_out <= 32'd0;
        else
            pc_out <= next_pc;
    end
endmodule
