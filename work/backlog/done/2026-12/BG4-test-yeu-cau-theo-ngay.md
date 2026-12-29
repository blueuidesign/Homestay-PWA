---
id: BG4
tieu_de: "Test database Y7 hết hạn đỏ từ 02/12/2026 vì dùng giờ thật"
loai: BG
trang_thai: xong
thuc_hien: [YC11.3]
truoc: [US60]
lien_quan: [BG3, US66]
nguon: CI PR #97 (BG3) đỏ ở job database
nguoi: tung
rui_ro: thap
muc_do: thap
uoc_luong: 30 phút
thuc_te:
can_duyet: []
based_on: 3d06ae8
pr: [98]
ngay_tao: 2026-12-10
---
## Mục tiêu
Test YC11.3-NT4 (Y7 quá 2 tuần mà việc hết hạn chưa chạy thì đọc ra "Hết hạn" vì quá 14 ngày) qua dù chạy ngày nào.

## Làm tiêu chí nào
YC11.3-NT4

## Đọc
YC11.3

## Phạm vi
tests/db/76_us60_ds_dat_phong_sale.sql (chỉ dữ liệu dựng của Y7, không đổi câu kiểm).

## Không được
Đổi câu kiểm, đổi hàm database.

## Dừng và hỏi nếu
Phải đổi kết quả mong đợi của test.

## Tái hiện
Máy: CI và Postgres 16 trên máy cloud, ngày 10/12/2026.
1. `CHI_FILE_CO_MA=1 scripts/test-db.sh YC11.3`.
- Thấy: Y7 ra `qua_ngay_nhan`.
- Mong đợi: `qua_14_ngay`.
Gốc: dữ liệu dựng đặt hạn của Y7 là `now() - 1 giờ` (giờ thật). Ngày nhận Y7 là 01/12/2026 cố định, nên từ 02/12/2026 hạn rơi sau ngày nhận và hàm `het_han_vi` đúng khi trả "quá ngày nhận". Code app không sai.

## Task
- [x] BG4-TA1 Code

## Nhật ký
- 2026-12-29 · Claude · gộp PR #98 theo lời Tùng 29/12 ("gộp đo"), CI xanh; chỉ sửa test, không có màn nên xong
- 2026-12-10 · Claude · tạo từ CI PR #97 đỏ; hạn của Y7 đặt mốc cố định 29/09/2026 (gửi 15/09 + 14 ngày) · 20 phút

## Bằng chứng
- `CHI_FILE_CO_MA=1 scripts/test-db.sh YC11.3`: trước khi sửa 30 qua 1 hỏng (đúng như CI), sau sửa 31 qua.
