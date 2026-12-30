---
id: BG24
tieu_de: "Lịch sale xoay ngang bị khuất cột ngày cuối, không cuộn ngang được"
loai: BG
trang_thai: cho-test
thuc_hien: [YC7.1@9]
truoc: []
lien_quan: [US43]
nguon: "Tùng 30/12/2026: ở màn sale, quay ngang ko scroll ngang được, chỉ scroll lên xuống"
nguoi: tung
rui_ro: thap
muc_do: tb
uoc_luong: 0,5 ngày
thuc_te:
can_duyet: [gộp PR]
based_on: 04503cb
pr: [113]
ngay_tao: 2026-12-30
---
## Mục tiêu
Chạm "Xoay ngang" trong trình duyệt có thanh công cụ thì thấy trọn bảy ngày và nút "Xoay dọc". Máy quá ngắn thì cuộn ngang được.

## Làm tiêu chí nào
YC7.1-NT8; HV8-NT3

## Đọc
YC7.1

## Phạm vi
CSS của S1-05 (Lịch phòng sale xoay ngang) và toast khi xoay.

## Không được
Tự xoay theo cảm biến (YC7.1-NT8).

## Dừng và hỏi nếu
Không có.

## Task
- [x] BG24-TA1 Code · PR #113

## Nhật ký
- 2026-12-30 · Claude · khung xoay dùng 100vh nên dài hơn phần nhìn thấy; đổi sang 100dvh, thu gọn hàng đầu · chờ CI
- 2026-12-30 · Claude · gộp PR #113 (Tùng: "gộp") · cho-test · cần thử trên trình duyệt điện thoại thật
