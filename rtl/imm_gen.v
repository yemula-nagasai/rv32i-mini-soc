`timescale 1ns/1ps
// imm_gen.v - builds the 32-bit sign-extended immediate from an instruction
// The format (I/S/B/U/J) is chosen from the opcode
module imm_gen (
    input  wire [31:0] instr,
    output reg  [31:0] imm
);
    wire [6:0] opcode = instr[6:0];
    localparam OP_LOAD   = 7'b0000011,
               OP_IMM    = 7'b0010011,
               OP_JALR   = 7'b1100111,
               OP_STORE  = 7'b0100011,
               OP_BRANCH = 7'b1100011,
               OP_LUI    = 7'b0110111,
               OP_AUIPC  = 7'b0010111,
               OP_JAL    = 7'b1101111;
    always @(*) begin
        case (opcode)
            // I-type: imm[11:0] = instr[31:20]
            OP_LOAD, OP_IMM, OP_JALR:
                imm = {{20{instr[31]}}, instr[31:20]};
            // S-type: imm[11:5] = instr[31:25], imm[4:0] = instr[11:7]
            OP_STORE:
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            // B-type: imm[12|10:5|4:1|11], bit 0 is always 0
            OP_BRANCH:
                imm = {{19{instr[31]}}, instr[31], instr[7],
                       instr[30:25], instr[11:8], 1'b0};
            // U-type: upper 20 bits, lower 12 bits are 0
            OP_LUI, OP_AUIPC:
                imm = {instr[31:12], 12'b0};
            // J-type: imm[20|10:1|11|19:12], bit 0 is always 0
            OP_JAL:
                imm = {{11{instr[31]}}, instr[31], instr[19:12],
                       instr[20], instr[30:21], 1'b0};
            default:
                imm = 32'd0;
        endcase
    end
