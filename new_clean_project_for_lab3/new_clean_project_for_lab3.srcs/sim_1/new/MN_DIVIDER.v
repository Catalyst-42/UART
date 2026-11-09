`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.10.2026 19:13:25
// Design Name: 
// Module Name: MN_DIVIDER
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module MN_DIVIDER #(
    parameter DIV_VALUE = 100000
)(
    input CLK,
    input RST,
    output CEO
);

reg [$clog2(DIV_VALUE) - 1:0] cnt;

always@(posedge CLK, posedge RST)
    if (RST)
        cnt <= 0;
    else if (cnt == DIV_VALUE - 1)
        cnt <= 0;
    else
        cnt <= cnt + 1;
    
assign CEO = cnt == 0;

endmodule
