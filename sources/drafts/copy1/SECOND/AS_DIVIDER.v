module AS_DIVIDER #(parameter DETECT = 48000 )(
	input	CLK_48,
			RST,
	output CEO
);

reg [31:0] STATE;
reg ceo_data;
assign CEO = ceo_data;

initial begin
	STATE = 0;
	ceo_data = 1;
end

always @(posedge CLK_48, posedge RST)
	if (RST) begin 
		STATE <= {32{1'b0}};
		ceo_data <= 1;
	end
	else if (STATE == DETECT - 1) begin
		STATE <= {32{1'b0}};
		ceo_data <= 1;
	end
	else begin 
		STATE <= STATE + 1;
		ceo_data <= 0;
	end
endmodule
