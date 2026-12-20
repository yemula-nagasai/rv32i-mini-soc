`timescale 1ns/1ps
module tb_regfile;
    reg         clk = 0;
    reg         we;
    reg  [4:0]  rs1, rs2, rd;
    reg  [31:0] wd;
    wire [31:0] rd1, rd2;
    integer     errors = 0;
    regfile dut (.clk(clk), .we(we), .rs1(rs1), .rs2(rs2), .rd(rd),
                 .wd(wd), .rd1(rd1), .rd2(rd2));
    always #5 clk = ~clk;   // 100 MHz clock
    task write_reg(input [4:0] addr, input [31:0] data);
        begin
            @(negedge clk);
            we = 1; rd = addr; wd = data;
            @(negedge clk);
            we = 0;
        end
    endtask
    task check(input [31:0] got, input [31:0] exp, input [8*20-1:0] name);
        begin
            if (got !== exp) begin
                $display("FAIL %0s: got=%h exp=%h", name, got, exp);
                errors = errors + 1;
            end else
                $display("PASS %0s: %h", name, got);
        end
    endtask
    initial begin
        we = 0; rs1 = 0; rs2 = 0; rd = 0; wd = 0;
        write_reg(5'd1,  32'hDEADBEEF);
        write_reg(5'd31, 32'h12345678);
        write_reg(5'd0,  32'hFFFFFFFF);     // must be ignored
        rs1 = 5'd1;  rs2 = 5'd31; #1;
        check(rd1, 32'hDEADBEEF, "x1");
        check(rd2, 32'h12345678, "x31");
        rs1 = 5'd0; #1;
        check(rd1, 32'd0, "x0 stays 0");
        write_reg(5'd1, 32'h00000005);      // overwrite
        rs1 = 5'd1; #1;
        check(rd1, 32'h00000005, "x1 overwrite");
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule
