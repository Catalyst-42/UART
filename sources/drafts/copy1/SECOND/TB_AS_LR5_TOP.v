`timescale 1ns / 1ps

module TB_AS_LR5_TOP;
	// Inputs / Outputs
	reg clk;
	reg SYS_NRST;
	reg uart_rxd;
	wire N_ST;
	wire uart_txd;
	wire [7:0] led;

	// Instantiate the Unit Under Test (UUT)
	AS_TOP uut (
		.clk(clk), 
		.SYS_NRST(SYS_NRST), 
		.uart_rxd(uart_rxd), 
		.N_ST(N_ST), 
		.uart_txd(uart_txd), 
		.led(led)
	);

	always #5 clk <= ~clk;
	//

	//
	wire [7:0] DC_ASCII_DATA;
	reg [3:0] HEX_DATA;

	SA_HEX_TO_ASCII dc_hex_ascii(
		 .hex(HEX_DATA),
		 .ascii(DC_ASCII_DATA)
	);
	//

	//
	integer i;
	task send_num(
		input [3:0] num
	);
		begin
			HEX_DATA <= num;

			// Send start bit (0)
			send_bit(1'b0);

			// Send num in ASCII
			// HEX_DATA <= num;
			for(i = 0; i < 8; i = i + 1)
			begin
				send_bit(DC_ASCII_DATA[i]);
			end

			// Send control bit
			send_bit(~^ DC_ASCII_DATA);

			// Send stop bit (1)
			send_bit(1'b1);
		end
	endtask

	reg [7:0] ascii_data;

	task send_ascii(
		input [7:0] ascii_symb
	);
		begin
			ascii_data <= ascii_symb;
			// Send start bit (0)
			send_bit(1'b0);

			// Send num in ASCII
			for(i = 0; i < 8; i = i + 1)
			begin
				send_bit(ascii_symb[i]);
			end

			// Send control bit
			send_bit(~^ ascii_symb);

			// Send stop bit (1)
			send_bit(1'b1);
		end
	endtask

	task send_bit(
		input num_bit
	);
		begin
			uart_rxd = num_bit;
			repeat(2500) @(posedge clk);
		end
	endtask
	//

	// Test connecting uart to top module
	reg  [7:0] TX_DATA_R;
	reg        RST, TX_RDY_T;
	wire       RX_DATA_EN, TX_RDY_R, TXD;
	wire [7:0] RX_DATA_T;

	SA_UART uart_recieve (
		.rst(RST), 
		.clk(clk), 
		.rxd(uart_txd), 
		.tx_rdy_t(TX_RDY_T), 
		.tx_data_r(TX_DATA_R), 
		.rx_data_en(RX_DATA_EN),
		.tx_rdy_r(TX_RDY_R),
		.txd(TXD),		
		.rx_data_t(RX_DATA_T)
	);
	//

	reg [3:0] add_opr1 [2:0];
	reg [3:0] add_opr2 [2:0];
	reg [3:0] mul_opr1 [15:0];
	reg [3:0] mul_opr2 [15:0];
	reg [3:0] wr_addr [10:0];
	reg [3:0] wr_opr [1:0];
	reg [3:0] on_addr [10:0];
	reg [3:0] on_opr [1:0];
	reg [3:0] off_addr [10:0];
	reg [3:0] off_opr [1:0];
	reg [3:0] led_addr [10:0];
	reg [3:0] led_opr [1:0];

	integer j;
	localparam F = 8'h46, E = 8'h45, D1 = 8'h31, D2 = 8'h32, D4 = 8'h34, D6 = 8'h36, D8 = 8'h38, UL = 8'h5F, SP = 8'h20, CR = 8'h0D, LF = 8'h0A;

	reg [7:0] add_cmd [5:0];
	reg [7:0] mul_cmd [5:0];
	reg [7:0] wr_cmd [6:0];
	reg [7:0] on_cmd [6:0];
	reg [7:0] off_cmd [7:0];
	reg [7:0] led_cmd [7:0];

	initial begin
		// Initialize inputs
		clk = 0;
		SYS_NRST = 1;
		uart_rxd = 1;
		i = 0;
		j = 0;
		HEX_DATA = 0;

		// Fill operands
		// Add
		add_opr1[0] = 4'h7;
		add_opr2[0] = 4'h8;
		for(j = 1; j < 3; j = j + 1)
		begin
			add_opr1[j] = 4'h0;
			add_opr2[j] = 4'h0;
		end

		// Mul
		mul_opr1[0] = 4'h3;
		mul_opr2[0] = 4'h4;
		for(j = 1; j < 16; j = j + 1)
		begin
			mul_opr1[j] = 4'h0;
			mul_opr2[j] = 4'h0;
		end

		// Wr
		wr_addr[0] = 4'h0; //E678EBFA0C0h
		wr_addr[1] = 4'hc;
		wr_addr[2] = 4'h0;
		wr_addr[3] = 4'ha;
		wr_addr[4] = 4'hf;
		wr_addr[5] = 4'hb;
		wr_addr[6] = 4'he;
		wr_addr[7] = 4'h8;
		wr_addr[8] = 4'h7;
		wr_addr[9] = 4'h6;
		wr_addr[10] = 4'he;
		wr_opr[0] = 4'hF;
		wr_opr[1] = 4'hF;

		// On
		on_addr[0] = 4'ha; //A592621D67Ah
		on_addr[1] = 4'h7;
		on_addr[2] = 4'h6;
		on_addr[3] = 4'hd;
		on_addr[4] = 4'h1;
		on_addr[5] = 4'h2;
		on_addr[6] = 4'h6;
		on_addr[7] = 4'h2;
		on_addr[8] = 4'h9;
		on_addr[9] = 4'h5;
		on_addr[10] = 4'ha;
		on_opr[0] = 4'ha;
		on_opr[1] = 4'h7;

		// Off
		off_addr[0] = 4'ha;
		off_addr[1] = 4'h7;
		off_addr[2] = 4'h6;
		off_addr[3] = 4'hd;
		off_addr[4] = 4'h1;
		off_addr[5] = 4'h2;
		off_addr[6] = 4'h6;
		off_addr[7] = 4'h2;
		off_addr[8] = 4'h9;
		off_addr[9] = 4'h5;
		off_addr[10] = 4'ha;
		off_opr[0] = 4'hF;
		off_opr[1] = 4'hF;

		// Led
		led_addr[0] = 4'ha;
		led_addr[1] = 4'h7;
		led_addr[2] = 4'h6;
		led_addr[3] = 4'hd;
		led_addr[4] = 4'h1;
		led_addr[5] = 4'h2;
		led_addr[6] = 4'h6;
		led_addr[7] = 4'h2;
		led_addr[8] = 4'h9;
		led_addr[9] = 4'h5;
		led_addr[10] = 4'ha;
		led_opr[0] = 4'hA;
		led_opr[1] = 4'h0;

		j = 0;

		// Initialize commands
		// Add
		add_cmd[5] = A;
		add_cmd[4] = D;
		add_cmd[3] = D;
		add_cmd[2] = D1;
		add_cmd[1] = D2;
		add_cmd[0] = SP;

		// Mul
		mul_cmd[5] = M;
		mul_cmd[4] = U;
		mul_cmd[3] = L;
		mul_cmd[2] = D6;
		mul_cmd[1] = D4;
		mul_cmd[0] = SP;

		// Wr
		wr_cmd[6] = W;
		wr_cmd[5] = R;
		wr_cmd[4] = D4;
		wr_cmd[3] = D4;
		wr_cmd[2] = UL;
		wr_cmd[1] = D8;
		wr_cmd[0] = SP;

		// On
		on_cmd[6] = O;
		on_cmd[5] = N;
		on_cmd[4] = D4;
		on_cmd[3] = D4;
		on_cmd[2] = UL;
		on_cmd[1] = D8;
		on_cmd[0] = SP;

		// Off
		off_cmd[7] = O;
		off_cmd[6] = F;
		off_cmd[5] = F;
		off_cmd[4] = D4;
		off_cmd[3] = D4;
		off_cmd[2] = UL;
		off_cmd[1] = D8;
		off_cmd[0] = SP;

		// Led
		led_cmd[7] = L;
		led_cmd[6] = E;
		led_cmd[5] = D;
		led_cmd[4] = D4;
		led_cmd[3] = D4;
		led_cmd[2] = UL;
		led_cmd[1] = D8;
		led_cmd[0] = SP;

		#100;

		// Tests
		RST = 0; 
		TX_RDY_T = 0;
		TX_DATA_R = 0;

		// Send add cmd
		// Send add command code
		for(j = 0; j < 6; j = j + 1)
		begin
			send_ascii(add_cmd[5 - j]);
		end

		// Send add opr1
		for(j = 0; j < 3; j = j + 1)
		begin
			send_num(add_opr1[2 - j]);
		end

		// Send space
		send_ascii(SP);

		// Send add opr2
		for(j = 0; j < 3; j = j + 1)
		begin
			send_num(add_opr2[2 - j]);
		end

		// Send cr (carriage symbol)
		send_ascii(CR);

		// Test error
		// send_ascii(8'h0B); 
		// send lf (new line symbol)

		send_ascii(LF);
		// End of sending add cmd

		// Send wr cmd
		// Send wr command code
		for(j = 0; j < 7; j = j + 1)
		begin
			send_ascii(wr_cmd[6 - j]);
		end

		// Send wr addr
		for(j = 0; j < 11; j = j + 1)
		begin
			send_num(wr_addr[10 - j]);
		end

		// Send space
		send_ascii(SP);
		
		// Send wr opr
		for(j = 0; j < 2; j = j + 1)
		begin
			send_num(wr_opr[1 - j]);
		end
		
		// send cr (carriage symbol)
		send_ascii(CR);
		//send_ascii(8'h0B); // test error
		
		// send lf (new line symbol)
		send_ascii(LF);
		// End of sending wr cmd
		
		#100000;
		
		// Send on cmd
		// Send on command code
		for(j = 0; j < 7; j = j + 1)
		begin
			send_ascii(on_cmd[6 - j]);
		end
		
		// Send on addr
		for(j = 0; j < 11; j = j + 1)
		begin
			send_num(on_addr[10 - j]);
		end
		
		// Send space
		send_ascii(SP);
		
		// Send on opr
		for(j = 0; j < 2; j = j + 1)
		begin
			send_num(on_opr[1 - j]);
		end
		
		// send cr (carriage symbol)
		send_ascii(CR);
		//send_ascii(8'h0B); // test error
		
		// send lf (new line symbol)
		send_ascii(LF);
		// End of sending on cmd
		
		
		// Send off cmd
		// Send off command code
		for(j = 0; j < 8; j = j + 1)
		begin
			send_ascii(off_cmd[7 - j]);
		end
		
		// Send off addr
		for(j = 0; j < 11; j = j + 1)
		begin
			send_num(off_addr[10 - j]);
		end
		
		// Send space
		send_ascii(SP);
		
		// Send off opr
		for(j = 0; j < 2; j = j + 1)
		begin
			send_num(off_opr[1 - j]);
		end
		
		// send cr (carriage symbol)
		send_ascii(CR);
		//send_ascii(8'h0B); // test error
		
		// send lf (new line symbol)
		send_ascii(LF);
		// End of sending off cmd
		
		
		// Send led cmd
		// Send led command code
		for(j = 0; j < 8; j = j + 1)
		begin
			send_ascii(led_cmd[7 - j]);
		end
		
		// Send led addr
		for(j = 0; j < 11; j = j + 1)
		begin
			send_num(led_addr[10 - j]);
		end
		
		// Send space
		send_ascii(SP);
		
		// Send led opr
		for(j = 0; j < 2; j = j + 1)
		begin
			send_num(led_opr[1 - j]);
		end
		
		// send cr (carriage symbol)
		send_ascii(CR);
		//send_ascii(8'h0B); // test error
		
		// send lf (new line symbol)
		send_ascii(LF);
		// End of sending led cmd
		
		// Send mul cmd
		// Send mul command code
		for(j = 0; j < 6; j = j + 1)
		begin
			send_ascii(mul_cmd[5 - j]);
		end
		
		// Send mul opr1
		for(j = 0; j < 16; j = j + 1)
		begin
			send_num(mul_opr1[15 - j]);
		end
		
		// Send space
		send_ascii(SP);
		
		// Send mul opr2
		for(j = 0; j < 16; j = j + 1)
		begin
			send_num(mul_opr2[15 - j]);
		end
		
		// send cr (carriage symbol)
		send_ascii(CR);
		//send_ascii(8'h0B); // test error
		
		// send lf (new line symbol)
		send_ascii(LF);
		// End of sending mul cmd
		
		//#250_000
		repeat(1000)
		begin
			wait(uut.uart.tx_rdy_r == 1'b1);
			@(posedge clk);
		end
		
		$finish;
	end
      
endmodule

