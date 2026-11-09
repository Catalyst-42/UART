`timescale 1ns / 1ps

module SA_SAMP_TX (
    input clk,
    input rst,
    input uart_ce,
    input txct_r,
    output tx_ce
);

reg [3:0] cnt;

initial
    cnt <= 4'd0;

always@(posedge clk, posedge rst)
    if(rst)
        cnt <= 4'd0;
    else
        if(txct_r)
            cnt <= 4'd0;
        else if(uart_ce)
            cnt <= cnt + 1'b1;

assign tx_ce = uart_ce & cnt[3] & cnt[2] & cnt[1] & cnt[0];

endmodule