`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    13:48:22 05/04/2025 
// Design Name: 
// Module Name:    AS_TOP 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module AS_TOP(
	input clk,
	input SYS_NRST,
	input uart_rxd,
	output N_ST,
	output uart_txd,
	output [7:0] led
);

wire tx_rdy_t;
wire [7:0] tx_data_t, ascii_data;
wire [7:0] data;
wire [7:0] ascii;
wire [3:0] hex;
wire hex_flg;
wire [3:0] hex_data;
wire [6:0] addr;

//----синхронизация сброса---------------
/*reg [1:0] RST_SYNC;
wire RST;
assign RST = RST_SYNC[1];
always @(posedge clk, negedge SYS_NRST)
	if (~SYS_NRST) RST_SYNC <= 2'b11;
	else RST_SYNC <= {RST_SYNC[0], 1'b0};*/
//---------------------------------------
wire RST;
AS_SYNC_RST srst(
	.clk(clk),
	.SYS_NRST(SYS_NRST),
	.RST(RST)
);

wire ce;
AS_DIVIDER #(.DETECT(156)) div(
	.CLK_48(clk),
	.RST(RST),
	.CEO(ce)
);

//----сброс вочдог------------------
/*initial N_ST = 1'b1;
always @(posedge clk, posedge RST)
	if (RST)N_ST <= 1'b0;
	else if (ce) N_ST <= ~N_ST;*/
//----------------------------------

AS_WATCH_DOG wd(
	.clk(clk),
	.RST(RST),
	.ce(ce),
	.N_ST(N_ST)
);

wire [7:0] rx_data_t;
wire [130:0] cmd_data_t;
wire [43:0] s_addr, l2_s_addr, addr_ram;
wire [2:0] s_cmd, l1_s_cmd, l2_s_cmd;
wire [7:0] s_d_wr, t_s_d_rd, l1_s_d_wr, l2_s_d_wr, s_d_rd, s_d_rd2, data_ram;
wire [80:0] res_data_t;
wire s_ex_ack, t_s_ex_ack, l1_s_ex_req, l1_s_addr, l2_s_ex_req, res_rdy_r, cmd_rdy_t, tx_rdy_r, rx_data_en, cmd_rdy_r, res_rdy_t, s_ex_req, s_ex_ack2;

SA_UART uart(
	.rxd(uart_rxd),
	.clk(clk),
	.rst(RST),
	.tx_rdy_t(tx_rdy_t),
	.tx_data_r(tx_data_t),
	.tx_rdy_r(tx_rdy_r),
	.rx_data_en(rx_data_en),
	.rx_data_t(rx_data_t),
	.txd(uart_txd)
);

SA_ROM rom(
	.addr(addr),
	.data(data)
);


SA_HEX_TO_ASCII hta(
	.hex(hex_data),
	.ascii(ascii)
);



SA_ASCII_TO_HEX ath(
	.ascii(ascii_data),
	.hex(hex),
	.hex_flg(hex_flg)
);


AS_ANALYZER anal(
	.clk(clk),
	.rst(RST),
	.rx_data_en(rx_data_en),
   .rx_data_r(rx_data_t[7:0]),
   .hex_flg(hex_flg),
   .dc_ascii_hex(hex),
   .cmd_rdy_r(cmd_rdy_r),
   .ascii_data(ascii_data),
   .cmd_rdy_t(cmd_rdy_t),
   .cmd_data_t(cmd_data_t)
);


AS_GEN_MSG gm(
	.clk(clk),
   .rst(RST),
   .tx_rdy_r(tx_rdy_r),
   .res_rdy_t(res_rdy_t),
   .res_data_r(res_data_t),
   .dc_ascii_data(ascii),
   .data(data),
   .tx_rdy_t(tx_rdy_t),
   .tx_data_t(tx_data_t),
   .res_rdy_r(res_rdy_r),
   .hex_data(hex_data),
   .addr(addr)
);


AS_HANDLER_CMD ahc(
	.clk(clk),
   .rst(RST),
   .cmd_rdy_t(cmd_rdy_t),
   .cmd_data_t(cmd_data_t),
   .res_rdy_r(res_rdy_r),
   .s_ex_ack(t_s_ex_ack),
   .s_d_rd(t_s_d_rd),
   .cmd_rdy_r(cmd_rdy_r),
   .res_rdy_t(res_rdy_t),
   .res_data_t(res_data_t),
   .s_ex_req(s_ex_req),
   .s_addr(s_addr),
   .s_cmd(s_cmd),
   .s_d_wr(s_d_wr)
);


AS_INFS_8B infs(
	.t_s_ex_req(s_ex_req),
   .t_s_addr(s_addr),
   .t_s_cmd(s_cmd),
   .t_s_d_wr(s_d_wr),
   .l1_s_ex_ack(s_ex_ack),
   .l1_s_d_rd(s_d_rd),
   .l2_s_ex_ack(s_ex_ack2),
   .l2_s_d_rd(s_d_rd2),
   .t_s_ex_ack(t_s_ex_ack),
   .t_s_d_rd(t_s_d_rd),
   .l1_s_ex_req(l1_s_ex_req),
   .l1_s_addr(l1_s_addr),
   .l1_s_cmd(l1_s_cmd),
   .l1_s_d_wr(l1_s_d_wr),
   .l2_s_ex_req(l2_s_ex_req),
   .l2_s_addr(l2_s_addr),
   .l2_s_cmd(l2_s_cmd),
   .l2_s_d_wr(l2_s_d_wr)
);

wire [7:0] leds;

AS_CNTRL_LEDS ledss(
	.clk(clk),
   .rst(RST),
   .s_ex_req(l1_s_ex_req),
   .s_addr(l1_s_addr),
   .s_cmd(l1_s_cmd),
   .s_d_wr(l1_s_d_wr),
   .data(data_ram),
   .s_ex_ack(s_ex_ack),
   .s_d_rd(s_d_rd),
   .led(leds),
   .addr(addr_ram)
);


AS_RAM ram(
	.clk(clk),
   .s_ex_req(l2_s_ex_req),
   .s_addr(l2_s_addr),
   .s_cmd(l2_s_cmd),
   .s_d_wr(l2_s_d_wr),
   .addr(addr_ram),
   .s_ex_ack(s_ex_ack2),
   .s_d_rd(s_d_rd2),
   .data(data_ram)
);

assign led = ~leds;

endmodule
