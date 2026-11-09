`timescale 1ps/1ps

module AS_CNTRL_LEDS (
    input clk,
    input rst,
    input s_ex_req,
    input s_addr,
    input [2:0] s_cmd,
    input [7:0] s_d_wr,
    input [7:0] data,
    output reg s_ex_ack,
    output reg [7:0] s_d_rd,
    output reg [7:0] led,
    output reg [4:0] addr
);

reg [7:0] mask;

initial
    begin
        s_ex_ack <= 1'b1;
        s_d_rd <= 8'd0;
        led <= 8'd0;
        addr <= 7'd0;
        mask <= 8'd0;
    end

always @(posedge clk, posedge rst) 
    if(rst)
        begin
            mask <= 8'd0;
            addr <= 7'd0;
        end
    else
        begin
            if(s_ex_req & ~s_cmd[2] & ~s_addr)
                mask <= s_d_wr;
            if(s_ex_req & ~s_cmd[2] & s_addr)
                addr <= s_d_wr; 
        end

always @(*)
    begin
        case (s_addr)
            1'b0: s_d_rd <= mask;
            1'b1: s_d_rd <= {5'b00000, addr};
        endcase
        led <= mask & data;
    end

endmodule
