`timescale 1ns / 1ps
// Ghep 7 khoi
module viterbi_core (
    input  wire        clk,
    input  wire        rst,
    input  wire        start,
    input  wire [7:0]  data_in,
    input  wire [3:0]  mode,
    input  wire        report_busy,
    output wire        idle,
    output wire        done,
    output reg  [7:0]  data_reg = 0,
    output reg  [19:0] tx_bits = 0,
    output reg  [19:0] noise_bits = 0,
    output reg  [19:0] rx_bits = 0,
    output reg  [4:0]  err_count = 0,
    output wire [7:0]  data_out
);
    wire       load, send, tb_step;
    wire [3:0] t, dec, mem_q;
    wire [1:0] tx_sym, noise, rx_sym, bm00, bm01, bm10, bm11;
    reg  [9:0] sh;                 // 8 bit du lieu + 2 bit duoi

    control_unit u_ctrl (
        .clk(clk), .rst(rst), .start(start), .report_busy(report_busy),
        .idle(idle), .load(load), .send(send), .tb_step(tb_step), .t(t), .done(done));

    conv_encoder u_enc (
        .clk(clk), .clr(load), .en(send), .bit_in(sh[9]), .sym(tx_sym));

    channel_model u_ch (
        .clk(clk), .rst(rst), .load(load), .mode(mode), .idx(t),
        .sym_in(tx_sym), .noise(noise), .sym_out(rx_sym));

    bmu u_bmu (.sym(rx_sym), .bm00(bm00), .bm01(bm01), .bm10(bm10), .bm11(bm11));

    acs_unit u_acs (
        .clk(clk), .clr(load), .en(send),
        .bm00(bm00), .bm01(bm01), .bm10(bm10), .bm11(bm11), .dec(dec));

    survivor_mem u_mem (.clk(clk), .we(send), .addr(t), .din(dec), .dout(mem_q));

    traceback_unit u_tb (
        .clk(clk), .clr(load), .step(tb_step), .t(t), .dec(mem_q), .data_out(data_out));

    always @(posedge clk) begin
        if (load) begin
            sh <= {data_in, 2'b00};
            data_reg <= data_in;
            err_count <= 0;
        end else if (send) begin
            sh         <= sh << 1;
            tx_bits    <= {tx_bits[17:0], tx_sym};
            noise_bits <= {noise_bits[17:0], noise};
            rx_bits    <= {rx_bits[17:0], rx_sym};
            err_count  <= err_count + noise[1] + noise[0];
        end
    end
endmodule
