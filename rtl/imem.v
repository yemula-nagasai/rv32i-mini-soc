`timescale 1ns/1ps
// imem.v - instruction memory (read-only, word aligned)
// loaded from a hex file: one 32-bit instruction per line
module imem #(
    parameter DEPTH    = 1024,               // 1024 words = 4 KB
    parameter HEX_FILE = "program.hex"
)(
);
    input  wire [31:0] addr,                 // byte address from PC
    output wire [31:0] instr
    reg [31:0] mem [0:DEPTH-1];
    integer i;
    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            mem[i] = 32'h00000013;           // fill with NOP (addi x0,x0,0)
        $readmemh(HEX_FILE, mem);
    end
    assign instr = mem[addr[11:2]];          // drop the 2 byte-offset bits
endmodule
