`timescale 1ns / 1ps

module AS_WATCH_DOG(
	input clk,
	input RST,
	input ce,
	output reg N_ST
    );

initial N_ST = 1'b1;
always @(posedge clk, posedge RST)
	if (RST)N_ST <= 1'b0;
	else if (ce) N_ST <= ~N_ST;

endmodule
