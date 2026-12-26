`timescale 1ns / 1ps
// 4 truong hop: TC1 khong loi, TC2 loi 1 bit, TC3 2 loi cach xa, TC4 loi chum 4 bit
module tb_4tc;
    reg         clk = 0;
    reg  [3:0]  tc = 0;           // truong hop dang chay: 1..4
    reg         start = 0;
    reg  [7:0]  data_in = 0;
    wire [19:0] tx_bits, noise_bits, rx_bits;
    wire        done;
    reg  [7:0]  ket_qua = 0;      // du lieu sau giai ma
    reg  [3:0]  ch_err = 0;       // so bit loi tren kenh cua khung
    reg  [3:0]  dec_err = 0;      // so bit du lieu sai sau giai ma cua khung
    reg  [5:0]  do_tre = 0;       // so chu ky tu start den done

    viterbi_sys dut (
        .clk(clk), .vio_rst(1'b0), .vio_send_char(start), .vio_send_str(1'b0),
        .vio_data(data_in),
        .vio_mode(tc == 2 ? 4'b0001 : tc == 3 ? 4'b0101 : tc == 4 ? 4'b1101 : 4'b0000),
        .start(), .done(done), .data_reg(),
        .tx_bits(tx_bits), .noise_bits(noise_bits), .rx_bits(rx_bits),
        .data_out(), .err_count(), .ok(), .msg_out(),
        .frame_cnt(), .fail_cnt(), .led());

    always #5 clk = ~clk;

    task send(input [7:0] ch);
        integer b;
        begin
            data_in = ch;
            start = 1; @(negedge clk); start = 0;
            while (!dut.start) @(negedge clk);    // cho khoi bat dau khung
            @(negedge clk);
            do_tre = 1;
            while (!done) begin @(negedge clk); do_tre = do_tre + 1; end
            @(negedge clk);
            ket_qua = dut.data_out;
            ch_err  = dut.err_count;
            dec_err = 0;
            for (b = 0; b < 8; b = b + 1)
                dec_err = dec_err + (ket_qua[b] !== data_in[b]);
            repeat (3) @(negedge clk);
        end
    endtask

    localparam [639:0] LINE =
        "+----+---------------+-------+-------+--------+---------+----------+----+------+";

    initial begin : main
        reg [103:0] r_ten  [1:4];
        reg [39:0]  r_nhan [1:4];
        reg [7:0]   r_chu  [1:4];
        reg [5:0]   r_tre  [1:4];
        integer     r_ch   [1:4], r_dec [1:4], r_fail [1:4];
        integer n, k, fail, total_fail, tong_ch, tong_dec;
        reg ok;
        reg [39:0]  msg, nhan;
        reg [7:0]   chu_dau;
        reg [103:0] ten;
        msg = "HELLO";
        total_fail = 0;
        repeat (3) @(negedge clk);

        for (n = 1; n <= 4; n = n + 1) begin
            tc = n; fail = 0; tong_ch = 0; tong_dec = 0;
            for (k = 4; k >= 0; k = k - 1) begin
                send(msg[8*k +: 8]);
                case (n)
                    1:       ok = (ch_err == 0 && dec_err == 0 && do_tre == 31);
                    2:       ok = (ch_err == 1 && dec_err == 0);
                    3:       ok = (ch_err >  1 && dec_err == 0);
                    default: ok = (ch_err >= 3 && dec_err >  0);
                endcase
                if (!ok) fail = fail + 1;
                tong_ch  = tong_ch + ch_err;
                tong_dec = tong_dec + dec_err;
                // ky tu khong in duoc thi thay bang '?'
                nhan[8*k +: 8] = (ket_qua >= 32 && ket_qua < 127) ? ket_qua : 8'h3F;
                if (k == 4) chu_dau = ket_qua;
            end
            case (n)
                1:       ten = "Khong loi    ";
                2:       ten = "Loi 1 bit    ";
                3:       ten = "2 loi cach xa";
                default: ten = "Loi chum 4bit";
            endcase
            r_ten[n] = ten;      r_nhan[n] = nhan;   r_chu[n] = chu_dau;
            r_tre[n] = do_tre;   r_ch[n]   = tong_ch;
            r_dec[n] = tong_dec; r_fail[n] = fail;
            total_fail = total_fail + fail;
        end

        // In ca bang mot lan de khong bi dong INFO cua Vivado chen vao giua
        $display("");
        $display("%0s", LINE);
        $display("| TC | Kich ban      | Gui   | Nhan  | ch_err | dec_err | 'H' nhan | Tre| KQ   |");
        $display("%0s", LINE);
        for (n = 1; n <= 4; n = n + 1)
            $display("| %0d  | %s | %s | %s |   %2d   |   %2d    | %b | %2d | %s |",
                     n, r_ten[n], msg, r_nhan[n], r_ch[n], r_dec[n], r_chu[n], r_tre[n],
                     (r_fail[n] == 0) ? "PASS" : "FAIL");
        $display("%0s", LINE);
        $display(" ch_err, dec_err: tong so bit loi cua 5 ky tu. 'H' gui di = 01001000");
        if (total_fail == 0) $display(" KET LUAN: TAT CA PASS");
        else                 $display(" KET LUAN: CO %0d KHUNG SAI", total_fail);
        $display("");
        $finish;
    end
endmodule