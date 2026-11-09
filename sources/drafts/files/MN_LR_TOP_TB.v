`timescale 1ns / 1ps
// Тест верхнего уровня: два слова (вычитание накопительно), 4 ошибки приёма, 2 ошибки от кнопок.
// Запускать из каталога, где лежит ROM.mem (или указать полный путь в $readmemh).
module MN_LR_TOP_TB;
localparam real BIT_NS = 1.0e9 / 28800;

reg  CLK = 0, SYS_NRST = 0, BTN_0 = 0, BTN_1 = 0, UART_RXD = 1;
wire UART_TXD;

MN_LR_TOP DUT (.CLK(CLK), .SYS_NRST(SYS_NRST), .BTN_0(BTN_0), .BTN_1(BTN_1),
               .UART_RXD(UART_RXD), .UART_TXD(UART_TXD));

always #5 CLK = ~CLK;

integer errors = 0;
integer lines  = 0;

//------------------------------------------------ монитор линии TXD
reg [8*80-1:0] linebuf = 0;
reg [7:0] rb; reg rp, rs; integer k;

always begin
    @(negedge UART_TXD);
    #(BIT_NS * 1.5);
    for (k = 0; k < 8; k = k + 1) begin rb[k] = UART_TXD; #(BIT_NS); end
    rp = UART_TXD; #(BIT_NS);
    rs = UART_TXD;
    if (rp !== 1'b1 || rs !== 1'b1) begin
        errors = errors + 1; $display("TX FRAME ERROR: par=%b stop=%b", rp, rs);
    end
    if (rb == 8'h0D) begin end
    else if (rb == 8'h0A) begin
        $display("[%0t ns] TX line: %0s", $time, linebuf);
        lines = lines + 1;
    end else linebuf = {linebuf[8*79-1:0], rb};
end

//------------------------------------------------ передача в DUT
task send_frame(input [7:0] d, input par, input stop);
    integer i;
    begin
        UART_RXD = 1'b0; #(BIT_NS);
        for (i = 0; i < 8; i = i + 1) begin UART_RXD = d[i]; #(BIT_NS); end
        UART_RXD = par;  #(BIT_NS);
        UART_RXD = stop; #(BIT_NS);
        UART_RXD = 1'b1; #(BIT_NS);
    end
endtask

function [7:0] hex2asc(input [3:0] h);
    hex2asc = (h < 10) ? (8'h30 + h) : (8'h41 + h - 10);
endfunction

task send_word(input [115:0] w, input lowercase);
    integer n; reg [7:0] c;
    begin
        for (n = 28; n >= 0; n = n - 1) begin
            c = hex2asc(w[4*n +: 4]);
            if (lowercase && c >= 8'h41) c = c + 8'h20;
            send_frame(c, 1'b1, 1'b1);
        end
        send_frame(8'h0D, 1'b1, 1'b1);
        send_frame(8'h0A, 1'b1, 1'b1);
    end
endtask

task expect_line(input [8*80-1:0] exp);
    integer n0;
    begin
        n0 = lines;
        wait (lines > n0);
        if (linebuf !== exp) begin
            errors = errors + 1;
            $display("MISMATCH: got '%0s' expected '%0s'", linebuf, exp);
        end else $display("OK: %0s", linebuf);
        linebuf = 0;
        #(BIT_NS * 3);
    end
endtask

initial begin
    #200 SYS_NRST = 1;
    #(BIT_NS * 3);

    // 1) слово 1 (hex в нижнем регистре): 0 - 0x0A
    fork send_word(116'h0000000000000000000000000000a, 1'b1); expect_line("RESULt- FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF6"); join

    // 2) слово 2: (-10) - 3
    fork send_word(116'h00000000000000000000000000003, 1'b0); expect_line("RESULt- FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF3"); join

    // 3) ошибки приёма
    fork send_frame(8'h35, 1'b0, 1'b1); expect_line("err:paRitY UaRt");            join
    fork send_frame(8'h35, 1'b1, 1'b0); expect_line("errOR- fORMat datA uarT");    join
    fork send_frame(8'h35, 1'b0, 1'b0); expect_line("eRr: uart");                  join
    fork send_frame(8'h47, 1'b1, 1'b1); expect_line("errOr: forMAt DaTa");         join   // 'G'

    // 4) искусственные ошибки кнопками (фильтр ~4 мс)
    BTN_0 = 1; #6_000_000;
    fork send_frame(8'h35, 1'b1, 1'b1); expect_line("errOR- fORMat datA uarT");    join
    BTN_0 = 0; #6_000_000;
    BTN_1 = 1; #6_000_000;
    fork send_frame(8'h35, 1'b1, 1'b1); expect_line("err:paRitY UaRt");            join
    BTN_1 = 0; #6_000_000;

    if (errors == 0) $display("LR_TOP_TB: PASSED"); else $display("LR_TOP_TB: FAILED, errors = %0d", errors);
    $finish;
end

initial begin #400_000_000; $display("LR_TOP_TB: TIMEOUT"); $finish; end
endmodule
