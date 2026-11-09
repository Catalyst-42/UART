`timescale 1ns / 1ps

module AS_BTN_FLTR(
	input      CLK,
	input      CE,
	input      BTN_IN,
	input      RST,
	output     BTN_OUT,
	output reg BTN_CEO 
);

parameter [3:0] CNTR_WIDTH = 3;

reg [CNTR_WIDTH - 1:0] FLTR_CNT;
reg BTN_D, BTN_S1, BTN_S2;

initial
	FLTR_CNT <= 3'd0;

always @ (posedge CLK, posedge RST)
	if(RST) FLTR_CNT <= {CNTR_WIDTH{1'b0}};
	else if(!(BTN_S1 ^ BTN_S2))
		FLTR_CNT <= {CNTR_WIDTH{1'b0}};
	else if(CE)
		FLTR_CNT <= FLTR_CNT + 1;

always @ (posedge CLK, posedge RST)
	if(RST) begin
		BTN_D  <= 1'b0;
		BTN_S1 <= 1'b0;
	end
	else begin
		BTN_D  <= BTN_IN;
		BTN_S1 <= BTN_D;
	end


always @ (posedge CLK, posedge RST)
	if(RST) BTN_S2 <= 1'b0;
	else if(&(FLTR_CNT) & CE) BTN_S2 <= BTN_S1;


always @ (posedge CLK, posedge RST)
	if(RST) BTN_CEO <= 1'b0;
	else BTN_CEO <= &(FLTR_CNT) & CE & BTN_S1;

assign BTN_OUT = BTN_S2;

endmodule
