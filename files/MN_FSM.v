`timescale 1ns / 1ps

// Конечный автомат обработки данных
// Вариант: операция - вычитание; принимаемые данные 116 бит (29 hex-символов);
//          результат 124 бита (31 hex-символ); ПЗУ 128 x 8 (ADDR 7 бит).
module MN_FSM (
    // системные сигналы
    input             CLK,
    input             RST,
    // порт данных (от контроллера UART, ODPS)
    input             RX_DATA_EN,
    input      [9:0]  RX_DATA_R,
    // порт DTP (в контроллер UART, ODPS)
    output reg        TX_RDY_T,
    output reg [7:0]  TX_DATA_T,
    input             TX_RDY_R,
    // дешифратор ASCII -> HEX
    output     [7:0]  ASCII_DATA,
    input             HEX_FLG,
    input      [3:0]  DC_HEX_DATA,
    // дешифратор HEX -> ASCII
    output     [3:0]  HEX_DATA,
    input      [7:0]  DC_ASCII_DATA,
    // ПЗУ
    output reg [6:0]  ADDR,
    input      [7:0]  DATA
);

//---------------------------------------------------------------
// Параметры варианта
//---------------------------------------------------------------
localparam IN_WIDTH  = 116;                 // разрядность принимаемых данных, бит
localparam RES_WIDTH = 124;                 // разрядность результата, бит
localparam HEX_NUM   = IN_WIDTH  / 4;       // 29 hex-символов в слове (= 2*N)
localparam K         = RES_WIDTH / 4;       // 31 hex-символ результата

// Адреса сообщений в ПЗУ (см. ROM.mem)
localparam [6:0] RES_A0     = 7'h00, RES_A1     = 7'h07;   // "RESULt- "
localparam [6:0] ERR_FMT_A0 = 7'h08, ERR_FMT_A1 = 7'h19;   // ошибка формата операнда
localparam [6:0] ERR_PAR_A0 = 7'h1A, ERR_PAR_A1 = 7'h28;   // ошибка чётности
localparam [6:0] ERR_FRT_A0 = 7'h29, ERR_FRT_A1 = 7'h3F;   // ошибка формата кадра
localparam [6:0] ERR_BTH_A0 = 7'h40, ERR_BTH_A1 = 7'h48;   // ошибка кадра и чётности

localparam [7:0] CR = 8'h0D, LF = 8'h0A;

//---------------------------------------------------------------
// Состояния
//---------------------------------------------------------------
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
reg [4:0]            DATA_CT;               // счётчик принятых hex-символов (0..28)
reg [4:0]            RES_CT;                // счётчик переданных hex-символов (0..31)
reg [RES_WIDTH-1:0]  RES_REG;               // регистр результата
reg [IN_WIDTH-1:0]   DATA_REG;              // сдвиговый регистр принимаемых данных
reg [6:0]            END_ADDR;              // последний адрес сообщения
reg                  RES_FLG;               // после сообщения надо вывести результат

//---------------------------------------------------------------
// Комбинационные схемы
//---------------------------------------------------------------
assign ASCII_DATA = RX_DATA_R[7:0];

// Выбор текущего hex-символа результата (старший первым)
wire [RES_WIDTH-1:0] RES_SH = RES_REG << {RES_CT, 2'b00};
assign HEX_DATA = RES_SH[RES_WIDTH-1 -: 4];

// Адреса сообщений об ошибке: RX_DATA_R[9:8] = ERR
reg [6:0] ERR_A0_MX, ERR_A1_MX;
always @(*) begin
    case (RX_DATA_R[9:8])
        2'b00:   begin ERR_A0_MX = ERR_FMT_A0; ERR_A1_MX = ERR_FMT_A1; end  // операнд не hex
        2'b01:   begin ERR_A0_MX = ERR_PAR_A0; ERR_A1_MX = ERR_PAR_A1; end  // чётность
        2'b10:   begin ERR_A0_MX = ERR_FRT_A0; ERR_A1_MX = ERR_FRT_A1; end  // формат кадра
        default: begin ERR_A0_MX = ERR_BTH_A0; ERR_A1_MX = ERR_BTH_A1; end  // оба
    endcase
end

wire ERR_ANY   = RX_DATA_R[9] | RX_DATA_R[8];
wire HEX_OK    = HEX_FLG & ~ERR_ANY;                    // принят корректный hex-символ
wire CR_OK     = ~ERR_ANY & (RX_DATA_R[7:0] == CR);
wire LF_OK     = ~ERR_ANY & (RX_DATA_R[7:0] == LF);

//---------------------------------------------------------------
// Автомат
//---------------------------------------------------------------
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
            //-------------------------------------------------- приём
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
                        if (DATA_CT == HEX_NUM - 1) begin      // принят последний символ слова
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
                        RES_REG <= RES_REG - DATA_REG;         // вычитание
                        RES_FLG <= 1'b1;
                        ST      <= S_TRES;
                    end else begin
                        ADDR     <= ERR_A0_MX;
                        END_ADDR <= ERR_A1_MX;
                        ST       <= S_TRES;
                    end
                end
            end

            //-------------------------------------------------- передача
            S_TRES: begin
                TX_DATA_T <= DATA;
                TX_RDY_T  <= 1'b1;
                ADDR      <= ADDR + 1'b1;
                ST        <= S_TMEM;
            end

            S_TMEM: begin
                if (TX_RDY_R) begin                             // символ передан
                    if (ADDR == END_ADDR + 1'b1) begin          // сообщение закончилось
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
                    if (RES_CT == K) begin                      // все K символов выданы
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
