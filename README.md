# Viterbi Decoder trên FPGA Arty A7-35T

Thiết kế hệ thống mã hóa và giải mã tích chập Viterbi hard-decision triển khai trên kit Digilent Arty A7-35T bằng Vivado 2022.2, điều khiển và quan sát qua VIO và ILA.

## 1. Thông số thiết kế
- Mã chập: tỷ lệ R = 1/2, chiều dài ràng buộc K = 3, 4 trạng thái (00, 01, 10, 11)
- Đa thức sinh: (G1, G0) = (7, 5) hệ bát phân = (111, 101) hệ nhị phân
- Khung dữ liệu: 8 bit dữ liệu (MSB trước) + 2 bit đuôi 00 (terminated trellis)
- Độ trễ xử lý: 31 chu kỳ clock (100 MHz)
- Khả năng sửa lỗi: sửa chắc chắn tối đa 2 bit lỗi (dfree = 5)

## 2. Cấu trúc các khối RTL
- conv_encoder.v — Bộ mã hóa tích chập
- channel_model.v — Mô hình kênh truyền chèn nhiễu theo vio_mode
- bmu.v — Branch Metric Unit (khoảng cách Hamming)
- acs_unit.v — Add-Compare-Select (4 trạng thái song song)
- survivor_mem.v — Bộ nhớ survivor (Block RAM)
- traceback_unit.v — Khối truy vết ngược khôi phục dữ liệu
- control_unit.v — FSM điều khiển toàn hệ thống
- viterbi_core.v — Ghép 7 khối trên
- viterbi_sys.v — Wrapper giao tiếp VIO/ILA và LED
- arty_ila.xdc — Gán chân clk (E3) và led[3:0] (H5, J5, T9, T10)

---

- Sinh viên: Trần Ngọc Sơn — MSSV: DT070239
- Học phần: Thực tập cơ sở 2 — Học viện Kỹ thuật Mật mã
- GVHD: ThS. Nguyễn Thanh Ngọc