`timescale 1ns / 1ps

module AS_INFS_8B (
    input t_s_ex_req,
    input [43:0] t_s_addr,
    input [2:0] t_s_cmd,
    input [7:0] t_s_d_wr,
    input l1_s_ex_ack,
    input [7:0] l1_s_d_rd,
    input l2_s_ex_ack,
    input [7:0] l2_s_d_rd,
    output t_s_ex_ack,
    output [7:0] t_s_d_rd,
    output l1_s_ex_req,
    output l1_s_addr,
    output [2:0] l1_s_cmd,
    output [7:0] l1_s_d_wr,
    output l2_s_ex_req,
    output [4:0] l2_s_addr,
    output [2:0] l2_s_cmd,
    output [7:0] l2_s_d_wr
);

reg [1:0] en;

always@(*)
    begin
        casex ({t_s_cmd, t_s_addr})
            47'bx001010010110010010011000100001110101100111101x: en <= 2'b01;
            47'bx01111001100111100011101011111110100000110xxxxx: en <= 2'b10;
            default: en <= 2'b00;
        endcase
    end

assign l1_s_ex_req = en[0] & t_s_ex_req;
assign l2_s_ex_req = en[1] & t_s_ex_req;
assign l1_s_addr = t_s_addr[0];
assign l2_s_addr = t_s_addr[4:0];
assign l1_s_cmd = t_s_cmd;
assign l2_s_cmd = t_s_cmd;
assign l1_s_d_wr = t_s_d_wr;
assign l2_s_d_wr = t_s_d_wr;
assign t_s_ex_ack = (l1_s_ex_ack | ~en[0]) & (l2_s_ex_ack | ~en[1]);
assign t_s_d_rd = (l1_s_d_rd | ~({8{en[0]}})) & (l2_s_d_rd | ~({8{en[1]}}));

endmodule
