`timescale 1ns/1ps
module tb_alu;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;
    integer errors = 0;
    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));
    // apply inputs, wait, compare with expected value
    task check(input [3:0] op, input [31:0] x, input [31:0] y, input [31:0] expected);
        begin
            alu_ctrl = op; a = x; b = y;
            #10;
            if (result !== expected) begin
                $display("FAIL op=%b a=%h b=%h got=%h exp=%h", op, x, y, result, expected);
                errors = errors + 1;
            end else
                $display("PASS op=%b a=%h b=%h result=%h", op, x, y, result);
        end
    endtask
    initial begin
        check(4'b0000, 32'd10,        32'd5,  32'd15);         // ADD
        check(4'b0001, 32'd10,        32'd5,  32'd5);          // SUB
        check(4'b0001, 32'd5,         32'd5,  32'd0);          // SUB -> zero flag
        check(4'b0010, 32'hF0F0F0F0,  32'h0FF00FF0, 32'h00F000F0); // AND
        check(4'b0011, 32'hF0F0F0F0,  32'h0F0F0F0F, 32'hFFFFFFFF); // OR
        check(4'b0100, 32'hFFFF0000,  32'h0F0F0F0F, 32'hF0F00F0F); // XOR
        check(4'b0101, 32'd1,         32'd4,  32'd16);         // SLL
        check(4'b0110, 32'h80000000,  32'd4,  32'h08000000);   // SRL (fills 0)
        check(4'b0111, 32'h80000000,  32'd4,  32'hF8000000);   // SRA (fills sign)
        check(4'b1000, 32'hFFFFFFFF,  32'd1,  32'd1);          // SLT: -1 < 1
        check(4'b1001, 32'hFFFFFFFF,  32'd1,  32'd0);          // SLTU: big number, not < 1
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule
