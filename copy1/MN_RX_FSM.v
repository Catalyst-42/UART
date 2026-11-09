`timescale 1ns / 1ps

module SA_RX_FSM(
    input rxd_rg,
    input clk,
    input rst,
    input rx_ce,
    output reg rxct_r, 
    output reg rx_data_en,
    output reg [7:0] rx_data_t
);

reg [2:0] state;
reg [2:0] rx_data_ct;

initial
    begin
        state <= 3'd0;
        rx_data_en <= 1'd0;
        rx_data_t <= 10'd0;
        rx_data_ct <= 3'd0;
        rxct_r <= 1'd0;
    end

always@(posedge clk, posedge rst)
    if (rst)
        begin
            rx_data_en <= 1'd0;
            rx_data_t <= 10'd0;
            rx_data_ct <= 3'd0;
            rxct_r <= 1'd0;
        end
    else
        case (state)
            3'd0:
                begin
                    if (~rxd_rg)
                        begin
                            rx_data_en <= 1'b0;
                            rxct_r <= 1'b0;
                            state <= 3'd1;
                        end
                    else
                        rx_data_en <= 1'b0;
                end
            3'd1:
                if(rx_ce & rxd_rg)
                    begin
                        rxct_r <= 1'b1;
                        state <= 3'd0;
                    end
                else if (rx_ce & ~rxd_rg)
                    state <= 3'd2;
            3'd2:
                if(rx_ce)
                    begin
                        rx_data_t[7:0] <= {rxd_rg, rx_data_t[7:1]};
                        rx_data_ct <= rx_data_ct + 1'b1;
                        if(rx_data_ct == 4'h7)
                            state <= 3'd3;
                    end
            3'd3:
                if(rx_ce)
                    begin
                        state <= 3'd4;
                    end
            3'd4:
                if(rx_ce & rxd_rg)
                    begin
                        state <= 3'd0;
                        rx_data_en <= 1'b1;
                        rxct_r <= 1'b1;
                    end
                else if(rx_ce & ~rxd_rg)
                    begin
                        state <= 3'd5;
                    end
            3'd5:
                if(rxd_rg)
                    begin
                        state <= 3'd0;
                        rx_data_en <= 1'b1;
                        rxct_r <= 1'b1;
                    end
        endcase

endmodule
