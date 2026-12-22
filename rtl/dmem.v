`timescale 1ns/1ps
// dmem.v - data memory, byte addressable, 4 KB
// supports LB/LH/LW/LBU/LHU and SB/SH/SW using funct3
// little-endian: lowest address holds the lowest byte
module dmem (
    input  wire        clk,
    input  wire        we,
    input  wire [2:0]  funct3,
    input  wire [31:0] addr,
    input  wire [31:0] wd,
    output reg  [31:0] rd
);
    reg [7:0] mem [0:4095];
    wire [11:0] a = addr[11:0];
    integer i;
    initial begin
        for (i = 0; i < 4096; i = i + 1)
            mem[i] = 8'd0;
    end
    // write on clock edge
    always @(posedge clk) begin
        if (we) begin
            case (funct3)
                3'b000: mem[a] <= wd[7:0];                         // SB
                3'b001: begin                                      // SH
                    mem[a]   <= wd[7:0];
                    mem[a+1] <= wd[15:8];
                end
                3'b010: begin                                      // SW
                    mem[a]   <= wd[7:0];
                    mem[a+1] <= wd[15:8];
                    mem[a+2] <= wd[23:16];
                    mem[a+3] <= wd[31:24];
                end
                default: ;
            endcase
        end
    end
    // combinational read
    always @(*) begin
        case (funct3)
            3'b000: rd = {{24{mem[a][7]}}, mem[a]};                // LB  (sign extend)
            3'b001: rd = {{16{mem[a+1][7]}}, mem[a+1], mem[a]};    // LH  (sign extend)
            3'b010: rd = {mem[a+3], mem[a+2], mem[a+1], mem[a]};   // LW
            3'b100: rd = {24'd0, mem[a]};                          // LBU (zero extend)
            3'b101: rd = {16'd0, mem[a+1], mem[a]};                // LHU (zero extend)
            default: rd = 32'd0;
        endcase
    end
endmodule
