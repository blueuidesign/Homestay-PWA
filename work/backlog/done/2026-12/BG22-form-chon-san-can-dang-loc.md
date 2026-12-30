---
id: BG22
tieu_de: "Form đặt phòng không chọn sẵn căn đang lọc ở lịch"
loai: BG
trang_thai: xong
thuc_hien: [YC5.1@13]
truoc: []
lien_quan: [US72, US73]
nguon: "Tùng 30/12/2026, chọn Test1 ở lịch rồi bấm Đặt phòng thì form lại chọn 1234T"
nguoi: tung
rui_ro: thap
muc_do: tb
uoc_luong: 0,5 ngày
thuc_te:
can_duyet: [gộp PR]
based_on: b78c712
pr: [111]
ngay_tao: 2026-12-30
---
## Mục tiêu
Đang lọc một căn ở lịch rồi bấm "Đặt phòng" thì form chọn sẵn đúng căn đó.

## Làm tiêu chí nào
YC5.1-NT9

## Đọc
YC5.1

## Phạm vi
Nút "Đặt phòng" ở lịch tháng, lịch tuần; địa chỉ /dat-phong/moi/<căn>; form Thêm đặt phòng nhận căn không kèm ngày (sửa luôn chỗ sale bấm "Đặt phòng" ở căn của mình).

## Không được
Đổi cách form đọc lại nháp khi lịch không lọc căn nào.

## Dừng và hỏi nếu
Không có.

## Task
- [x] BG22-TA1 Code · PR #111

## Nhật ký
- 2026-12-30 · Claude · code và test, chung PR #111 với BG21 · chờ CI
- 2026-12-30 · Claude · gộp PR #111 (Tùng: "gộp") · cho-test
- 2026-12-30 · Tùng · test tay trên điện thoại đạt ("trên mobie test ok") · xong
