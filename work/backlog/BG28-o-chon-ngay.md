---
id: BG28
tieu_de: "Lịch chọn ngày ở form đặt phòng xấu, ô tìm ở Lịch phòng dính vào thanh tiêu đề"
loai: BG
trang_thai: cho-test
thuc_hien: [YC5.1@1, YC7.1@1]
truoc: []
lien_quan: [US26, US43, US44, US57]
nguon: "Tùng 31/12/2026: dropdown ngày nhận phòng quá xấu. Màn hình lịch phòng search box dính vào header rồi"
nguoi: tung
rui_ro: thap
muc_do: nhe
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: d544048
pr: [119]
ngay_tao: 2026-12-31
---
## Mục tiêu
Chạm ô ngày thì mở lịch tháng của app, giống nhau trên mọi máy. Ô tìm ở Lịch phòng của sale cách thanh tiêu đề.

## Làm tiêu chí nào
YC5.1 bước 3, 3b; YC7.1 bước 10

## Đọc
YC5.1, YC7.1, YC7.2

## Phạm vi
src/chung/ONgay.tsx và sáu màn đang dùng ô ngày của trình duyệt (CN4, S1-02, S6-05, CN6, P8, Q3); S1LichSale.css.

## Không được
Đổi luật ngày: số đêm, ngày trả, ngày sớm nhất chọn được.

## Dừng và hỏi nếu
Không có.

## Task
- [x] BG28-TA1 Code · PR #119

## Bằng chứng
- `src/chung/ONgay.test.tsx`; chụp ở màn 360 px và màn máy tính.

## Nhật ký
- 2026-12-31 · Claude (Tùng giao) · thay ô ngày của trình duyệt ở cả sáu màn; vẫn gõ được ngày bằng bàn phím; chữ "2 đêm", "Tùy chọn" không còn xuống dòng ở máy hẹp
- 2026-12-31 · Claude · chữ trên ô rút còn "T5 31/12/26" để không bị cắt ở Tìm phòng máy 360 px, biểu tượng cách viền 12 px
- 2026-12-31 · Claude · gộp PR #119 (Tùng: "gộp 119") · cho-test
