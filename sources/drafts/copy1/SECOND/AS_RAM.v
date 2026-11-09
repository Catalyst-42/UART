`timescale 1ps/1ps

module AS_RAM (
    input clk,
    input s_ex_req,
    input [4:0] s_addr,
    input [2:0] s_cmd,
    input [7:0] s_d_wr,
    input [4:0] addr,
    output reg s_ex_ack,
    output reg [7:0] s_d_rd,
    output reg [7:0] data
);

reg [7:0] ram [0:31];
integer i;

initial
    begin
        s_ex_ack <= 1'b1;
        s_d_rd <= 8'd0;
        data <= 8'd0;
        for(i = 0; i < 32; i = i + 1)
            ram[i] <= 8'd0;
    end

always @(posedge clk) 
    begin
			  if(s_cmd == 3'b001 & s_ex_req)
					ram[s_addr] <= s_d_wr;
		
			s_d_rd <= ram[s_addr];
			data <= ram[addr];
		
    end

    
endmodule