---
id: US71
tieu_de: "Giá: chữ đêm thường, khoảng giá, sửa và xóa giá dịp"
loai: US
trang_thai: xong
thuc_hien: [YC4.2@8, YC4.3@8, YC4.4@8, YC4.5@8, YC4.6@8]
truoc: []
lien_quan: [US70, BG20, US72, US73, US74]
nguon: "Kanban họp 30/12/2026, thẻ k11, k12, k13, k21; Tùng 30/12/2026: có nhiều điểm cần cải tiến và sửa đấy, bạn xem và làm đi"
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
Chủ nhà hiểu Chủ nhật tính giá nào, thấy giá đang có khi đặt nhiều căn, biết đang chép tháng năm nào, và sửa hay xóa được giá dịp đã lưu.

## Làm tiêu chí nào
YC4.2-NT12; YC4.3-NT11, NT12; YC4.4-NT8; YC4.5-NT9

## Đọc
YC4.2, YC4.3, YC4.4, YC4.5, YC4.6

## Phạm vi
Tab Giá, đặt giá nhiều căn, sao chép giá, ngày tính giá cuối tuần; migration 20261230100000.

## Không được
Đổi tiền của đặt phòng đã ghi khi sửa giá.

## Dừng và hỏi nếu
Phải đổi quyền sửa giá.

## Task
- [x] US71-TA1 Code · PR #110
- [x] US71-TA2 Test tay · tests/kb/US71-gia-dip.md · Tùng tự thử trên bản thử, không chạy kịch bản của Đức

## Nhật ký
- 2026-12-30 · Claude · code và test trên nhánh claude/project-thread-9o6m5z, chung một PR với các item cùng đợt họp 30/12 · chờ CI
- 2026-12-30 · Claude · gộp PR #110 (Tùng chọn trên thẻ quyết định) · cho-test · staging đã chạy migration
- 2026-12-30 · Tùng · tích trên kanban sau khi thử bản thử: thẻ k11, k12, k13, k21 đạt · cho-test, kịch bản tay của Đức chưa chạy
- 2026-12-30 · Tùng · "xong luôn": bỏ bước Đức test tay · xong

## Bằng chứng
Test unit, database và e2e trên Supabase máy của các tiêu chí ở trên đều qua.
