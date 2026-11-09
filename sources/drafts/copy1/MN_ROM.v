`timescale 1ns / 1ps

module SA_ROM (
    input [6:0] addr,
    output [7:0] data
);

reg [7:0] rom [0:127];

initial
    $readmemh("rom.mem", rom);

assign data = rom[addr];

endmodule
