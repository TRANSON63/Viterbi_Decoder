`timescale 1ns / 1ps
// Ma chap rate 1/2, K = 3, da thuc sinh (7,5) he bat phan
module conv_encoder (
    input  wire       clk,
    input  wire       clr,     // xoa thanh ghi dich (dong bo)
    input  wire       en,      // nhan 1 bit
    input  wire       bit_in,
    output wire [1:0] sym      // {c1, c0}
);
    reg [1:0] s;               // s[1]: bit moi nhat, s[0]: bit cu hon

    assign sym[1] = bit_in ^ s[1] ^ s[0];   // G1 = 111
    assign sym[0] = bit_in ^ s[0];          // G0 = 101

    always @(posedge clk) begin
        if (clr)     s <= 2'b00;
        else if (en) s <= {bit_in, s[1]};
    end
endmodule
