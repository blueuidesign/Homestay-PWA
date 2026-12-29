---
id: BG5
tieu_de: "Chạm ô chèn ở Mẫu tin rồi gõ tiếp ngay thì ô chèn sau vào sai chỗ"
loai: BG
trang_thai: cho-test
thuc_hien: [YC8.2]
truoc: [US49]
lien_quan: [US67]
nguon: CI PR #99 (US67) đỏ ở e2e mau-tin.spec.ts, không thuộc phần US67
nguoi: tung
rui_ro: thap
muc_do: thap
uoc_luong: 1 giờ
thuc_te:
can_duyet: []
based_on: 3d06ae8
pr: [100]
ngay_tao: 2026-12-10
---
## Mục tiêu
Ở P11 · Mẫu tin gửi khách, chạm một ô chèn rồi gõ tiếp ngay thì ô chèn sau vẫn vào đúng chỗ con trỏ (YC8.2-NT1).

## Làm tiêu chí nào
YC8.2-NT1

## Đọc
YC8.2

## Phạm vi
src/man/P11MauTin.tsx và src/man/P11MauTin.test.tsx.

## Không được
Đổi cách chèn ô (chenO), đổi e2e.

## Dừng và hỏi nếu
Tài liệu không nói rõ. Cần sửa file ngoài phạm vi.

## Tái hiện
Máy: CI GitHub (e2e Chromium 390×844, máy chậm). Chưa thấy trên điện thoại thật; người gõ nhanh trên máy yếu có thể gặp.
1. Mở P11, xóa mẫu còn "[Tên sale] gửi anh chị căn trống ", chạm "[Ngày]".
2. Gõ ngay ":" và xuống dòng, chạm "[Danh sách căn]".
- Thấy: "[Ngày][Danh sách căn]:" (ô chèn vào trước chữ vừa gõ).
- Mong đợi: "[Ngày]:" rồi dòng mới "[Danh sách căn]".
Gốc: sau khi chèn, app đặt lại con trỏ ở khung hình kế tiếp (requestAnimationFrame). Người gõ trước khung hình đó thì lệnh kéo con trỏ về chỗ cũ, sự kiện select ghi lại chỗ cũ.

## Task
- [x] BG5-TA1 Code · PR #100

## Nhật ký
- 2026-12-29 · Claude · gộp PR #100 theo lời Tùng 29/12 ("ok làm ddi"), CI xanh, sang cho-test
- 2026-12-10 · Claude · tạo từ CI PR #99 đỏ; chỉ đặt lại con trỏ khi ô chưa đổi từ lúc chèn · 30 phút

## Bằng chứng
- `npx vitest run src/man/P11MauTin.test.tsx -t BG5`: trước khi sửa đỏ đúng như CI ("[Ngày][Danh sách căn]:"), sau sửa 13 test của file qua. `npm run typecheck` qua.
