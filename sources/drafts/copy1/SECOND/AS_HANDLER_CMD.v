`timescale 1ps/1ps

module AS_HANDLER_CMD (
    input clk,
    input rst,
    input cmd_rdy_t,
    input [130:0] cmd_data_t,
    input res_rdy_r,
    input s_ex_ack,
    input [7:0] s_d_rd,
    output reg cmd_rdy_r,
    output reg res_rdy_t,
    output reg [80:0] res_data_t,
    output reg s_ex_req,
    output reg [43:0] s_addr,
    output reg [2:0] s_cmd,
    output reg [7:0] s_d_wr
);

reg [130:0] cmd_data;
reg [2:0]   state;
reg [63:0]  res_data;
reg [6:0]   start_addr, end_addr;

initial
    begin
        res_data <= 64'd0;
        cmd_data <= 131'd0;
        cmd_rdy_r <= 1'b1;
        res_rdy_t <= 1'b0;
        res_data_t <= 81'd0;
        s_ex_req <= 1'b0;
        s_addr <= 44'h0;
        s_cmd <= 3'd0;
        s_d_wr <= 8'd0;
        state <= 3'd0;
        start_addr <= 7'd0;
        end_addr <= 7'd0;
    end

always @(posedge clk, posedge rst)
    if(rst)
        begin
            cmd_data <= 131'd0;
            cmd_rdy_r <= 1'b1;
            res_rdy_t <= 1'b0;
            s_ex_req <= 1'b0;
            s_addr <= 44'h0;
            s_cmd <= 3'd0;
            s_d_wr <= 8'd0;
            state <= 3'd0;
        end
    else
        case (state)
            3'd0: //WDATA
                if(cmd_rdy_t)
                    begin
                        cmd_data <= cmd_data_t;
                        cmd_rdy_r <= 1'b0;
                        state <= 3'd1;
                    end 
                else
                    state <= state;
            3'd1: //ALZ
                case (cmd_data[130:128])
                    3'b100: 
                        begin
                            res_data <= cmd_data[23:12] + cmd_data[11:0];
                            res_rdy_t <= 1'b1;
                            state <= 3'd5;
                        end
                    3'b000:
                        begin
                            res_data <= cmd_data[127:64] * cmd_data[63:0];
                            res_rdy_t <= 1'b1;
                            state <= 3'd5;
                        end
                    3'b111:
                        begin
                            s_ex_req <= 1'b1;
                            s_addr <= cmd_data[51:8];
                            s_cmd <= 3'b001;
                            s_d_wr <= cmd_data[7:0];
                            state <= 3'd2;
                        end
                    3'b011, 3'b110:
                        begin
                            s_ex_req <= 1'b1;
                            s_addr <= cmd_data[51:8];
                            s_cmd <= 3'b100;
                            state <= 3'd3;
                        end
                    3'b001:
                        begin
                            s_ex_req <= 1'b1;
                            s_addr <= cmd_data[51:8];
                            s_cmd <= 3'b000;
                            s_d_wr <= cmd_data[7:0];
                            state <= 3'd2;
                        end
                    3'b010:
                        begin
                            res_rdy_t <= 1'b1;
                            state <= 3'd5;
                        end
                endcase
            3'd2: //WR
                if(s_ex_ack)
                    begin
                       res_rdy_t <= 1'b1;
                       s_ex_req <= 1'b0;
                       state <= 3'd5; 
                    end
                else
                    state <= state;
            3'd3: //IORD
                if(s_ex_ack)
                    begin
                        s_cmd <= 3'b000;
                        if(cmd_data[130:128] == 3'b011)
                            s_d_wr <= s_d_rd | cmd_data[7:0];
                        else
                            s_d_wr <= s_d_rd & ~cmd_data[7:0];
                        state <= 3'd4;
                    end
                else
                    state <= state;
            3'd4: //IOWR
                if(s_ex_ack)
                    begin
                        res_rdy_t <= 1'b1;
                        s_ex_req <= 1'b0;
                        state <= 3'd5;
                    end
                else
                    state <= state;
            3'd5: //TRANS
                if(res_rdy_r)
                    begin
                        res_rdy_t <= 1'b0;
                        cmd_rdy_r <= 1'b1;
                        state <= 3'd0;
                    end
                else
                    state <= state;
            default: 
                state <= state;
        endcase

always @(*)
    begin
        case(cmd_data[130:128])
            3'b100:
                begin
                    start_addr <= 7'd0;
                    end_addr <= 7'd13;
                end
            3'b000:
                begin
                    start_addr <= 7'd14;
                    end_addr <= 7'd27;
                end
            3'b111:
                begin
                    start_addr <= 7'd28;
                    end_addr <= 7'd41;
                end
            3'b011:
                begin
                    start_addr <= 7'd42;
                    end_addr <= 7'd55;
                end
            3'b110:
                begin
                    start_addr <= 7'd56;
                    end_addr <= 7'd70;
                end
            3'b001:
                begin
                    start_addr <= 7'd71;
                    end_addr <= 7'd85;
                end
            3'b010:
                begin
                    start_addr <= 7'd86;
                    end_addr <= 7'd101;
                end
        endcase
        res_data_t <= {cmd_data[130:128], start_addr, end_addr, res_data};
    end
endmodule