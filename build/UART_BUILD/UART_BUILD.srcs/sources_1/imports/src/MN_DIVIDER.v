`timescale 1ns / 1ps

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
