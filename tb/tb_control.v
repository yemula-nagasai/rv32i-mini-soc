// tb_control.v - checks control.v and alu_control.v together
`timescale 1ns/1ps
module tb_control;
    reg  [6:0] opcode;
    wire       reg_write, mem_write, branch, jump, jalr, alu_src_b;
    wire [1:0] alu_src_a, result_src, alu_op;
    reg  [2:0] funct3;
    reg        funct7_b5;
    wire [3:0] alu_ctrl;
    integer errors = 0;
    control u_ctrl (.opcode(opcode), .reg_write(reg_write), .mem_write(mem_write),
                    .branch(branch), .jump(jump), .jalr(jalr), .alu_src_a(alu_src_a),
                    .alu_src_b(alu_src_b), .result_src(result_src), .alu_op(alu_op));
    alu_control u_aluc (.alu_op(alu_op), .funct3(funct3), .funct7_b5(funct7_b5),
                        .op_b5(opcode[5]), .alu_ctrl(alu_ctrl));
    // expected = {reg_write, mem_write, branch, jump, jalr, alu_src_a, alu_src_b, result_src}
    task check_ctrl(input [6:0] op, input [9:0] exp, input [8*8-1:0] name);
        reg [9:0] got;
        begin
            opcode = op; #10;
            got = {reg_write, mem_write, branch, jump, jalr, alu_src_a, alu_src_b, result_src};
            if (got !== exp) begin
                $display("FAIL %0s: got=%b exp=%b", name, got, exp);
                errors = errors + 1;
            end else
                $display("PASS %0s: %b", name, got);
        end
    endtask
    task check_alu(input [6:0] op, input [2:0] f3, input f7, input [3:0] exp, input [8*6-1:0] name);
        begin
            opcode = op; funct3 = f3; funct7_b5 = f7; #10;
            if (alu_ctrl !== exp) begin
                $display("FAIL %0s: alu_ctrl=%b exp=%b", name, alu_ctrl, exp);
                errors = errors + 1;
            end else
                $display("PASS %0s: alu_ctrl=%b", name, alu_ctrl);
        end
    endtask
    initial begin
        funct3 = 0; funct7_b5 = 0;
        //                         rw mw br j jr  a   b  res
        check_ctrl(7'b0110011, 10'b1_0_0_0_0_00_0_00, "R-type");
        check_ctrl(7'b0010011, 10'b1_0_0_0_0_00_1_00, "I-type");
        check_ctrl(7'b0000011, 10'b1_0_0_0_0_00_1_01, "LOAD");
        check_ctrl(7'b0100011, 10'b0_1_0_0_0_00_1_00, "STORE");
        check_ctrl(7'b1100011, 10'b0_0_1_0_0_00_0_00, "BRANCH");
        check_ctrl(7'b1101111, 10'b1_0_0_1_0_00_0_10, "JAL");
        check_ctrl(7'b1100111, 10'b1_0_0_0_1_00_1_10, "JALR");
        check_ctrl(7'b0110111, 10'b1_0_0_0_0_10_1_00, "LUI");
        check_ctrl(7'b0010111, 10'b1_0_0_0_0_01_1_00, "AUIPC");
        check_alu(7'b0110011, 3'b000, 1'b0, 4'b0000, "ADD");
        check_alu(7'b0110011, 3'b000, 1'b1, 4'b0001, "SUB");
        check_alu(7'b0010011, 3'b000, 1'b1, 4'b0000, "ADDI");   // must NOT become SUB
        check_alu(7'b0010011, 3'b101, 1'b1, 4'b0111, "SRAI");
        check_alu(7'b0110011, 3'b111, 1'b0, 4'b0010, "AND");
        check_alu(7'b1100011, 3'b000, 1'b0, 4'b0001, "BEQ");
        check_alu(7'b1100011, 3'b110, 1'b0, 4'b1001, "BLTU");
        check_alu(7'b0000011, 3'b010, 1'b0, 4'b0000, "LW");
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule
