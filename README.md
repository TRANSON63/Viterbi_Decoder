# Viterbi Decoder trên FPGA Arty A7-35T

Thiết kế hệ thống mã hóa và giải mã tích chập Viterbi hard-decision triển khai trên kit Digilent Arty A7-35T bằng Vivado 2022.2, điều khiển và quan sát qua VIO và ILA.

---

## Báo cáo

> Nhấn vào liên kết bên dưới để xem tài liệu báo cáo trên Google Drive:

- [Xem Báo cáo chi tiết trên Google Drive](https://drive.google.com/drive/folders/1CKbA8eS4wc8reu0NxAz-V3IxT9VpEC9L)

---

## Video Demo

> Nhấn vào từng ảnh bên dưới để xem video demo trên YouTube (gồm 2 phần):

| Phần 1 | Phần 2 |
|:---:|:---:|
| <a href="https://youtu.be/0b9MU6Fz7KM"><img src="https://img.youtube.com/vi/0b9MU6Fz7KM/hqdefault.jpg" width="400" alt="Phần 1"></a> | <a href="https://youtu.be/s4tPSo3kJ54"><img src="https://img.youtube.com/vi/s4tPSo3kJ54/hqdefault.jpg" width="400" alt="Phần 2"></a> |

---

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

## 3. Kết quả

### 3.1. Mô phỏng (Vivado XSim, testbench 4 trường hợp, mỗi trường hợp gửi "HELLO")

| TC | Kịch bản | Kết quả nhận | Bit lỗi kênh | Bit dữ liệu sai |
|:---:|---|:---:|:---:|:---:|
| 1 | Không lỗi | HELLO | 0 | 0 |
| 2 | Lỗi 1 bit mỗi ký tự | HELLO | 5 | 0 |
| 3 | 2 lỗi cách xa nhau mỗi ký tự | HELLO | 10 | 0 |
| 4 | Lỗi chùm 4 bit liên tiếp mỗi ký tự | Sai | 20 | 5 |

Bộ giải mã sửa đúng ở TC1 đến TC3. TC4 giải sai đúng như dự đoán, vì lỗi chùm vượt quá khả năng sửa được bảo đảm của mã.

### 3.2. Chạy trên kit (ILA)

Gửi chuỗi "HELLO WORLD" ở chế độ không lỗi: chuỗi giải mã nhận được là **HELLO WORLD**, tín hiệu `ok = 1`.

### 3.3. Tài nguyên, timing và công suất (sau Implementation)

| LUT | Flip-Flop | BRAM | WNS | Fmax ước tính | Công suất |
|:---:|:---:|:---:|:---:|:---:|:---:|
| 2480 (11,9%) | 4070 (9,8%) | 5,5 (11%) | 2,216 ns | 128,5 MHz | 0,087 W |

Số liệu tính cho toàn hệ thống, gồm cả VIO, ILA và debug hub. Thiết kế đạt timing ở 100 MHz.

---

- Sinh viên: Trần Ngọc Sơn — MSSV: DT070239
- Học phần: Thực tập cơ sở 2 — Học viện Kỹ thuật Mật mã
- GVHD: ThS. Nguyễn Thanh Ngọc
