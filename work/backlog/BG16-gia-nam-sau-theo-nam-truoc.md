---
id: BG16
tieu_de: "Giá năm 2027 phải lấy theo giá năm 2026 khi chưa đặt riêng"
loai: BG
trang_thai: cho-test
thuc_hien: [YC4.2@7, YC4.5@7]
truoc: []
lien_quan: [BG11, US21, US24]
nguon: Tùng 29/12/2026
nguoi: tung
rui_ro: cao
muc_do: trung
uoc_luong: 2 giờ
thuc_te:
can_duyet: [gộp PR, chạy migration]
based_on: 64a41a7
pr: [107]
ngay_tao: 2026-12-29
---
## Mục tiêu
Sang năm mới mà chưa đặt giá thì căn vẫn có giá, sale không thấy "Chưa có giá".

## Làm tiêu chí nào
YC4.2-NT9, YC4.2-NT10, YC4.2-NT11, YC4.5-NT8

## Đọc
QT5.3, YC4.2, YC4.5

## Phạm vi
supabase/migrations/20261229160000_bg16_gia_theo_nam_truoc.sql, src/lib/gia.ts, src/lib/dichVuGia.ts, src/man/CN6GiaCan.tsx.

## Không được
Chép giá vào bảng, đổi tiền đặt phòng đã có, cho giá dịp lặp sang năm sau.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Căn đã có giá các tháng năm 2026. 2. Tab Giá, chọn năm 2027.
- Thấy: 12 ô "Chưa đặt", sale thấy "Chưa có giá".
- Mong đợi: tháng nào 2026 có giá thì 2027 có giá đó.

## Task
- [x] BG16-TA1 Code · PR #107

## Nhật ký
- 2026-12-29 · Claude · Tính lúc đọc, không chép dữ liệu; giá lễ không theo (YC4-H8) · PR #107, Tùng cho gộp; e2e gia-thang đổi theo NT11

## Bằng chứng
tests/db/99_bg16_gia_theo_nam_truoc.sql, src/lib/gia.test.ts, src/man/CN6GiaCan.test.tsx; test database lọc YC4.2, YC4.5 xanh; 3 phép thử làm hỏng đạt.
