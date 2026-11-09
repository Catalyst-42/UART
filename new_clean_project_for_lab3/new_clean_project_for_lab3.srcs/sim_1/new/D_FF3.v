`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.10.2026 18:45:53
// Design Name: 
// Module Name: D_FF3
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

// Register for 3 bits
module D_FF3(
    input        clk_i,  // Clock
    input [2:0]  d_i,    // Data to store
    input        rst_i,  // Reset signal
    input        ce_i,   // Clock enabled
    output [2:0] q_o     // Trigger output
    );


// Submodule, plug register D_FF
// Connect one register for one input bit of q_o
D_FF q2(
    .clk_i(clk_i),
    .d_i(d_i[2]),
    .rst_i(rst_i),
    .ce_i(ce_i),
    .q_o(q_o[2])
);

D_FF q1(
    .clk_i(clk_i),
    .d_i(d_i[1]),
    .rst_i(rst_i),
    .ce_i(ce_i),
    .q_o(q_o[1])
);

D_FF q0(
    .clk_i(clk_i),
    .d_i(d_i[0]),
    .rst_i(rst_i),
    .ce_i(ce_i),
    .q_o(q_o[0])
);

// How to sequencially plug one logic to another 
// A -> B
wire net;
D_FF qa(
    .clk_i(clk_i),
    .d_i(d_i[2]),
    .rst_i(rst_i),
    .ce_i(ce_i),
    .q_o(net) // Plug to output
);
D_FF qb(
    .clk_i(clk_i),
    .d_i(net), // Plug net on input from B
    .rst_i(rst_i),
    .ce_i(ce_i),
    .q_o(q_o[2])
);

endmodule
