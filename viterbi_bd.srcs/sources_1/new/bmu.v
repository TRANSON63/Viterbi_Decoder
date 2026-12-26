`timescale 1ns / 1ps
// Khoi 3: Branch Metric Unit - khoang cach Hamming
module bmu (
    input  wire [1:0] sym,
    output wire [1:0] bm00, bm01, bm10, bm11
);
    function [1:0] hd(input [1:0] a, input [1:0] b);
        hd = {1'b0, a[1] ^ b[1]} + {1'b0, a[0] ^ b[0]};
    endfunction
    assign bm00 = hd(sym, 2'b00);
    assign bm01 = hd(sym, 2'b01);
    assign bm10 = hd(sym, 2'b10);
    assign bm11 = hd(sym, 2'b11);
endmodule
