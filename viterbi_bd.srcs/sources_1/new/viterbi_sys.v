`timescale 1ns / 1ps
// He thong Viterbi khong chua IP, dung lam khoi trong Block Design
module viterbi_sys (
    input  wire        clk,
    // noi voi VIO (dau ra cua VIO)
    input  wire        vio_rst,
    input  wire        vio_send_char,
    input  wire        vio_send_str,
    input  wire [7:0]  vio_data,
    input  wire [3:0]  vio_mode,
    // noi voi ILA / VIO
    output wire        start,
    output wire        done,
    output wire [7:0]  data_reg,
    output wire [19:0] tx_bits,
    output wire [19:0] noise_bits,
    output wire [19:0] rx_bits,
    output wire [7:0]  data_out,
    output wire [4:0]  err_count,
    output wire        ok,
    output reg  [87:0] msg_out = 0,
    output reg  [7:0]  frame_cnt = 0,
    output reg  [7:0]  fail_cnt = 0,
    output wire [3:0]  led
);
    localparam [87:0] MSG = "HELLO WORLD";

    reg char_d = 0, str_d = 0;
    reg running = 0, waiting = 0, is_str = 0;
    reg [3:0]  idx = 0;

    wire       idle;

    assign     start   = running && !waiting && idle;
    wire [7:0] data_in = is_str ? MSG[8*idx +: 8] : vio_data;
    assign     ok      = (frame_cnt != 0) && (data_out == data_reg);

    always @(posedge clk) begin
        char_d <= vio_send_char;
        str_d  <= vio_send_str;
        if (vio_rst) begin
            running <= 0;  waiting <= 0;  is_str <= 0;  idx <= 0;
            msg_out <= 0;  frame_cnt <= 0;  fail_cnt <= 0;
        end else begin
            if (!running) begin
                if (vio_send_str && !str_d) begin
                    running <= 1;  is_str <= 1;  idx <= 10;
                    msg_out <= 0;  frame_cnt <= 0;  fail_cnt <= 0;
                end else if (vio_send_char && !char_d) begin
                    running <= 1;  is_str <= 0;
                end
            end
            if (start) waiting <= 1;
            if (done && running) begin
                waiting   <= 0;
                msg_out   <= {msg_out[79:0], data_out};
                frame_cnt <= frame_cnt + 1'b1;
                if (data_out != data_reg) fail_cnt <= fail_cnt + 1'b1;
                if (is_str && idx != 0) idx <= idx - 1'b1;
                else                    running <= 0;
            end
        end
    end

    viterbi_core u_core (
        .clk(clk), .rst(vio_rst), .start(start), .data_in(data_in), .mode(vio_mode),
        .report_busy(1'b0), .idle(idle), .done(done), .data_reg(data_reg),
        .tx_bits(tx_bits), .noise_bits(noise_bits), .rx_bits(rx_bits),
        .err_count(err_count), .data_out(data_out));

    assign led = data_out[3:0];
endmodule
