`timescale 1ps/1ps

module AS_ANALYZER (
    input clk,
    input rst,
    input rx_data_en,
    input [7:0] rx_data_r,
    input hex_flg,
    input [3:0] dc_ascii_hex,
    input cmd_rdy_r,
    output reg [7:0] ascii_data,
    output reg cmd_rdy_t,
    output reg [130:0] cmd_data_t
);

reg opr2_flg;
reg [5:0] state;
reg [4:0] data_ct;
reg [2:0] cmd_buf;
reg [4:0] end_ct;

initial
    begin
        opr2_flg <= 1'b0;
        cmd_rdy_t <= 1'b0;
        cmd_data_t <= 131'd0;
        data_ct <= 4'd0;
        state <= 6'd0;
        cmd_buf <= 3'b010;
    end

always @(posedge clk, posedge rst)
    if (rst)
        begin
            opr2_flg <= 1'b0;
            cmd_rdy_t <= 1'b0;
            cmd_data_t <= 131'd0;
            data_ct <= 4'd0;
            state <= 6'd0;
            cmd_buf <= 3'b010;
        end
    else
        case (state)
            6'd0: //IDLE
                if (rx_data_en)
                    case (rx_data_r)
                        8'h41: state <= 6'd1; //A
                        8'h4d: state <= 6'd6; //M
                        8'h57: state <= 6'd10; //W
                        8'h4f: state <= 6'd15; //O
                        8'h4c: state <= 6'd17; //L 
                        default:
                            begin 
                                cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                                cmd_rdy_t <= 1'b1;
                                state <= 6'd23;
                            end
                    endcase
                else
                    state <= state;
            6'd1: //D
                if(rx_data_en)
                    if(rx_data_r == 8'h44) 
                        state <= 6'd2;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd2: //D
                if(rx_data_en)
                    if(rx_data_r == 8'h44) 
                        state <= 6'd3;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd3: //1
                if(rx_data_en)
                    if(rx_data_r == 8'h31) 
                        state <= 6'd4;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd4: //2
                if(rx_data_en)
                    if(rx_data_r == 8'h32) 
                        begin
                            state <= 6'd5;
                            cmd_buf <= 3'b100;
                        end
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd5: //space
                if(rx_data_en)
                    if(rx_data_r == 8'h20) 
                        begin
                            cmd_data_t <= {cmd_buf, cmd_data_t[127:0]};
                            state <= 6'd19;
                        end
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd6: //U
                if(rx_data_en)
                    if(rx_data_r == 8'h55) 
                        state <= 6'd7;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd7: //L
                if(rx_data_en)
                    if(rx_data_r == 8'h4c) 
                        state <= 6'd8;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd8: //6
                if(rx_data_en)
                    if(rx_data_r == 8'h36) 
                        state <= 6'd9;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd9: //4
                if(rx_data_en)
                    if(rx_data_r == 8'h34) 
                        begin
                            state <= 6'd5;
                            cmd_buf <= 3'b000;
                        end
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd10: //R
                if(rx_data_en)
                    if(rx_data_r == 8'h52) 
                        begin
                            state <= 6'd11;
                            cmd_buf <= 3'b111;
                        end
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd11: //4
                if(rx_data_en)
                    if(rx_data_r == 8'h34) 
                        state <= 6'd12;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd12: //4
                if(rx_data_en)
                    if(rx_data_r == 8'h34) 
                        state <= 6'd13;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd13: //_
                if(rx_data_en)
                    if(rx_data_r == 8'h5f) 
                        state <= 6'd14;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd14: //8
                if(rx_data_en)
                    if(rx_data_r == 8'h38) 
                        begin
                            state <= 6'd5;
                        end
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd15: //N or F
                if(rx_data_en)
                    if(rx_data_r == 8'h4E) //N
                        begin
                            state <= 6'd11;
                            cmd_buf <= 3'b011;
                        end
                    else if (rx_data_r == 8'h46) //F
                        state <= 6'd16;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
            6'd16: //F
                if(rx_data_en)
                    if(rx_data_r == 8'h46) 
                        begin
                            state <= 6'd11;
                            cmd_buf <= 3'b110;
                        end
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd17: //E
                if(rx_data_en)
                    if(rx_data_r == 8'h45) 
                        state <= 6'd18;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd18: //D
                if(rx_data_en)
                    if(rx_data_r == 8'h44) 
                        begin
                            state <= 6'd11;
                            cmd_buf <= 3'b001;
                        end
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd19: //SPOPR
                if(rx_data_en)
                    if(hex_flg)
                        begin
                            cmd_data_t <= {cmd_data_t[130:128], cmd_data_t[123:0], dc_ascii_hex};
                            data_ct <= data_ct + 1'b1;
                            state <= 6'd20;
                        end
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd20: //ROPR
                if(rx_data_en)
                    if(hex_flg)
                        begin
                            cmd_data_t <= {cmd_data_t[130:128], cmd_data_t[123:0], dc_ascii_hex};
                            if(data_ct == end_ct)
                                begin
                                    data_ct <= 4'd0;
                                    state <= 6'd21;
                                end
                            else
                                data_ct <= data_ct + 1'b1;
                        end
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd21: //EROPR
                if(rx_data_en)
                    if(~opr2_flg & rx_data_r == 8'h20)
                        begin
                            opr2_flg <= 1'b1;
                            state <= 6'd19;
                        end
                    else if(opr2_flg & rx_data_r == 8'h0d)
                        state <= 6'd22;
                    else
                        begin 
                            cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                            cmd_rdy_t <= 1'b1;
                            state <= 6'd23;
                        end
                else
                    state <= state;
            6'd22: //ERCMD
                if(rx_data_en)
                    begin
                        cmd_rdy_t <= 1'b1;
                        if(rx_data_r == 8'h0a)
                            state <= 6'd23;
                        else
                            begin
                                cmd_data_t <= {3'b010, cmd_data_t[127:0]};
                                state <= 6'd23;
                            end
                    end
                else
                    state <= state;
            6'd23: //TRANS
                if (cmd_rdy_r) 
                    begin
                        cmd_rdy_t <= 1'b0;
                        opr2_flg <= 1'b0;
                        state <= 6'd0;
                    end
					 else state <= state;
            default: state <= state;
        endcase

always @(*)
    begin
        ascii_data <= rx_data_r;
        case ({opr2_flg, cmd_data_t[130:128]})
            4'b0100, 4'b1100: end_ct <= 5'd2;
            4'b0000, 4'b1000: end_ct <= 5'd15;
            4'b0111, 4'b0011, 4'b0110, 4'b0001: end_ct <= 5'd10;
            4'b1111, 4'b1011, 4'b1110, 4'b1001: end_ct <= 5'd1;
            default: end_ct <= 5'd0;
        endcase
    end

endmodule