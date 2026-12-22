// tb_imm_gen.v - checks each immediate format with real encoded instructions
`timescale 1ns/1ps
module tb_imm_gen;
    reg  [31:0] instr;
    wire [31:0] imm;
    integer     errors = 0;
    imm_gen dut (.instr(instr), .imm(imm));
    task check(input [31:0] i, input [31:0] exp, input [8*24-1:0] name);
        begin
            instr = i; #10;
            if (imm !== exp) begin
                $display("FAIL %0s: instr=%h got=%h exp=%h", name, i, imm, exp);
                errors = errors + 1;
            end else
                $display("PASS %0s: imm=%h", name, imm);
        end
    endtask
    initial begin
        // encodings taken from the RISC-V assembler
        check(32'h00500093, 32'd5,         "addi x1,x0,5");
        check(32'hFFF00093, 32'hFFFFFFFF,  "addi x1,x0,-1");
        check(32'h00812203, 32'd8,         "lw x4,8(x2)");
        check(32'h00112623, 32'd12,        "sw x1,12(x2)");
        check(32'hFE208EE3, 32'hFFFFFFFC,  "beq x1,x2,-4");
        check(32'h123452B7, 32'h12345000,  "lui x5,0x12345");
        check(32'h008000EF, 32'd8,         "jal x1,+8");
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule
