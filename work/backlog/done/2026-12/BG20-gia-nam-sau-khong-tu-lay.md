---
id: BG20
tieu_de: "Giá năm sau không tự lấy theo năm trước"
loai: BG
trang_thai: xong
thuc_hien: [YC4.2@8, YC4.5@8]
truoc: []
lien_quan: [US70, US71, US72, US73, US74, BG16]
nguon: "Kanban họp 30/12/2026, thẻ k02; Tùng 30/12/2026: có nhiều điểm cần cải tiến và sửa đấy, bạn xem và làm đi"
nguoi: tung
rui_ro: cao
muc_do: tb
uoc_luong: 1 ngày
thuc_te:
can_duyet: [gộp PR]
based_on: 2f7d1e9
pr: [110]
ngay_tao: 2026-12-30
---
## Mục tiêu
Tháng của năm sau chưa đặt giá thì ghi "Chưa đặt", không tự lấy giá năm trước. Đảo lại BG16.

## Làm tiêu chí nào
YC4.2-NT9; YC4.5-NT8

## Đọc
YC4.2, YC4.5

## Phạm vi
Hàm giá từng đêm và sao chép giá (migration 20261230090000), dòng nhắc ở tab Giá, test BG16 thay bằng test BG20.

## Không được
Đổi tiền của đặt phòng đã ghi.

## Dừng và hỏi nếu
Có đặt phòng đổi tiền theo.

## Task
- [x] BG20-TA1 Code · PR #110

## Nhật ký
- 2026-12-30 · Claude · code và test trên nhánh claude/project-thread-9o6m5z, chung một PR với các item cùng đợt họp 30/12 · chờ CI
- 2026-12-30 · Claude · gộp PR #110 (Tùng chọn trên thẻ quyết định) · cho-test · staging đã chạy migration
- 2026-12-30 · Tùng · tích xong thẻ k02 trên kanban sau khi thử bản thử · xong

## Bằng chứng
Test unit, database và e2e trên Supabase máy của các tiêu chí ở trên đều qua.
