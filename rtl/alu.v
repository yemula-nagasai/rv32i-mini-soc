`timescale 1ns/1ps
// alu.v - RV32I ALU
// alu_ctrl selects the operation; zero=1 when result is 0 (used for BEQ/BNE)
module alu (
    input  wire [31:0] a,          // operand 1 (rs1)
    input  wire [31:0] b,          // operand 2 (rs2 or immediate)
    input  wire [3:0]  alu_ctrl,   // operation select from control unit
    output reg  [31:0] result,
    output wire        zero
);
    // operation codes
    localparam ADD  = 4'b0000,
               SUB  = 4'b0001,
               AND_ = 4'b0010,
               OR_  = 4'b0011,
               XOR_ = 4'b0100,
               SLL  = 4'b0101,   // shift left logical
               SRL  = 4'b0110,   // shift right logical (fill 0)
               SRA  = 4'b0111,   // shift right arithmetic (fill sign bit)
               SLT  = 4'b1000,   // set less than (signed)
               SLTU = 4'b1001;   // set less than (unsigned)
    always @(*) begin
        case (alu_ctrl)
            ADD  : result = a + b;
            SUB  : result = a - b;
            AND_ : result = a & b;
            OR_  : result = a | b;
            XOR_ : result = a ^ b;
            SLL  : result = a << b[4:0];             // RV32 uses only lower 5 bits
            SRL  : result = a >> b[4:0];
            SRA  : result = $signed(a) >>> b[4:0];
            SLT  : result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            SLTU : result = (a < b) ? 32'd1 : 32'd0;
            default: result = 32'd0;
        endcase
    end
    assign zero = (result == 32'd0);
endmodule
