`timescale 1ns / 1ps

// Модуль верхнего уровня
module MN_LR_TOP #(
    parameter FREQ     = 100_000_000,   // частота CLK платы, Гц
    parameter BAUDRATE = 28800
)(
    input  CLK,
    input  SYS_NRST,        // системный сброс, активный уровень "0"
    input  BTN_0,           // генерация ошибки формата кадра
    input  BTN_1,           // генерация ошибки чётности
    input  UART_RXD,
    output UART_TXD
);

//---------------------------------------------------------------
// Синхронизатор сброса (асинхронная установка, синхронное снятие)
//---------------------------------------------------------------
reg [1:0] RST_SYNC;

always @(posedge CLK or negedge SYS_NRST) begin
    if (!SYS_NRST) RST_SYNC <= 2'b11;
    else           RST_SYNC <= {RST_SYNC[0], 1'b0};
end

wire RST = RST_SYNC[1];

//---------------------------------------------------------------
// Делитель частоты 1 кГц и фильтры дребезга кнопок
//---------------------------------------------------------------
wire CE_1KHz;

MN_DIVIDER #(.DIV_VALUE(FREQ / 1000)) DIVIDER_1KHZ (
    .CLK (CLK),
    .RST (RST),
    .CE  (CE_1KHz)
);

wire GEN_FRT_ERR, GEN_PAR_ERR;

MN_BTN_FLTR BTN_FLTR_0 (
    .CLK     (CLK),
    .RST     (RST),
    .CE_1KHz (CE_1KHz),
    .BTN_IN  (BTN_0),
    .BTN_OUT (GEN_FRT_ERR)
);

MN_BTN_FLTR BTN_FLTR_1 (
    .CLK     (CLK),
    .RST     (RST),
    .CE_1KHz (CE_1KHz),
    .BTN_IN  (BTN_1),
    .BTN_OUT (GEN_PAR_ERR)
);

//---------------------------------------------------------------
// Контроллер UART
//---------------------------------------------------------------
wire        RX_DATA_EN;
wire [9:0]  RX_DATA_T;
wire        TX_RDY_T, TX_RDY_R;
wire [7:0]  TX_DATA_T;

MN_UART #(
    .FREQ     (FREQ),
    .BAUDRATE (BAUDRATE),
    .RATIO    (16)
) UART (
    .CLK        (CLK),
    .RST        (RST),
    .RXD        (UART_RXD),
    .TXD        (UART_TXD),
    .RX_DATA_EN (RX_DATA_EN),
    .RX_DATA_T  (RX_DATA_T),
    .TX_RDY_T   (TX_RDY_T),
    .TX_DATA_R  (TX_DATA_T),
    .TX_RDY_R   (TX_RDY_R)
);

//---------------------------------------------------------------
// КС генерации искусственных ошибок: XOR битов ERR с сигналами кнопок
//---------------------------------------------------------------
wire [9:0] RX_DATA_R = { RX_DATA_T[9] ^ GEN_FRT_ERR,
                         RX_DATA_T[8] ^ GEN_PAR_ERR,
                         RX_DATA_T[7:0] };

//---------------------------------------------------------------
// Конечный автомат, дешифраторы, ПЗУ
//---------------------------------------------------------------
wire [7:0] ASCII_DATA, DC_ASCII_DATA, ROM_DATA;
wire [3:0] DC_HEX_DATA, HEX_DATA;
wire       HEX_FLG;
wire [6:0] ADDR;

MN_FSM FSM (
    .CLK           (CLK),
    .RST           (RST),
    .RX_DATA_EN    (RX_DATA_EN),
    .RX_DATA_R     (RX_DATA_R),
    .TX_RDY_T      (TX_RDY_T),
    .TX_DATA_T     (TX_DATA_T),
    .TX_RDY_R      (TX_RDY_R),
    .ASCII_DATA    (ASCII_DATA),
    .HEX_FLG       (HEX_FLG),
    .DC_HEX_DATA   (DC_HEX_DATA),
    .HEX_DATA      (HEX_DATA),
    .DC_ASCII_DATA (DC_ASCII_DATA),
    .ADDR          (ADDR),
    .DATA          (ROM_DATA)
);

MN_DC_ASCII_HEX DC_ASCII_HEX (
    .ASCII   (ASCII_DATA),
    .HEX     (DC_HEX_DATA),
    .HEX_FLG (HEX_FLG)
);

MN_DC_HEX_ASCII DC_HEX_ASCII (
    .HEX   (HEX_DATA),
    .ASCII (DC_ASCII_DATA)
);

MN_ROM ROM (
    .ADDR (ADDR),
    .DATA (ROM_DATA)
);

endmodule
