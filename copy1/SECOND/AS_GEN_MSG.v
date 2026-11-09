`timescale 1ps/1ps

module AS_GEN_MSG (
    input clk,
    input rst,
    input tx_rdy_r,
    input res_rdy_t,
    input [80:0] res_data_r,
    input [7:0] dc_ascii_data,
    input [7:0] data,
    output reg tx_rdy_t,
    output reg [7:0] tx_data_t,
    output reg res_rdy_r,
    output reg [3:0] hex_data,
    output reg [6:0] addr
);

reg [3:0] res_ct, ct_mx;
reg [2:0] state;
reg [6:0] end_addr;
reg [63:0] res_data;
reg res_flg;

initial 
    begin
        tx_rdy_t <= 1'b0;
        tx_data_t <= 8'd0;
        res_rdy_r <= 1'b1;
        res_ct <= 4'd0;
        addr <= 7'd0;
        end_addr <= 7'd0;
        res_data <= 64'd0;
        res_flg <= 1'b0;
        state <= 3'b0;
    end

always @(posedge clk, posedge rst)
    if(rst)
        begin
            tx_rdy_t <= 1'b0;
            tx_data_t <= 8'd0;
            res_rdy_r <= 1'b1;
            res_ct <= 4'd0;
            addr <= 7'd0;
            end_addr <= 7'd0;
            res_data <= 64'd0;
            res_flg <= 1'b0;
            state <= 3'b0;
        end
    else
        case (state)
            3'd0: //IDLE
                if(res_rdy_t)
                    begin
                        res_rdy_r <= 1'b0;
                        addr <= res_data_r[77:71];
                        end_addr <= res_data_r[70:64];
                        res_data <= res_data_r[63:0];
                        res_flg <= (res_data_r[80:78] == 3'b100) | (res_data_r[80:78] == 3'b000);
                        res_ct <= ct_mx;
                        state <= 3'd1;
                    end 
                else
                    state <= state;
            3'd1: //TRES
                begin
                    tx_data_t <= data;
                    tx_rdy_t <= 1'b1;
                    addr <= addr + 1'b1;
                    state <= 3'd2;
                end
            3'd2: //TMEM
                if(tx_rdy_r)
                    if(addr == end_addr + 1'b1)
                        if(res_flg)
                            begin
                                res_flg <= 1'b0;
                                tx_data_t <= dc_ascii_data;
                                res_ct <= res_ct + 1'b1;
                                state <= 3'd3;
                            end
                        else
                            begin
                                tx_data_t <= 8'h0d;
                                state <= 3'd4;
                            end
                    else
                        begin
                            tx_data_t <= data;
                            addr <= addr + 1'b1;
                        end
                else
                    state <= state;
            3'd3: //TDT
                if(tx_rdy_r)
                    if(~|res_ct)
                        begin
                            tx_data_t <= 8'h0d;
                            state <= 3'd4;
                        end
                    else
                        begin
                            tx_data_t <= dc_ascii_data;
                            res_ct <= res_ct + 1'b1;
                        end
                else
                    state <= state;
            3'd4: //TCR
                if(tx_rdy_r)
                    begin
                        tx_data_t <= 8'h0a;
                        state <= 3'd5;
                    end
                else
                    state <= state;
            3'd5: //TLF
                if(tx_rdy_r)
                    begin
                        tx_rdy_t <= 1'b0;
                        res_rdy_r <= 1'b1;
                        state <= 3'd0;
                    end
                else
                    state <= state;
            default: 
                state <= state;
        endcase

always @(*)
    begin
        case (res_ct)
            4'd0: hex_data <= res_data[63:60]; 
            4'd1: hex_data <= res_data[59:56]; 
            4'd2: hex_data <= res_data[55:52]; 
            4'd3: hex_data <= res_data[51:48]; 
            4'd4: hex_data <= res_data[47:44]; 
            4'd5: hex_data <= res_data[43:40]; 
            4'd6: hex_data <= res_data[39:36]; 
            4'd7: hex_data <= res_data[35:32]; 
            4'd8: hex_data <= res_data[31:28]; 
            4'd9: hex_data <= res_data[27:24]; 
            4'd10: hex_data <= res_data[23:20]; 
            4'd11: hex_data <= res_data[19:16]; 
            4'd12: hex_data <= res_data[15:12]; 
            4'd13: hex_data <= res_data[11:8]; 
            4'd14: hex_data <= res_data[7:4]; 
            4'd15: hex_data <= res_data[3:0]; 
        endcase

        if(res_data_r[80:78] == 3'b100)
            ct_mx <= 4'b1101;
        else
            ct_mx <= 4'b0000;
    end

endmodule