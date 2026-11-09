`timescale 1ns / 1ps

module SA_TX_FSM(
    input clk,
    input rst,
    input uart_ce,
    input tx_ce,
    input tx_rdy_t,
    input [7:0] tx_data_r,
    output reg txd,
    output reg txct_r,
    output reg tx_rdy_r
);

reg [7:0] tx_data;
reg tx_par_bit_rg;
reg [2:0] tx_data_ct;
reg [2:0] state;

initial
    begin
        tx_data <= 8'd0;
        tx_par_bit_rg <= 1'd0;
        tx_rdy_r <= 1'd1;
        tx_data_ct <= 3'd0;
        txd <= 1'd1;
        txct_r <= 1'd1;
        state <= 3'd0;
    end

always@(posedge clk, posedge rst)
    if(rst)
        begin
            tx_data <= 8'd0;
            tx_par_bit_rg <= 1'd0;
            tx_rdy_r <= 1'd1;
            tx_data_ct <= 3'd0;
            txd <= 1'd1;
            txct_r <= 1'd1;
            state <= 3'd0;
        end
    else
        case(state)
            3'd0:
                if(tx_rdy_t)
                    begin
                        tx_data <= tx_data_r;
                        tx_par_bit_rg <= 1'b0;
                        tx_rdy_r <= 1'b0;
                        if(uart_ce)
                            begin
                                txd <= 1'b0;
                                txct_r <= 1'b0;
                                state <= 3'd2;
                            end
                        else
                            state <= 3'd1;
                    end
            3'd1:
                if(uart_ce)
                    begin
                        txd <= 1'b0;
                        txct_r <= 1'b0;
                        state <= 3'd2;
                    end
            3'd2:
                if(tx_ce)
                    begin
                        txd <= tx_data[0];
                        tx_data <= {1'b0, tx_data[7:1]};
                        state <= 3'd3;
                    end
            3'd3:
                if(tx_ce)
                    begin
                        tx_data <= {1'b0, tx_data[7:1]};
                        tx_data_ct <= tx_data_ct + 1'b1;
                        if(tx_data_ct == 4'd7)
                            begin
                                txd <= tx_par_bit_rg;
                                state <= 3'd4;
                            end 
                        else
                            txd <= tx_data[0];
                    end
            3'd4:
                if(tx_ce)
                    begin
                        txd <= 1'b1;
                        state <= 3'd5;
                    end
            3'd5:
                if(tx_ce)
                    begin
                        tx_rdy_r <= 1'b1;
                        txct_r <= 1'b1;
								state <= 3'd0;
                    end
				default: state <= state;
        endcase

endmodule
