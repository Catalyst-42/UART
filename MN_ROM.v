`timescale lns / lps

module MN_ROM(
    input      [6:0] ADDR,
    output reg [7:0] DATA
);

reg [7:0] ROM [0:127];

initial begin
    $readmemh("ROM.h", ROM);
end

assign DATA = ROM[ADDR];

endmodule