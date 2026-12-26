`timescale 1ns / 1ps
// Khoi 6: truy vet tu trang thai 00 va khoi phuc du lieu (MSB truoc)
module traceback_unit (
    input  wire       clk,
    input  wire       clr,
    input  wire       step,
    input  wire [3:0] t,
    input  wire [3:0] dec,
    output reg  [7:0] data_out = 0
);
    reg [1:0] st;

    always @(posedge clk) begin
        if (clr) begin
            st <= 2'b00;
        end else if (step) begin
            if (t < 8) data_out[3'd7 - t[2:0]] <= st[1];
            st <= {st[0], dec[st]};
        end
    end
endmodule
