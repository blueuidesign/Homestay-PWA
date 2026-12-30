---
id: BG23
tieu_de: "Form đặt phòng bỏ mất ngày đang chọn ở lịch"
loai: BG
trang_thai: xong
thuc_hien: [YC5.1@14]
truoc: []
lien_quan: [US72, BG22]
nguon: "Tùng 30/12/2026: chọn một ngày ở quá khứ rồi bấm Đặt phòng thì chưa có thông báo và form nhảy về ngày ở tương lai"
nguoi: tung
rui_ro: thap
muc_do: tb
uoc_luong: 0,5 ngày
thuc_te:
can_duyet: [gộp PR]
based_on: 6392b7b
pr: [112]
ngay_tao: 2026-12-30
---
## Mục tiêu
Chọn một ngày trên lịch rồi bấm "Đặt phòng" thì form giữ đúng ngày đó và báo ngay nếu ngày đã qua.

## Làm tiêu chí nào
YC5.1-NT10; YC5.1-NT11

## Đọc
YC5.1

## Phạm vi
Nút "Đặt phòng" ở lịch tháng, dòng báo trong form Thêm đặt phòng.

## Không được
Bỏ câu hỏi lại lúc lưu (YC5.3-NT8).

## Dừng và hỏi nếu
Không có.

## Task
- [x] BG23-TA1 Code · PR #112

## Nhật ký
- 2026-12-30 · Claude · code và test trên nhánh claude/project-thread-9o6m5z · chờ CI
- 2026-12-30 · Claude · gộp PR #112 (Tùng: "gộp") · cho-test
- 2026-12-30 · Tùng · thử trên bản thử đạt ("còn những cái kia đã test xong rồi") · xong
