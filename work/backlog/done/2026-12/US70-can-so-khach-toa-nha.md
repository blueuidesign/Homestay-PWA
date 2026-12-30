---
id: US70
tieu_de: "Căn: số khách tối đa, chọn tòa nhà, nút Thêm căn trên đầu"
loai: US
trang_thai: xong
thuc_hien: [YC3.1@7, YC3.2@7, YC3.4@7, YC3.5@7, YC10.3@7]
truoc: []
lien_quan: [BG20, US71, US72, US73, US74]
nguon: "Kanban họp 30/12/2026, thẻ k03, k05 đến k10; Tùng 30/12/2026: có nhiều điểm cần cải tiến và sửa đấy, bạn xem và làm đi"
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
Chủ nhà nhiều căn thêm căn không phải kéo xuống cuối, chọn tòa có sẵn thay vì gõ, và ghi được số khách tối đa thay cho số giường.

## Làm tiêu chí nào
YC3.1-NT3, NT4, NT6, NT7; YC3.4-NT5, NT6; YC3.5-NT4; YC10.3-NT2, NT5

## Đọc
YC3.1, YC3.2, YC3.4, YC3.5, YC10.3

## Phạm vi
Màn tab Căn, form thêm và sửa căn, căn tự nhập, mọi chỗ hiện "2PN · 3 giường"; icon ở màn chọn vai và màn chưa có căn; migration 20261230080000; supabase/nap/toa-nha-ha-long.sql.

## Không được
Xóa cột số giường cũ. Nạp tòa nhà vào migration.

## Dừng và hỏi nếu
Danh sách tòa phải dùng nguồn trả tiền.

## Task
- [x] US70-TA1 Code · PR #110
- [x] US70-TA2 Test tay · tests/kb/US70-can-khach.md · Tùng tự thử trên bản thử, không chạy kịch bản của Đức

## Nhật ký
- 2026-12-30 · Claude · code và test trên nhánh claude/project-thread-9o6m5z, chung một PR với các item cùng đợt họp 30/12 · chờ CI
- 2026-12-30 · Claude · gộp PR #110 (Tùng chọn trên thẻ quyết định) · cho-test · staging đã chạy migration
- 2026-12-30 · Tùng · tích trên kanban sau khi thử bản thử: thẻ k05 đến k10, k03 đạt · cho-test, kịch bản tay của Đức chưa chạy
- 2026-12-30 · Tùng · "xong luôn": bỏ bước Đức test tay · xong

## Bằng chứng
Test unit, database và e2e trên Supabase máy của các tiêu chí ở trên đều qua.
