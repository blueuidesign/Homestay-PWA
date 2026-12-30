---
id: BG17
tieu_de: "Kết quả tìm phòng thiếu ảnh căn, Thêm lịch ghi mã view, Mức cộng lộ mã màn"
loai: BG
trang_thai: cho-test
thuc_hien: [YC7.3@1, YC6.3@2, YC7.5@1]
truoc: []
lien_quan: [US45, US37, US47]
nguon: Claude thấy khi dựng demo chủ nhà và sale 30/12/2026
nguoi: tung
rui_ro: thap
muc_do: thap
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: 9d8ee75
pr: [108]
ngay_tao: 2026-12-30
---
## Mục tiêu
Ba màn người dùng nhìn thấy khi demo hiện đúng như thiết kế.

## Làm tiêu chí nào
YC7.3-NT7, YC6.3-NT2 (phần thông tin sơ lược từng căn), YC7.5 bước 5

## Đọc
YC7.3, YC6.3, YC7.5

## Phạm vi
src/lib/dichVuTimPhong.ts, src/man/S2KetQua.tsx, src/man/S2KetQua.css, src/lib/dichVuLinkMoi.ts, src/man/P10MucCong.tsx và test cạnh chúng. Thêm tests/e2e/supabase/luong-chu-sale.spec.ts (Luồng 6, ngày cuối tháng).

## Không được
Đổi migration, quyền, giá.

## Dừng và hỏi nếu
Sale phải có quyền mới mới đọc được ảnh.

## Tái hiện
1. Sale tìm phòng theo ngày: ô ảnh ở mỗi thẻ căn trống. Mong đợi: ảnh đầu của căn như hình S2.
2. Sale mở link mời của chủ nhà có căn view biển: ghi "2PN · 3 giường · bien". Mong đợi: "view biển".
3. Sale mở Mức cộng giá mặc định: ghi chú có "(S3)". Mong đợi: không có mã màn.

## Task
- [x] BG17-TA1 Code · PR #108

## Nhật ký
- 2026-12-30 · Claude · Tự tìm khi dựng demo, sửa trên nhánh claude/project-thread-pcvu14 · PR #108, chờ Tùng cho gộp
- 2026-12-30 · Claude · e2e Luồng 6 (EN15) đỏ vì chọn ngày sai khi chạy ngày 30, main cũng đỏ; sửa cách chọn ngày của test ở PR #108
- 2026-12-30 · Claude · gộp PR #108 (Tùng: "gộp đi") · cho-test · chưa bấm thử trên bản thử

## Bằng chứng
Test unit của 5 file đổi: 4 test đỏ trước, xanh sau.
