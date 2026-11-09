`timescale 1ns / 1ps

module SA_UART(
	input        rxd,
	input        clk,
	input        rst,
	input        tx_rdy_t,
	input  [7:0] tx_data_r,
	output       tx_rdy_r,
	output       rx_data_en,
	output [7:0] rx_data_t,
	output       txd
);

wire rxct_r;
wire txct_r;
wire tx_ce;

reg [1:0] RXD_SYNC;

initial
	RXD_SYNC <= 2'b11;

wire rxd_rg;
assign rxd_rg = RXD_SYNC[1];

always @(posedge clk, posedge rst)
	if (rst) RXD_SYNC <= 2'b11;
	else RXD_SYNC <= {RXD_SYNC[0], rxd};

wire uart_ce;
AS_DIVIDER #(.DETECT(156)) div(
	.CLK_48(clk),
	.RST(rst),
	.CEO(uart_ce)
);

wire rx_ce;
SA_SAMP_RX samp_rx(
	.clk(clk),
	.rst(rst),
	.uart_ce(uart_ce),
	.rxct_r(rxct_r),
	.rx_ce(rx_ce)
);

SA_RX_FSM rx_fsm(
	.rxd_rg(rxd_rg),
	.clk(clk),
	.rst(rst),
	.rx_ce(rx_ce),
	.rxct_r(rxct_r),
	.rx_data_en(rx_data_en),
	.rx_data_t(rx_data_t)
);

SA_TX_FSM tx_fsm(
	.clk(clk),
	.rst(rst),
	.uart_ce(uart_ce),
	.tx_ce(tx_ce),
	.tx_rdy_t(tx_rdy_t),
	.tx_data_r(tx_data_r),
	.txd(txd),
	.txct_r(txct_r),
	.tx_rdy_r(tx_rdy_r)
);

SA_SAMP_TX samp_tx(
	.clk(clk),
	.rst(rst),
	.uart_ce(uart_ce),
	.txct_r(txct_r),
	.tx_ce(tx_ce)
);

endmodule
