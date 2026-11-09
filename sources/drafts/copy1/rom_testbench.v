`timescale 1ns / 1ps


module rom_testbench;

	// Inputs
	reg [6:0] addr;

	// Outputs
	wire [7:0] data;

	// Instantiate the Unit Under Test (UUT)
	SA_ROM uut (
		.addr(addr),
		.data(data)
	);

	integer i;
	initial begin
		for (i = 0; i < 128; i = i + 1'b1)
			begin
				addr = i;
				#10;
			end
	end

endmodule

