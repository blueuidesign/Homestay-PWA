---
id: US72
tieu_de: "Form đặt phòng: thêm sale tại chỗ, đổi căn dời ngày, hỏi lại ngày đã qua"
loai: US
trang_thai: xong
thuc_hien: [YC5.1@12, YC5.2@12, YC5.3@12, YC10.4@7]
truoc: []
lien_quan: [US70, BG20, US71, US73, US74]
nguon: "Kanban họp 30/12/2026, thẻ k04, k14, k16, k17, k18, k22 đến k24; Tùng 30/12/2026: có nhiều điểm cần cải tiến và sửa đấy, bạn xem và làm đi"
nguoi: tung
rui_ro: cao
uoc_luong: 1 ngày
thuc_te:
can_duyet: [gộp PR]
based_on: 2f7d1e9
pr: [110]
ngay_tao: 2026-12-30
---
## Mục tiêu
Ghi đặt phòng nhanh hơn và không ghi nhầm vào ngày đã qua.

## Làm tiêu chí nào
YC5.1-NT7, NT8; YC5.2-NT3, NT14; YC5.3-NT8; YC10.4-NT11

## Đọc
YC5.1, YC5.2, YC5.3, YC10.4

## Phạm vi
CN4 Thêm đặt phòng, sửa đặt phòng (chữ "Tổng tiền"), form ghi đặt phòng cho căn tự nhập.

## Không được
Chặn ghi bù. Cho sale chưa kết nối đứng tên đặt phòng.

## Dừng và hỏi nếu
Muốn sale chưa có tài khoản đứng tên đặt phòng.

## Task
- [x] US72-TA1 Code · PR #110
- [x] US72-TA2 Test tay · tests/kb/US72-form-dat-phong.md · Tùng tự thử trên bản thử, không chạy kịch bản của Đức

## Nhật ký
- 2026-12-30 · Claude · code và test trên nhánh claude/project-thread-9o6m5z, chung một PR với các item cùng đợt họp 30/12 · chờ CI
- 2026-12-30 · Claude · gộp PR #110 (Tùng chọn trên thẻ quyết định) · cho-test · staging đã chạy migration
- 2026-12-30 · Tùng · tích trên kanban sau khi thử bản thử: thẻ k04, k14, k16, k18, k22 đến k24, k17 đạt · cho-test, kịch bản tay của Đức chưa chạy
- 2026-12-30 · Tùng · "xong luôn": bỏ bước Đức test tay · xong

## Bằng chứng
Test unit, database và e2e trên Supabase máy của các tiêu chí ở trên đều qua.
