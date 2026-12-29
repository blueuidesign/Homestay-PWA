---
id: BG7
tieu_de: "Rớt mạng, sửa số rồi bấm lại thì báo đã lưu số mới"
loai: BG
trang_thai: cho-test
thuc_hien: [YC5.3@2]
truoc: []
lien_quan: []
nguon: Đợt kiểm thử số liệu 29/12/2026
nguoi: tung
rui_ro: cao
muc_do: cao
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR, chạy migration]
based_on: 786e33e
pr: [101]
ngay_tao: 2026-12-29
---
## Mục tiêu
Không báo đã lưu khi database đang giữ số cũ.

## Làm tiêu chí nào
YC5.3-NT4, QT5.6

## Đọc
YC5.3

## Phạm vi
Bốn lệnh ghi có mã lần gửi (đặt phòng, sale tự ghi, yêu cầu) và form CN4, S6-05.

## Không được
Tự sửa dữ liệu cũ.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Bấm lưu lúc mạng rớt sau khi database đã ghi. 2. Sửa tiền hay ngày. 3. Bấm lại.
- Thấy: app báo đã lưu, database giữ số cũ.
- Mong đợi: app báo lần trước đã lưu, phần sửa chưa lưu.
Gốc: database thấy trùng mã thì trả đơn cũ mà không so nội dung.

## Task
- [x] BG7-TA1 Code · PR #101

## Nhật ký
- 2026-12-29 · Claude (Tùng giao) · tạo và sửa trên nhánh claude/project-thread-b9asbw, chưa gộp
- 2026-12-29 · Claude · gộp PR #101 (Tùng: "gộp luôn đi"), staging đã chạy migration 20261229030000 · cho-test

## Bằng chứng
tests/db/97 (phần BG7), CN4ThemDatPhong.test.tsx, S605GhiDatPhong.test.tsx: đỏ trước, xanh sau.
