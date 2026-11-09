`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company:        Argon
// Engineer:       FPGA-Mechanic
//
// Create Date:    15:23:33 12/17/2013
// Design Name:    Any device with button
// Module Name:    MN_BTN_FLTR
// Target Devices: FPGA or CPLD
//////////////////////////////////////////////////////////////////////////////////

module MN_BTN_FLTR(
    input      CLK,                     // System Clock
    input      CE_1KHz,                 // CE
    input      BTN_IN,                  // Asynch. input from button
    input      RST,                     // Asynch. reset
    output     BTN_OUT                  // Filtered Output
    );

parameter [3:0] cNTR_WIDTH = 4;        // Internal counter width

// Internal signals declaration
reg [CNTR_WIDTH - 1:0] FLTR_CNT;
reg BTN_D, BTN_S1, BTN_S2;

// Main counter
always @ (posedge CLK, posedge RST)
    if (RST)
        FLTR_CNT <= {CNTR_WIDTH{1'b0}};
    else
        if (!(BTN_S1 ^ BTN_S2))              // If BTN_S1 = BTN_S2
            FLTR_CNT <= {CNTR_WIDTH{1'b0}};  // Return to zero
        else if (CE_1KHz)                    // Else if clock enable
            FLTR_CNT <= FLTR_CNT + 1;        // Increment

// Input synchronizer
always @ (posedge CLK, posedge RST)
    if (RST) begin
        BTN_D  <= 1'b0;
        BTN_S1 <= 1'b0;
    end
    else begin
        BTN_D  <= BTN_IN;
        BTN_S1 <= BTN_D;
    end

// Output register
always @ (posedge CLK, posedge RST)
    if (RST)
        BTN_S2 <= 1'b0;
    else if (&(FLTR_CNT) & CE_1KHz)
        BTN_S2 <= BTN_S1;

assign BTN_OUT = BTN_S2;

endmodule
