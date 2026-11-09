`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.10.2026 18:57:39
// Design Name: 
// Module Name: RG_2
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

// Now lets create parametrized register on N bits
module RG_2 #(
    // Let's setup the number of bits for trigger
    parameter WIDTH = 3 // Setup default of 3
)

(
    input                clk_i,  // Clock
    input  [WIDTH - 1:0] d_i,    // Data to store
    input                rst_i,  // Reset signal
    input                ce_i,   // Clock enabled
    output [WIDTH - 1:0] q_o     // Trigger output
);

// usage
RG_2 #(
  .WIDTH(2) // setup parameter
) (
    .clk_i(clk_i),
    .d_i(d_i[2]),
    .rst_i(rst_i),
    .ce_i(ce_i),
    .q_o(q_o[2])
);


endmodule
