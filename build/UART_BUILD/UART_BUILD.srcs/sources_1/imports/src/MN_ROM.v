`timescale 1ns / 1ps

module MN_ROM(
    input       [6:0] ADDR,
    output wire [7:0] DATA
);

reg [7:0] ROM [0:127];

initial begin
    $readmemh("ROM.mem", ROM);
end

assign DATA = ROM[ADDR];

endmodule
