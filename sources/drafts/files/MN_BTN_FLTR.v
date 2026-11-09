`timescale 1ns / 1ps

// Фильтр дребезга: синхронизация 2 триггерами, затем выход меняется только
// если N последовательных отсчётов (с частотой CE_1KHz) одинаковы.
// ВНИМАНИЕ: в СДО есть свой «ФИ»_BTN_FLTR - при необходимости подставьте его.
module MN_BTN_FLTR #(
    parameter N = 4
)(
    input      CLK,
    input      RST,
    input      CE_1KHz,
    input      BTN_IN,
    output reg BTN_OUT
);

reg [1:0]   SYNC_RG;
reg [N-2:0] HIST;
wire [N-1:0] WIN = {HIST, SYNC_RG[1]};

always @(posedge CLK) begin
    if (RST) begin
        SYNC_RG <= 2'b00;
        HIST    <= {(N-1){1'b0}};
        BTN_OUT <= 1'b0;
    end else begin
        SYNC_RG <= {SYNC_RG[0], BTN_IN};
        if (CE_1KHz) begin
            HIST <= WIN[N-2:0];
            if      (&WIN)  BTN_OUT <= 1'b1;
            else if (~|WIN) BTN_OUT <= 1'b0;
        end
    end
end

endmodule
