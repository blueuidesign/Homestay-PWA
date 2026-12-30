---
id: BG18
tieu_de: "Đêm sale đã đặt phải hiện tên sale đó, không phải Kín"
loai: BG
trang_thai: cho-test
thuc_hien: [YC7.1@7, YC7.4@7]
truoc: []
lien_quan: [US43, US46]
nguon: Tùng 30/12/2026
nguoi: tung
rui_ro: cao
muc_do: trung
uoc_luong: 2 giờ
thuc_te:
can_duyet: [gộp PR, chạy migration]
based_on: 9d8ee75
pr: [109]
ngay_tao: 2026-12-30
---
## Mục tiêu
Sale nhìn lịch là biết đêm nào mình đã đặt, đêm nào người khác đặt.

## Làm tiêu chí nào
YC7.1-NT9, YC7.4-NT8

## Đọc
QT2.1, YC7.1, YC7.4, QD11

## Phạm vi
supabase/migrations/20261230020000_bg18_ten_sale_dem_da_dat.sql, src/lib/lichSale.ts, src/lib/dichVuLichSale.ts, src/lib/ketQuaTim.ts, src/lib/chiTietCanSale.ts, src/lib/dichVuChiTietCanSale.ts, src/man/S1LichSale.tsx, src/man/S3ChiTietCan.tsx, src/man/S4LichTuanKetQua.tsx.

## Không được
Trả tên sale này cho sale khác, trả tên khách.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Sale gửi yêu cầu đặt phòng, chủ nhà nhận. 2. Sale mở tab Lịch.
- Thấy: đêm đó ghi "Kín" như đêm người khác đặt.
- Mong đợi: ghi tên sale; sale khác thấy "Kín".

## Task
- [x] BG18-TA1 Code · PR #109

## Nhật ký
- 2026-12-30 · Claude · Thêm ten_sale vào lịch sale và chi tiết căn, chỉ trả cho chính sale đứng tên; ô hẹp nên ghi tên gọi, tên dài bị cắt cuối

## Bằng chứng
tests/db/99_bg18_ten_sale_dem_da_dat.sql; test database lọc YC7. 304 qua, 0 hỏng; 3 phép thử làm hỏng đạt; test unit của lịch, tìm phòng, S1, S2, S3 qua.
