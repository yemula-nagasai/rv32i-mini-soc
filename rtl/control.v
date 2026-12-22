`timescale 1ns/1ps
// control.v - main decoder: turns the opcode into datapath control signals
//
// alu_src_a : 00 = rs1, 01 = PC, 10 = zero
// alu_src_b : 0  = rs2, 1  = immediate
// result_src: 00 = ALU result, 01 = data memory, 10 = PC+4
// alu_op    : 00 = add, 01 = branch compare, 10 = use funct3/funct7
module control (
    input  wire [6:0] opcode,
    output reg        reg_write,
    output reg        mem_write,
    output reg        branch,
    output reg        jump,        // JAL
    output reg        jalr,        // JALR
    output reg  [1:0] alu_src_a,
    output reg        alu_src_b,
    output reg  [1:0] result_src,
    output reg  [1:0] alu_op
);
    localparam OP_R      = 7'b0110011,
               OP_IMM    = 7'b0010011,
               OP_LOAD   = 7'b0000011,
               OP_STORE  = 7'b0100011,
               OP_BRANCH = 7'b1100011,
               OP_JAL    = 7'b1101111,
               OP_JALR   = 7'b1100111,
               OP_LUI    = 7'b0110111,
               OP_AUIPC  = 7'b0010111;
    always @(*) begin
        // safe defaults: do nothing
        reg_write  = 1'b0;
        mem_write  = 1'b0;
        branch     = 1'b0;
        jump       = 1'b0;
        jalr       = 1'b0;
        alu_src_a  = 2'b00;
        alu_src_b  = 1'b0;
        result_src = 2'b00;
        alu_op     = 2'b00;
        case (opcode)
            OP_R: begin                      // add x1, x2, x3
                reg_write = 1'b1;
                alu_op    = 2'b10;
            end
 OP_IMM: begin                    // addi x1, x2, 5
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                alu_op    = 2'b10;
            end
            OP_LOAD: begin                   // lw x1, 8(x2)
                reg_write  = 1'b1;
                alu_src_b  = 1'b1;
                result_src = 2'b01;
            end
            OP_STORE: begin                  // sw x1, 8(x2)
                mem_write = 1'b1;
                alu_src_b = 1'b1;
            end
            OP_BRANCH: begin                 // beq x1, x2, label
                branch = 1'b1;
                alu_op = 2'b01;
            end
            OP_JAL: begin                    // jal x1, label
                reg_write  = 1'b1;
                jump       = 1'b1;
                result_src = 2'b10;
            end
            OP_JALR: begin                   // jalr x1, 0(x2)
                reg_write  = 1'b1;
                jalr       = 1'b1;
                alu_src_b  = 1'b1;
                result_src = 2'b10;
            end
            OP_LUI: begin                    // lui x1, 0x12345  -> 0 + imm
                reg_write = 1'b1;
                alu_src_a = 2'b10;
                alu_src_b = 1'b1;
            end
            OP_AUIPC: begin                  // auipc x1, 0x1    -> PC + imm
                reg_write = 1'b1;
                alu_src_a = 2'b01;
                alu_src_b = 1'b1;
            end
            default: ;                       // unknown opcode: all zeros
        endcase
    end
endmodule
