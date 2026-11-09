`timescale 1ns / 1ps
// Тест контроллера UART: 4 случая приёма + передача слова данных
module MN_UART_TB;
localparam real BIT_NS = 1.0e9 / 28800;

reg        CLK = 0, RST = 1;
reg        RXD = 1;
wire       TXD;
wire       RX_DATA_EN;
wire [9:0] RX_DATA_T;
reg        TX_RDY_T = 0;
reg  [7:0] TX_DATA_R = 8'h00;
wire       TX_RDY_R;

MN_UART DUT (.CLK(CLK), .RST(RST), .RXD(RXD), .TXD(TXD),
             .RX_DATA_EN(RX_DATA_EN), .RX_DATA_T(RX_DATA_T),
             .TX_RDY_T(TX_RDY_T), .TX_DATA_R(TX_DATA_R), .TX_RDY_R(TX_RDY_R));

always #5 CLK = ~CLK;

integer errors = 0;
reg [9:0] got;
reg       got_flag;

always @(posedge CLK) if (RX_DATA_EN) begin got <= RX_DATA_T; got_flag <= 1'b1; end

task send_frame(input [7:0] d, input par, input stop);
    integer i;
    begin
        RXD = 1'b0; #(BIT_NS);
        for (i = 0; i < 8; i = i + 1) begin RXD = d[i]; #(BIT_NS); end
        RXD = par;  #(BIT_NS);
        RXD = stop; #(BIT_NS);
        RXD = 1'b1; #(BIT_NS);
    end
endtask

task check_rx(input [7:0] d, input par, input stop, input [1:0] exp_err);
    begin
        got_flag = 0;
        send_frame(d, par, stop);
        #(BIT_NS);
        if (!got_flag || got !== {exp_err, d}) begin
            errors = errors + 1;
            $display("RX ERROR: sent %h par=%b stop=%b -> got=%b flag=%b (expected ERR=%b DATA=%h)",
                     d, par, stop, got, got_flag, exp_err, d);
        end else
            $display("RX OK   : DATA=%h ERR=%b", got[7:0], got[9:8]);
    end
endtask

task check_tx(input [7:0] d);
    integer i; reg [7:0] r; reg p, s;
    begin
        wait (TX_RDY_R);
        @(posedge CLK); TX_DATA_R <= d; TX_RDY_T <= 1'b1;        // ODPS: передача при RDY_T & RDY_R
        @(posedge CLK); TX_RDY_T <= 1'b0;
        @(negedge TXD);
        #(BIT_NS * 1.5);
        for (i = 0; i < 8; i = i + 1) begin r[i] = TXD; #(BIT_NS); end
        p = TXD; #(BIT_NS);
        s = TXD;
        if (r !== d || p !== 1'b1 || s !== 1'b1) begin
            errors = errors + 1;
            $display("TX ERROR: expected %h, got %h par=%b stop=%b", d, r, p, s);
        end else
            $display("TX OK   : DATA=%h par=%b stop=%b", r, p, s);
        #(BIT_NS);
    end
endtask

initial begin
    #100 RST = 0;
    #(BIT_NS * 2);
    check_rx(8'h35, 1'b1, 1'b1, 2'b00);   // без ошибок
    check_rx(8'hA7, 1'b1, 1'b0, 2'b10);   // ошибка формата кадра (стоп = 0)
    check_rx(8'h5A, 1'b0, 1'b1, 2'b01);   // ошибка чётности (Mark: бит должен быть 1)
    check_rx(8'hC3, 1'b0, 1'b0, 2'b11);   // ошибка формата и чётности
    check_rx(8'h0D, 1'b1, 1'b1, 2'b00);   // ещё один корректный кадр после ошибок
    check_tx(8'h55);
    check_tx(8'hA3);
    if (errors == 0) $display("UART_TB: PASSED"); else $display("UART_TB: FAILED, errors = %0d", errors);
    $finish;
end

initial begin #(BIT_NS * 400); $display("UART_TB: TIMEOUT"); $finish; end
endmodule
