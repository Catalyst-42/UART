`timescale 1ns / 1ps
// Тест обоих дешифраторов: все 256 ASCII-кодов и все 16 hex-значений
module MN_DC_TB;
reg  [7:0] ASCII_IN;  wire [3:0] HEX_OUT;  wire HEX_FLG;
reg  [3:0] HEX_IN;    wire [7:0] ASCII_OUT;
integer i, errors;
reg [3:0] exp_hex; reg exp_flg;

MN_DC_ASCII_HEX DUT0 (.ASCII(ASCII_IN), .HEX(HEX_OUT), .HEX_FLG(HEX_FLG));
MN_DC_HEX_ASCII DUT1 (.HEX(HEX_IN),     .ASCII(ASCII_OUT));

initial begin
    errors = 0;
    for (i = 0; i < 256; i = i + 1) begin
        ASCII_IN = i; #10;
        exp_flg = 1'b1; exp_hex = 4'h0;
        if      (i >= 8'h30 && i <= 8'h39) exp_hex = i - 8'h30;
        else if (i >= 8'h41 && i <= 8'h46) exp_hex = i - 8'h41 + 10;
        else if (i >= 8'h61 && i <= 8'h66) exp_hex = i - 8'h61 + 10;
        else exp_flg = 1'b0;
        if (HEX_FLG !== exp_flg || (exp_flg && HEX_OUT !== exp_hex)) begin
            errors = errors + 1;
            $display("ASCII->HEX ERROR: %h -> hex=%h flg=%b", i[7:0], HEX_OUT, HEX_FLG);
        end
    end
    for (i = 0; i < 16; i = i + 1) begin
        HEX_IN = i; #10;
        if (ASCII_OUT !== ((i < 10) ? 8'h30 + i : 8'h41 + i - 10)) begin
            errors = errors + 1;
            $display("HEX->ASCII ERROR: %h -> %h", i[3:0], ASCII_OUT);
        end
        ASCII_IN = ASCII_OUT; #10;                       // круговая проверка
        if (HEX_FLG !== 1'b1 || HEX_OUT !== HEX_IN) begin
            errors = errors + 1; $display("ROUND TRIP ERROR: %h", i[3:0]);
        end
    end
    if (errors == 0) $display("DC_TB: PASSED"); else $display("DC_TB: FAILED, errors = %0d", errors);
    $finish;
end
endmodule
