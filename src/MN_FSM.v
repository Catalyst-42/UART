`timescale 1ns / 1ps

module MN_FSM (
    // System
    input             CLK,
    input             RST,

    // Data
    input             RX_DATA_EN,
    input      [9:0]  RX_DATA_R,

    // DTP
    output reg        TX_RDY_T,
    output reg [7:0]  TX_DATA_T,
    input             TX_RDY_R,

    // ASCII to HEX
    output     [7:0]  ASCII_DATA,
    input             HEX_FLG,
    input      [3:0]  DC_HEX_DATA,

    // HEX to ASCII
    output     [3:0]  HEX_DATA,
    input      [7:0]  DC_ASCII_DATA,

    // Memory
    output reg [6:0]  ADDR,
    input      [7:0]  DATA
);

// Settings
localparam [7:0] CR = 8'h0D,
                 LF = 8'h0A;

localparam IN_WIDTH  = 116;  // @Variant: 116
localparam RES_WIDTH = 124;  // @Variant: 124
localparam HEX_NUM   = IN_WIDTH  / 4;
localparam K         = RES_WIDTH / 4;


// @Variant: Message addresses in ROM
localparam [6:0] RES_A0     = 7'h00, RES_A1     = 7'h07,  // "RESULt- "
                 ERR_FMT_A0 = 7'h08, ERR_FMT_A1 = 7'h19,  // "errOr: forMAt DaTa"
                 ERR_PAR_A0 = 7'h1A, ERR_PAR_A1 = 7'h28,  // "err:paRitY UaRt"
                 ERR_FRT_A0 = 7'h29, ERR_FRT_A1 = 7'h3F,  // "errOR- fORMat datA uarT"
                 ERR_BTH_A0 = 7'h40, ERR_BTH_A1 = 7'h48;  // "eRr: uart"


// States
localparam [3:0] S_IDLE = 4'd0,
                 S_RDT  = 4'd1,
                 S_RCR  = 4'd2,
                 S_RLF  = 4'd3,
                 S_TRES = 4'd4,
                 S_TMEM = 4'd5,
                 S_TDT  = 4'd6,
                 S_TCR  = 4'd7,
                 S_TLF  = 4'd8;

reg [3:0]            ST;
reg [4:0]            DATA_CT;
reg [4:0]            RES_CT;
reg [RES_WIDTH-1:0]  RES_REG;
reg [IN_WIDTH-1:0]   DATA_REG;
reg [6:0]            END_ADDR;
reg                  RES_FLG;

// Base logic
wire [RES_WIDTH-1:0] RES_SH = RES_REG << {RES_CT, 2'b00};

assign ASCII_DATA = RX_DATA_R[7:0];
assign HEX_DATA = RES_SH[RES_WIDTH-1 -: 4];

// Error message
reg [6:0] ERR_A0_MX, ERR_A1_MX;
always @(*) begin
    case (RX_DATA_R[9:8])
        2'b00:   begin ERR_A0_MX = ERR_FMT_A0; ERR_A1_MX = ERR_FMT_A1; end
        2'b01:   begin ERR_A0_MX = ERR_PAR_A0; ERR_A1_MX = ERR_PAR_A1; end
        2'b10:   begin ERR_A0_MX = ERR_FRT_A0; ERR_A1_MX = ERR_FRT_A1; end
        default: begin ERR_A0_MX = ERR_BTH_A0; ERR_A1_MX = ERR_BTH_A1; end
    endcase
end

wire ERR_ANY   = RX_DATA_R[9] | RX_DATA_R[8];
wire HEX_OK    = HEX_FLG & ~ERR_ANY;
wire CR_OK     = ~ERR_ANY & (RX_DATA_R[7:0] == CR);
wire LF_OK     = ~ERR_ANY & (RX_DATA_R[7:0] == LF);

// States
// @Variant: one stop bit
always @(posedge CLK) begin
    if (RST) begin
        ST        <= S_IDLE;
        TX_DATA_T <= 8'h00;
        TX_RDY_T  <= 1'b0;
        DATA_CT   <= 5'd0;
        RES_CT    <= 5'd0;
        RES_REG   <= {RES_WIDTH{1'b0}};
        DATA_REG  <= {IN_WIDTH{1'b0}};
        ADDR      <= 7'd0;
        END_ADDR  <= 7'd0;
        RES_FLG   <= 1'b0;

    end else begin
        case (ST)
            S_IDLE: begin
                if (RX_DATA_EN) begin
                    if (HEX_OK) begin
                        ADDR     <= RES_A0;
                        END_ADDR <= RES_A1;
                        DATA_REG <= {DATA_REG[IN_WIDTH-5:0], DC_HEX_DATA};
                        DATA_CT  <= 5'd1;
                        ST       <= S_RDT;
                    end else begin
                        ADDR     <= ERR_A0_MX;
                        END_ADDR <= ERR_A1_MX;
                        DATA_CT  <= 5'd0;
                        ST       <= S_TRES;
                    end
                end
            end

            S_RDT: begin
                if (RX_DATA_EN) begin
                    if (HEX_OK) begin
                        DATA_REG <= {DATA_REG[IN_WIDTH-5:0], DC_HEX_DATA};
                        if (DATA_CT == HEX_NUM - 1) begin
                            DATA_CT <= 5'd0;
                            ST      <= S_RCR;
                        end else begin
                            DATA_CT <= DATA_CT + 1'b1;
                        end
                    end else begin
                        ADDR     <= ERR_A0_MX;
                        END_ADDR <= ERR_A1_MX;
                        DATA_CT  <= 5'd0;
                        ST       <= S_TRES;
                    end
                end
            end

            S_RCR: begin
                if (RX_DATA_EN) begin
                    if (CR_OK) begin
                        ST <= S_RLF;
                    end else begin
                        ADDR     <= ERR_A0_MX;
                        END_ADDR <= ERR_A1_MX;
                        ST       <= S_TRES;
                    end
                end
            end

            S_RLF: begin
                if (RX_DATA_EN) begin
                    if (LF_OK) begin
                        RES_REG <= RES_REG - DATA_REG;
                        RES_FLG <= 1'b1;
                        ST      <= S_TRES;
                    end else begin
                        ADDR     <= ERR_A0_MX;
                        END_ADDR <= ERR_A1_MX;
                        ST       <= S_TRES;
                    end
                end
            end

            S_TRES: begin
                TX_DATA_T <= DATA;
                TX_RDY_T  <= 1'b1;
                ADDR      <= ADDR + 1'b1;
                ST        <= S_TMEM;
            end

            S_TMEM: begin
                if (TX_RDY_R) begin
                    if (ADDR == END_ADDR + 1'b1) begin
                        if (RES_FLG) begin
                            RES_FLG   <= 1'b0;
                            TX_DATA_T <= DC_ASCII_DATA;
                            RES_CT    <= RES_CT + 1'b1;
                            ST        <= S_TDT;
                        end else begin
                            TX_DATA_T <= CR;
                            ST        <= S_TCR;
                        end
                    end else begin
                        TX_DATA_T <= DATA;
                        ADDR      <= ADDR + 1'b1;
                    end
                end
            end

            S_TDT: begin
                if (TX_RDY_R) begin
                    if (RES_CT == K) begin
                        TX_DATA_T <= CR;
                        RES_CT    <= 5'd0;
                        ST        <= S_TCR;
                    end else begin
                        TX_DATA_T <= DC_ASCII_DATA;
                        RES_CT    <= RES_CT + 1'b1;
                    end
                end
            end

            S_TCR: begin
                if (TX_RDY_R) begin
                    TX_DATA_T <= LF;
                    ST        <= S_TLF;
                end
            end

            S_TLF: begin
                if (TX_RDY_R) begin
                    TX_RDY_T <= 1'b0;
                    ST       <= S_IDLE;
                end
            end

            default: ST <= S_IDLE;
        endcase
    end
end

endmodule
