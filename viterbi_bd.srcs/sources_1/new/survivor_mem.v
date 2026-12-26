`timescale 1ns / 1ps
// Khoi 5: bo nho survivor, ep dung Block RAM (doc dong bo)
module survivor_mem (
    input  wire       clk,
    input  wire       we,
    input  wire [3:0] addr,
    input  wire [3:0] din,
    output reg  [3:0] dout
);
    (* ram_style = "block" *) reg [3:0] mem [0:15];

    always @(posedge clk) begin
        if (we) mem[addr] <= din;
        dout <= mem[addr];
    end
endmodule
