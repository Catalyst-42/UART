`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.10.2026 18:25:03
// Design Name: 
// Module Name: D_FF
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments: test file to see how works the systems that depend on clock
// 
//////////////////////////////////////////////////////////////////////////////////

// Trigger
module D_FF(
    input      clk_i,  // Clock
    input      d_i,    // Data to store
    input      rst_i,  // Reset signal
    input      ce_i,   // Clock enabled
    output reg q_o     // Trigger output
);

// clk_i cuz depends by signal change (possage = positive front)
// Second arg used to make async reset
always@(posedge clk_i, posedge rst_i) 
    // =  is block assign used in combination logic
    // <= in memory used unblocking assign
    
    // Check reset logic
    if (rst_i)
        q_o <= 0;
        
    // Check setup data logic only if clock enabled
    else if (ce_i)
        q_o <= d_i; 
    
endmodule
