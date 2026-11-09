`timescale 1ns / 1ps

module AS_SYNC_RST(
	input SYS_NRST,
	input clk,
	output RST
    );

reg [1:0] RST_SYNC;
assign RST = RST_SYNC[1];
always @(posedge clk, negedge SYS_NRST)
	if (~SYS_NRST) RST_SYNC <= 2'b11;
	else RST_SYNC <= {RST_SYNC[0], 1'b0};

endmodule
