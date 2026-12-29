---
id: BG6
tieu_de: "Sửa đơn đã thu đủ làm mất tiền cọc"
loai: BG
trang_thai: cho-test
thuc_hien: [YC5.5@2, YC5.6@2]
truoc: []
lien_quan: []
nguon: Đợt kiểm thử số liệu 29/12/2026
nguoi: tung
rui_ro: cao
muc_do: cao
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR, chạy migration]
based_on: 786e33e
pr: []
ngay_tao: 2026-12-29
---
## Mục tiêu
Sửa đặt phòng đã thu đủ không làm mất tiền cọc.

## Làm tiêu chí nào
YC5.5-NT2, YC5.5-NT3, YC5.5-NT7

## Đọc
YC5.5@2, YC5.6@2

## Phạm vi
supabase/migrations/20261229030000, chi tiết đặt phòng, file xuất, thống kê chủ nhà.

## Không được
Tự sửa dữ liệu cũ.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Đơn 2.200.000đ đã cọc 1.000.000đ. 2. Bấm "Đã thu đủ". 3. Sửa ghi chú rồi lưu. 4. Bấm "Hoàn tác".
- Thấy: còn lại 2.200.000đ, file xuất Đã cọc 0đ.
- Mong đợi: còn lại 1.200.000đ, Đã cọc 1.000.000đ.
Gốc: form sửa không gửi tiền cọc khi đã thanh toán và database ghi đè cọc thành trống. Dữ liệu đã bị mất cọc trước bản sửa không tự khôi phục được.

## Task
- [ ] BG6-TA1 Code · PR chung với BG6, BG7, BG8 (một nhánh)

## Nhật ký
- 2026-12-29 · Claude (Tùng giao) · tạo và sửa trên nhánh claude/project-thread-b9asbw, chưa gộp

## Bằng chứng
tests/db/97_bg6_bg7_tien_da_thu.sql đỏ trên code cũ, xanh sau sửa.
