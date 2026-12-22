// tb_mem_pc.v - checks pc.v, imem.v and dmem.v
`timescale 1ns/1ps
module tb_mem_pc;
    reg         clk = 0, rst = 1;
    reg  [31:0] next_pc;
    wire [31:0] pc_out, instr;
    reg         we;
    reg  [2:0]  funct3;
    reg  [31:0] addr, wd;
    wire [31:0] rd;
Page 20
RV32I Mini-SoC - Week 1 guide
RV32I Mini-SoC - Week 1 guide Page 21
    integer errors = 0;
    always #5 clk = ~clk;
    pc   u_pc   (.clk(clk), .rst(rst), .next_pc(next_pc), .pc_out(pc_out));
    imem #(.HEX_FILE("test_imem.hex")) u_imem (.addr(pc_out), .instr(instr));
    dmem u_dmem (.clk(clk), .we(we), .funct3(funct3), .addr(addr), .wd(wd), .rd(rd));
    task check(input [31:0] got, input [31:0] exp, input [8*16-1:0] name);
        begin
            if (got !== exp) begin
                $display("FAIL %0s: got=%h exp=%h", name, got, exp);
                errors = errors + 1;
            end else
                $display("PASS %0s: %h", name, got);
        end
    endtask
    task store(input [2:0] f3, input [31:0] ad, input [31:0] data);
        begin
            @(negedge clk); we = 1; funct3 = f3; addr = ad; wd = data;
            @(negedge clk); we = 0;
        end
    endtask
    initial begin
        we = 0; funct3 = 3'b010; addr = 0; wd = 0; next_pc = 0;
        // ---- PC + instruction memory ---
        @(negedge clk); rst = 0;
        next_pc = 32'd4;
        @(negedge clk);
        check(pc_out, 32'd4,         "PC = 4");
        check(instr,  32'h00A00113,  "imem[1]");
        next_pc = 32'd8;
        @(negedge clk);
        check(instr,  32'h002081B3,  "imem[2]");
        // ---- data memory ---
        store(3'b010, 32'd0, 32'h8899AABB);           // SW
        funct3 = 3'b010; #1; check(rd, 32'h8899AABB, "LW");
        funct3 = 3'b000; #1; check(rd, 32'hFFFFFFBB, "LB sign-ext");
        funct3 = 3'b100; #1; check(rd, 32'h000000BB, "LBU zero-ext");
        funct3 = 3'b001; #1; check(rd, 32'hFFFFAABB, "LH sign-ext");
        funct3 = 3'b101; #1; check(rd, 32'h0000AABB, "LHU zero-ext");
        store(3'b000, 32'd4, 32'h00000055);           // SB
        funct3 = 3'b010; addr = 32'd4; #1;
        check(rd, 32'h00000055, "SB then LW");
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule
