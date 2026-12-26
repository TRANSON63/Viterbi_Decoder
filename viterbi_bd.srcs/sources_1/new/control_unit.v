`timescale 1ns / 1ps
// Khoi 7: FSM dieu khien toan he thong
module control_unit (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire       report_busy,
    output wire       idle,
    output wire       load,       // khoi tao khung moi
    output wire       send,       // truyen 1 ky hieu
    output wire       tb_step,    // truy vet 1 buoc
    output reg  [3:0] t = 0,
    output wire       done
);
    localparam IDLE = 3'd0, SEND = 3'd1, READ = 3'd2, STEP = 3'd3, DONE = 3'd4;
    reg [2:0] s = IDLE;

    assign idle    = (s == IDLE) && !report_busy;
    assign load    = idle && start;
    assign send    = (s == SEND);
    assign tb_step = (s == STEP);
    assign done    = (s == DONE);

    always @(posedge clk) begin
        if (rst) begin
            s <= IDLE;  t <= 0;
        end else case (s)
            IDLE: if (load) begin s <= SEND; t <= 0; end
            SEND: if (t == 9) s <= READ; else t <= t + 1'b1;
            READ: s <= STEP;                       // cho BRAM tra du lieu
            STEP: if (t == 0) s <= DONE;
                  else begin t <= t - 1'b1; s <= READ; end
            default: s <= IDLE;
        endcase
    end
endmodule
