`timescale 1ns / 1ps
// Khoi 2: kenh truyen. mode[1:0] = SW1 SW0, mode[3:2] = SW3 SW2 (muc)
//  00: khong nhieu
//  01: nhieu CO DINH (vi tri giong nhau moi lan), muc chon 1 trong 4 mau
//  10: so loi co dinh, vi tri ngau nhien: SW2 = 0: 1 loi, SW2 = 1: 2 loi
//  11: nhieu XAC SUAT moi bit, muc 0..3 = 1/32, 1/16, 1/8, 1/4
module channel_model (
    input  wire       clk,
    input  wire       rst,
    input  wire       load,
    input  wire [3:0] mode,
    input  wire [3:0] idx,       // chi so ky hieu 0..9
    input  wire [1:0] sym_in,
    output wire [1:0] noise,
    output wire [1:0] sym_out
);
    // Mau nhieu co dinh, bit trai nhat la bit truyen dau tien.
    // Muon doi vi tri loi thi sua 4 hang so nay.
    localparam [19:0] FIX0 = 20'b00010000000000000000;   // 1 loi
    localparam [19:0] FIX1 = 20'b00010000000000010000;   // 2 loi roi nhau
    localparam [19:0] FIX2 = 20'b01000000010000000100;   // 3 loi roi nhau
    localparam [19:0] FIX3 = 20'b00001111000000000000;   // 4 loi lien tiep

    reg  [31:0] rnd;
    wire [31:0] x1 = rnd ^ (rnd << 13);
    wire [31:0] x2 = x1  ^ (x1  >> 17);
    wire [31:0] x3 = x2  ^ (x2  << 5);

    reg [3:0] m;
    reg [4:0] p1;
    wire [4:0] p2 = (p1 < 10) ? p1 + 5'd10 : p1 - 5'd10;

    always @(posedge clk) begin
        rnd <= rst ? 32'h1ACE_B00C : x3;
        if (load) begin
            m  <= mode;
            p1 <= (rnd[4:0] < 20) ? rnd[4:0] : rnd[4:0] - 5'd20;
        end
    end

    wire [1:0]  type_n = m[1:0];
    wire [1:0]  level  = m[3:2];
    wire [19:0] fix    = (level == 0) ? FIX0 : (level == 1) ? FIX1 :
                         (level == 2) ? FIX2 : FIX3;
    wire [5:0]  thr    = 6'd1 << level;          // nguong tren 32

    wire [4:0] pos_hi = {idx, 1'b0};             // vi tri cua c1
    wire [4:0] pos_lo = {idx, 1'b1};             // vi tri cua c0

    wire r1 = (p1 == pos_hi) || (level[0] && p2 == pos_hi);
    wire r0 = (p1 == pos_lo) || (level[0] && p2 == pos_lo);

    assign noise[1] = (type_n == 1) ? fix[5'd19 - pos_hi] :
                      (type_n == 2) ? r1 :
                      (type_n == 3) ? ({1'b0, rnd[4:0]}   < thr) : 1'b0;
    assign noise[0] = (type_n == 1) ? fix[5'd19 - pos_lo] :
                      (type_n == 2) ? r0 :
                      (type_n == 3) ? ({1'b0, rnd[20:16]} < thr) : 1'b0;
    assign sym_out = sym_in ^ noise;
endmodule
