`timescale 1ns / 1ps

module MN_UART #(
    parameter FREQ     = 100_000_000,
    parameter BAUDRATE = 28800,
    parameter RATIO    = 16
)(
    // system signals
    input             CLK,
    input             RST,

    // UART
    input             RXD,
    output reg        TXD,

    // STP port (receive from UART -> outside)
    output reg        RX_DATA_EN,
    output reg [9:0]  RX_DATA_T,        // [9:8] - ERR, [7:0] - DATA

    // DRP port (data outside -> transmit to UART)
    input             TX_RDY_T,
    input      [7:0]  TX_DATA_R,
    output reg        TX_RDY_R
);

localparam DIV_VALUE = FREQ / (BAUDRATE * RATIO);

// RXD
reg [1:0] SYNC_RG;
wire      RXD_RG = SYNC_RG[1];

always @(posedge CLK) begin
    if (RST) SYNC_RG <= 2'b11;
    else     SYNC_RG <= {SYNC_RG[0], RXD};
end

// Frequency divider
wire UART_CE;

MN_DIVIDER #(.DIV_VALUE(DIV_VALUE)) DIVIDER_UART (
    .CLK (CLK),
    .RST (RST),
    .CE  (UART_CE)
);

// Sample counter
reg  [3:0] RX_SAMP_CT;
reg  [3:0] TX_SAMP_CT;
reg        RXCT_R;
reg        TXCT_R;

always @(posedge CLK) begin
    if (RST || RXCT_R)  RX_SAMP_CT <= 4'd0;
    else if (UART_CE)   RX_SAMP_CT <= RX_SAMP_CT + 1'b1;
end

always @(posedge CLK) begin
    if (RST || TXCT_R)  TX_SAMP_CT <= 4'd0;
    else if (UART_CE)   TX_SAMP_CT <= TX_SAMP_CT + 1'b1;
end

wire RX_CE = UART_CE & (RX_SAMP_CT == 4'd7);
wire TX_CE = UART_CE & (TX_SAMP_CT == 4'd15);

// Parity control
// @Variant: Mark
wire PAR_CHK_RES  = RXD_RG ^ 1'b1;
wire PAR_CALC_RES = 1'b1;

// RX_FSM
// @Variant: 1 stop bit
localparam [2:0] R_IDLE  = 3'd0,
                 R_RSTRB = 3'd1,
                 R_RDT   = 3'd2,
                 R_RPARB = 3'd3,
                 R_RSTB1 = 3'd4,
                 R_WEND  = 3'd5;

reg [2:0] RX_ST;
reg [2:0] RX_DATA_CT;

always @(posedge CLK) begin
    if (RST) begin
        RX_ST      <= R_IDLE;
        RX_DATA_EN <= 1'b0;
        RX_DATA_T  <= 10'h000;
        RX_DATA_CT <= 3'd0;
        RXCT_R     <= 1'b1;
    end else begin
        case (RX_ST)
            R_IDLE: begin
                RX_DATA_EN <= 1'b0;
                if (~RXD_RG) begin
                    RX_DATA_T[9] <= 1'b0;
                    RXCT_R       <= 1'b0;
                    RX_ST        <= R_RSTRB;
                end
            end

            R_RSTRB: begin
                if (RX_CE) begin
                    if (RXD_RG) begin
                        RXCT_R <= 1'b1;
                        RX_ST  <= R_IDLE;
                    end else begin
                        RX_ST  <= R_RDT;
                    end
                end
            end

            R_RDT: begin
                if (RX_CE) begin
                    RX_DATA_T[7:0] <= {RXD_RG, RX_DATA_T[7:1]};
                    RX_DATA_CT     <= RX_DATA_CT + 1'b1;
                    if (RX_DATA_CT == 3'd7) RX_ST <= R_RPARB;
                end
            end

            R_RPARB: begin
                if (RX_CE) begin
                    RX_DATA_T[8] <= PAR_CHK_RES;
                    RX_ST        <= R_RSTB1;
                end
            end

            R_RSTB1: begin
                if (RX_CE) begin
                    if (RXD_RG) begin
                        RX_DATA_EN <= 1'b1;
                        RXCT_R     <= 1'b1;
                        RX_ST      <= R_IDLE;
                    end else begin
                        RX_DATA_T[9] <= 1'b1;
                        RX_ST        <= R_WEND;
                    end
                end
            end

            R_WEND: begin
                if (RXD_RG) begin
                    RX_DATA_EN <= 1'b1;
                    RXCT_R     <= 1'b1;
                    RX_ST      <= R_IDLE;
                end
            end

            default: RX_ST <= R_IDLE;
        endcase
    end
end

// TX_FSM
// @Variant: 1 stop bit
localparam [2:0] T_IDLE  = 3'd0,
                 T_WCE   = 3'd1,
                 T_TSTRB = 3'd2,
                 T_TDT   = 3'd3,
                 T_TPARB = 3'd4,
                 T_TSTB1 = 3'd5;

reg [2:0] TX_ST;
reg [7:0] TX_DATA;
reg       TX_PAR_BIT_RG;
reg [2:0] TX_DATA_CT;

always @(posedge CLK) begin
    if (RST) begin
        TX_ST         <= T_IDLE;
        TX_DATA       <= 8'h00;
        TX_PAR_BIT_RG <= 1'b1;
        TX_RDY_R      <= 1'b1;
        TX_DATA_CT    <= 3'd0;
        TXD           <= 1'b1;
        TXCT_R        <= 1'b1;
    end else begin
        case (TX_ST)
            T_IDLE: begin
                if (TX_RDY_T) begin
                    TX_DATA       <= TX_DATA_R;
                    TX_PAR_BIT_RG <= PAR_CALC_RES;
                    TX_RDY_R      <= 1'b0;
                    if (UART_CE) begin
                        TXD    <= 1'b0;
                        TXCT_R <= 1'b0;
                        TX_ST  <= T_TSTRB;
                    end else begin
                        TX_ST  <= T_WCE;
                    end
                end
            end

            T_WCE: begin
                if (UART_CE) begin
                    TXD    <= 1'b0;
                    TXCT_R <= 1'b0;
                    TX_ST  <= T_TSTRB;
                end
            end

            T_TSTRB: begin
                if (TX_CE) begin
                    TXD     <= TX_DATA[0];
                    TX_DATA <= {1'b0, TX_DATA[7:1]};
                    TX_ST   <= T_TDT;
                end
            end

            T_TDT: begin
                if (TX_CE) begin
                    TX_DATA    <= {1'b0, TX_DATA[7:1]};
                    TX_DATA_CT <= TX_DATA_CT + 1'b1;
                    if (TX_DATA_CT == 3'd7) begin
                        TXD   <= TX_PAR_BIT_RG;
                        TX_ST <= T_TPARB;
                    end else begin
                        TXD <= TX_DATA[0];
                    end
                end
            end

            T_TPARB: begin
                if (TX_CE) begin
                    TXD   <= 1'b1;
                    TX_ST <= T_TSTB1;
                end
            end

            T_TSTB1: begin
                if (TX_CE) begin
                    TXD      <= 1'b1;
                    TX_RDY_R <= 1'b1;
                    TXCT_R   <= 1'b1;
                    TX_ST    <= T_IDLE;
                end
            end

            default: TX_ST <= T_IDLE;
        endcase
    end
end

endmodule
