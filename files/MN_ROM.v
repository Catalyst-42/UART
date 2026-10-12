`timescale 1ns / 1ps

// ПЗУ сообщений: 128 слов по 8 бит (ASCII). Содержимое - в ROM.mem
module MN_ROM (
    input  [6:0] ADDR,
    output [7:0] DATA
);

reg [7:0] ROM0 [127:0];

initial $readmemh("ROM.mem", ROM0);

assign DATA = ROM0[ADDR];

endmodule
