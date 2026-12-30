---
id: US73
tieu_de: "Lịch: hai nút dưới lịch, bỏ ô tóm tắt, lọc theo mã căn và trạng thái"
loai: US
trang_thai: xong
thuc_hien: [YC2.1@6, YC2.5@6, YC7.1@9]
truoc: []
lien_quan: [US70, BG20, US71, US72, US74]
nguon: "Kanban họp 30/12/2026, thẻ k15, k19, k20; Tùng 30/12/2026: có nhiều điểm cần cải tiến và sửa đấy, bạn xem và làm đi"
nguoi: tung
rui_ro: tb
uoc_luong: 1 ngày
thuc_te:
can_duyet: [gộp PR]
based_on: 2f7d1e9
pr: [110]
ngay_tao: 2026-12-30
---
## Mục tiêu
Chủ nhà và sale nhiều căn tìm nhanh căn cần xem trên lịch.

## Làm tiêu chí nào
YC2.1-NT7; YC2.5-NT3, NT4, NT5, NT8, NT9, NT10; YC7.1-NT10

## Đọc
YC2.1, YC2.5, YC7.1

## Phạm vi
CN1 Lịch tháng, CN2 Lịch tuần, S1 Lịch phòng của sale.

## Không được
Đổi dữ liệu database trả cho sale.

## Dừng và hỏi nếu
Lọc cần thêm quyền đọc.

## Task
- [x] US73-TA1 Code · PR #110
- [x] US73-TA2 Test tay · tests/kb/US73-loc-lich.md · Tùng tự thử trên bản thử, không chạy kịch bản của Đức

## Nhật ký
- 2026-12-30 · Claude · code và test trên nhánh claude/project-thread-9o6m5z, chung một PR với các item cùng đợt họp 30/12 · chờ CI
- 2026-12-30 · Claude · gộp PR #110 (Tùng chọn trên thẻ quyết định) · cho-test · staging đã chạy migration
- 2026-12-30 · Tùng · tích trên kanban sau khi thử bản thử: thẻ k15, k19, k20 đạt · cho-test, kịch bản tay của Đức chưa chạy
- 2026-12-30 · Tùng · "xong luôn": bỏ bước Đức test tay · xong

## Bằng chứng
Test unit, database và e2e trên Supabase máy của các tiêu chí ở trên đều qua.
