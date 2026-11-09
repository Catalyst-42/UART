`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.10.2026 18:11:49
// Design Name: 
// Module Name: MN_UART
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module MN_UART(
input        CLK,
input        RST,
input        RXD,
output       TXD,
output reg    RX_DATA_EN,

output reg [9:0] RX_DATA_T,
input        TX_RDY_T,
input  [7:0] TX_DATA_R,
output       TX_RDY_R 
);


// Тут надо по варианту вместо 1 подставить число синхронизирующих триггеров
reg [1:0] SYNC;
reg [2:0] RX_SAMP_CT; // По заданию либо 2 либо 4 надо сделать
reg [2:0] TX_SAMP_CT;
reg       RXCT_R;
reg       TXCT_R;
reg [3:0] RX_STATE; // состояние для автомата 
reg [2:0] RX_DATA_CT;

wire      RXD_RG;
wire      UART_CE;
wire      RX_CE;
wire      tX_CE;

// внутренние параметры для графа переходов состояний автомата
localparam IDLE  = 3'd0,
           RSTRB = 3'd1,
           RDT   = 3'd2,
           RPARB = 3'd3,
           RSTB1 = 3'd4,
           WEND  = 3'd5;


always@(posedge CLK, posedge RST)
    if (RST)
         SYNC <= 2'b11; // Или 111 по варианту
     else
        SYNC <= {SYNC[0], RXD}; // У кого 3 то тогда SYNC[1:0], RXD

assign RXD_RG = SYNC[1]; // Старший бит по варианту у кого 3 то ставится 2

// Divider
// badurate - скорость передачи из задания

MN_DIVIDER #(
    .DIV_VAL(1417) // Вычисляется по формуле из СДО и таблицы после округления 
) div_uart(
    .CLK(CLK),
    .RST(RST),
    .CEO(UART_CE)
);


// rx sample counter:
always@(posedge CLK, posedge RST)
    if (RST)
        RX_SAMP_CT <= 0;
    else if (RXCT_R)
         RX_SAMP_CT <= 0;
    else if (UART_CE)
         RX_SAMP_CT <= RX_SAMP_CT + 1'b1;          

assign RX_CE = UART_CE & (RX_SAMP_CT == 3); // 3 для первого варика или 7 для правого (где три штуки) 

// tx sample counter для левого варианта, для правого надо сделать 15 в выходе
always@(posedge CLK, posedge RST)
    if (RST)
        TX_SAMP_CT <= 0;
    else if (TXCT_R)
         TX_SAMP_CT <= 0;
    else if (UART_CE)
         TX_SAMP_CT <= TX_SAMP_CT + 1'b1;          

assign TX_CE = UART_CE & (TX_SAMP_CT == 7);  // тут можно сделать через & чисто по схеме со слайда более очевидно

// rx-fsm
always@(posedge CLK, posedge RST)
    if (RST) begin
        RX_STATE <= IDLE;

        RX_DATA_EN <= 1'b0;
        RX_DATA_T <= 1'b0;
        RX_DATA_CT <= 0;
        RXCT_R <= 1'b1;
    end
    else
    case (RX_STATE)
        IDLE: begin
            if (~RXD_RG) begin
                RX_STATE     <= RSTRB;
                RX_DATA_EN   <= 1'b0;
                RX_DATA_T[9] <= 1'b0;
                RXCT_R       <= 1'b0;
            end
            else
                RX_DATA_EN   <= 1'b0;
        end
       
        RSTRB: begin
            if (RX_CE)
                if (RXD_RG) begin
                    RX_STATE     <= IDLE;
                    RXCT_R <= 1'b1;
                end
                else
                    RX_STATE <= RDT;
        end
        
        RDT: begin
            if (RX_CE) begin
                RX_DATA_T[7:0] <= {RXD_RG, RX_DATA_T[7:1]}; // Опечатка в методичке не хватает T
                RX_DATA_CT <= RX_DATA_CT + 1'b1;
                
                if (RX_DATA_CT == 7) // Тоже в методичке криво можно просто 7 писать
                    RX_STATE <= RPARB;
                    
            end
        end
        
        RPARB: begin
            if (RX_CE) begin
                RX_STATE <= RSTB1;
                
                // Тут по варианту надо реализовать блок проверки чётности для элемента
                RX_DATA_T[8] <= RXD_RG ^ 1'b0;
                
                // свертка
                // ^(RX_DATA_T[7:0]) ^ RXD_RG; // even
                
            end
        end

    // Остальные доделываются по заданию пунктир для тех у кого 2 стоповых бита
   // фИЛЬтр дребезга лежит в СДО!!! 
   
   // TODO; доделать это всё дело потому что уже скоро конец 
   
   // DATA_CT счётчик на принятых данных. Разраядность принимаемых и выходных 16 ричные. И счетчик на число принятых битов? Если разрядность принимаемыз битов 24, то делим на 4 и понимаем до какого будет считать счётчик максимум
   // в 24 разрядов 6 (но счётчик считает с нуля поэтому -1 в проверке на DATA_ST == РАЗРЯДНОСТЬ  ПРИНИМАЕМЫХ / 4 - 1
   
   // разрядность счётчиков - по числу докуда считают
   // в разрядности результата такое же дело но не вычитаем 1
        
        
        
    endcase

endmodule
