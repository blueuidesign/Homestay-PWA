---
id: BG8
tieu_de: "Danh sách đơn của sale hiện một đơn hai lần"
loai: BG
trang_thai: cho-test
thuc_hien: [YC11.3@1]
truoc: []
lien_quan: []
nguon: Đợt kiểm thử số liệu 29/12/2026
nguoi: tung
rui_ro: thap
muc_do: thap
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR, chạy migration]
based_on: 786e33e
pr: []
ngay_tao: 2026-12-29
---
## Mục tiêu
"Xem thêm" không lặp dòng.

## Làm tiêu chí nào
YC11.3-NT1

## Đọc
YC11.3@1

## Phạm vi
src/man/S703DanhSach.tsx.

## Không được
Tự sửa dữ liệu cũ.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Sale có hơn 50 đơn mở danh sách. 2. Có đơn mới chen vào. 3. Bấm "Xem thêm".
- Thấy: một đơn hiện hai lần.
- Mong đợi: mỗi đơn một lần.
Gốc: trang sau tính theo số dòng đã đọc, có đơn chen đầu thì lệch một.

## Task
- [ ] BG8-TA1 Code · PR chung với BG6, BG7, BG8 (một nhánh)

## Nhật ký
- 2026-12-29 · Claude (Tùng giao) · tạo và sửa trên nhánh claude/project-thread-b9asbw, chưa gộp

## Bằng chứng
S703DanhSach.test.tsx "BG8": đỏ trước, xanh sau.
