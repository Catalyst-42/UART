`timescale lns / lps

module MN_DC_ASCII_HEX (
    input reg [3:0] HEX,
    output [7:0] ASCII
)

always@(*) begin
    case (ASCII)
    8'h30: begin
        HEX = 4'h0;
        HEX_FLG = 1'b1;
    end
    8'h30: begin
        HEX = 4'h0;
        HEX_FLG = 1'b1;
    end

    8'h41, 8h61: begin
        HEX = 4'h0;
        HEX_FLG = 1'b1;
    end

    default: begin
        HEX = 4'hF;
        HEX_FLG = 1'b0;
    end
    endcase
end

endmodule
