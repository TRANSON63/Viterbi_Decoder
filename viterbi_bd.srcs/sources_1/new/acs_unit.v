`timescale 1ns / 1ps
// Khoi 4: Add - Compare - Select cho 4 trang thai (song song)
module acs_unit (
    input  wire       clk,
    input  wire       clr,
    input  wire       en,
    input  wire [1:0] bm00, bm01, bm10, bm11,
    output wire [3:0] dec          // bit quyet dinh cua 4 trang thai
);
    reg [5:0] pm0, pm1, pm2, pm3;

    wire [5:0] a0 = pm0 + bm00, b0 = pm1 + bm11;
    wire [5:0] a1 = pm2 + bm10, b1 = pm3 + bm01;
    wire [5:0] a2 = pm0 + bm11, b2 = pm1 + bm00;
    wire [5:0] a3 = pm2 + bm01, b3 = pm3 + bm10;

    assign dec = {b3 < a3, b2 < a2, b1 < a1, b0 < a0};

    always @(posedge clk) begin
        if (clr) begin
            pm0 <= 6'd0;  pm1 <= 6'd32;  pm2 <= 6'd32;  pm3 <= 6'd32;
        end else if (en) begin
            pm0 <= dec[0] ? b0 : a0;
            pm1 <= dec[1] ? b1 : a1;
            pm2 <= dec[2] ? b2 : a2;
            pm3 <= dec[3] ? b3 : a3;
        end
    end
endmodule
