---
id: US74
tieu_de: "Sale thêm, sửa và đặt phòng cho căn của mình"
loai: US
trang_thai: xong
thuc_hien: [YC10.1@7, YC7.1@9]
truoc: []
lien_quan: [US70, BG20, US71, US72, US73]
nguon: "Kanban họp 30/12/2026, thẻ k04; Tùng 30/12/2026: có nhiều điểm cần cải tiến và sửa đấy, bạn xem và làm đi"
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
Sale có căn riêng tự ghi căn, giá và đặt phòng ngay trong phần của sale, không còn dòng "sẽ có ở bản sau".

## Làm tiêu chí nào
YC10.1-NT12, NT13, NT14

## Đọc
YC10.1, YC7.1

## Phạm vi
Tab Căn của sale, S6-07 Căn của tôi, dùng lại màn của chủ nhà qua src/man/ViecCanCuaToi.tsx; nút "Thêm căn thủ công" ở màn chưa có nguồn phòng.

## Không được
Đổi quyền hay migration. Cho sale sửa căn của chủ nhà.

## Dừng và hỏi nếu
Database từ chối người giữ căn vì vai sale.

## Task
- [x] US74-TA1 Code · PR #110
- [x] US74-TA2 Test tay · tests/kb/US74-can-cua-sale.md · Tùng tự thử trên bản thử, không chạy kịch bản của Đức

## Nhật ký
- 2026-12-30 · Claude · code và test trên nhánh claude/project-thread-9o6m5z, chung một PR với các item cùng đợt họp 30/12 · chờ CI
- 2026-12-30 · Claude · gộp PR #110 (Tùng chọn trên thẻ quyết định) · cho-test · staging đã chạy migration
- 2026-12-30 · Tùng · tích trên kanban sau khi thử bản thử: thẻ k04 đạt · cho-test, kịch bản tay của Đức chưa chạy
- 2026-12-30 · Tùng · "xong luôn": bỏ bước Đức test tay · xong

## Bằng chứng
Test unit, database và e2e trên Supabase máy của các tiêu chí ở trên đều qua.
