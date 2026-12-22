`timescale 1ns/1ps
// alu_control.v - picks the exact ALU operation (codes match alu.v)
// uses alu_op from control.v plus funct3, funct7[5] and opcode[5]
module alu_control (
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire       funct7_b5,   // instr[30]: SUB vs ADD, SRA vs SRL
    input  wire       op_b5,       // instr[5]: 1 = R-type, 0 = I-type
    output reg  [3:0] alu_ctrl
);
    localparam ADD = 4'b0000, SUB = 4'b0001, AND_ = 4'b0010, OR_ = 4'b0011,
               XOR_ = 4'b0100, SLL = 4'b0101, SRL = 4'b0110, SRA = 4'b0111,
               SLT = 4'b1000, SLTU = 4'b1001;
    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = ADD;                      // load, store, LUI, AUIPC, JALR
            2'b01: begin                                // branches
                case (funct3)
                    3'b000, 3'b001: alu_ctrl = SUB;     // BEQ, BNE  -> use zero flag
                    3'b100, 3'b101: alu_ctrl = SLT;     // BLT, BGE
                    3'b110, 3'b111: alu_ctrl = SLTU;    // BLTU, BGEU
                    default:        alu_ctrl = SUB;
                endcase
            end
            2'b10: begin                                // R-type and I-type ALU
                case (funct3)
                    3'b000: alu_ctrl = (op_b5 && funct7_b5) ? SUB : ADD; // ADDI has no SUBI
                    3'b001: alu_ctrl = SLL;
                    3'b010: alu_ctrl = SLT;
                    3'b011: alu_ctrl = SLTU;
                    3'b100: alu_ctrl = XOR_;
                    3'b101: alu_ctrl = funct7_b5 ? SRA : SRL;
                    3'b110: alu_ctrl = OR_;
                    3'b111: alu_ctrl = AND_;
                endcase
            end
            default: alu_ctrl = ADD;
        endcase
    end
endmodule
