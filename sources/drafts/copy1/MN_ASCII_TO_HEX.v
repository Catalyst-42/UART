`timescale 1ns / 1ps

module SA_ASCII_TO_HEX (
    input [7:0] ascii,
    output reg [3:0] hex,
    output reg hex_flg
);

initial
    begin
        hex <= 4'h0;
        hex_flg <= 1'b0;
    end

always@(*)
    case (ascii)
        8'h30:
            begin
                hex <= 4'h0;
                hex_flg <= 1'b1;
            end
        8'h31:
            begin
                hex <= 4'h1;
                hex_flg <= 1'b1;
            end
        8'h32:
            begin
                hex <= 4'h2;
                hex_flg <= 1'b1;
            end
        8'h33:
            begin
                hex <= 4'h3;
                hex_flg <= 1'b1;
            end
        8'h34:
            begin
                hex <= 4'h4;
                hex_flg <= 1'b1;
            end
        8'h35:
            begin
                hex <= 4'h5;
                hex_flg <= 1'b1;
            end
        8'h36:
            begin
                hex <= 4'h6;
                hex_flg <= 1'b1;
            end
        8'h37:
            begin
                hex <= 4'h7;
                hex_flg <= 1'b1;
            end
        8'h38:
            begin
                hex <= 4'h8;
                hex_flg <= 1'b1;
            end
        8'h39:
            begin
                hex <= 4'h9;
                hex_flg <= 1'b1;
            end

        8'h41, 8'h61:
            begin
                hex <= 4'ha;
                hex_flg <= 1'b1;
            end
        8'h42, 8'h62:
            begin
                hex <= 4'hb;
                hex_flg <= 1'b1;
            end
        8'h43, 8'h63:
            begin
                hex <= 4'hc;
                hex_flg <= 1'b1;
            end
        8'h44, 8'h64:
            begin
                hex <= 4'hd;
                hex_flg <= 1'b1;
            end
        8'h45, 8'h65:
            begin
                hex <= 4'he;
                hex_flg <= 1'b1;
            end
        8'h46, 8'h66:
            begin
				    hex <= 4'hf;
                hex_flg <= 1'b1;
            end

        default:
            begin
                hex_flg <= 1'b0;
                hex <= 4'h0;
            end

    endcase

endmodule
