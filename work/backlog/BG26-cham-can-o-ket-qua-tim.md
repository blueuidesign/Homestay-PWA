---
id: BG26
tieu_de: "Chạm căn của tôi, căn tự nhập ở kết quả tìm phòng ra màn Sẽ có ở bản sau"
loai: BG
trang_thai: cho-test
thuc_hien: [YC7.3@1]
truoc: []
lien_quan: [US45, US54, US56]
nguon: "Claude thấy khi soát chức năng chưa làm; Tùng 31/12/2026: sửa 1 nhỏ đi"
nguoi: tung
rui_ro: thap
muc_do: tb
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: bc4220a
pr: [115]
ngay_tao: 2026-12-31
---
## Mục tiêu
Chạm căn của tôi hay căn tự nhập ở kết quả tìm phòng thì mở chi tiết thật của căn đó, quay lại thì kết quả tìm còn nguyên.

## Làm tiêu chí nào
YC7.3-NT6

## Đọc
YC7.3, YC10.1, YC10.3

## Phạm vi
src/man/ManSale.tsx, src/man/S2KetQua.tsx và test cạnh nó.

## Không được
Đổi cách mở căn của chủ nhà (S3).

## Dừng và hỏi nếu
Không có.

## Task
- [x] BG26-TA1 Code · PR #115

## Bằng chứng
- `npx vitest run src/man/S6TabCan.test.tsx`: hai test BG26 đỏ với code cũ, đạt sau khi sửa.

## Nhật ký
- 2026-12-31 · Claude · nối S6-07 Chi tiết căn của tôi, S6-03 Căn tự nhập vào kết quả tìm; sửa căn hay ghi đặt phòng thì phủ lên, kết quả tìm giữ nguyên
- 2026-12-31 · Claude · gộp PR #115 (Tùng: "gộp 115") · cho-test
