`timescale 1ns / 1ps

// Делитель частоты: CE - однотактовый импульс раз в DIV_VALUE тактов CLK.
// ВНИМАНИЕ: в СДО есть свой «ФИ»_DIVIDER.v - если требуют именно его, подставьте его
// (достаточно, чтобы порты были CLK, RST, CE).
module MN_DIVIDER #(
    parameter DIV_VALUE = 100
)(
    input  CLK,
    input  RST,
    output CE
);

localparam CT_WIDTH = (DIV_VALUE > 1) ? $clog2(DIV_VALUE) : 1;

reg [CT_WIDTH-1:0] CT;

assign CE = (CT == DIV_VALUE - 1);

always @(posedge CLK) begin
    if (RST || CE) CT <= {CT_WIDTH{1'b0}};
    else           CT <= CT + 1'b1;
end

endmodule
