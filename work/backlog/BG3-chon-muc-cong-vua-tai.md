---
id: BG3
tieu_de: "Bấm mức cộng ngay khi màn Chi tiết căn vừa hiện thì giá bán nhảy về mức cũ"
loai: BG
trang_thai: cho-test
thuc_hien: [YC7.4]
truoc: [US46]
lien_quan: [US66]
nguon: CI PR #95 (US66) đỏ ở test YC7.4-NT1 màn S3
nguoi: tung
rui_ro: thap
muc_do: thap
uoc_luong: 1 giờ
thuc_te:
can_duyet: []
based_on: c2a77d8
pr: [97]
ngay_tao: 2026-12-10
---
## Mục tiêu
Sale mở màn S3 · Chi tiết căn, bấm chip mức cộng ngay khi màn vừa hiện thì giá bán đổi theo chip đã bấm (YC7.4-NT1), không nhảy về mức cũ.

## Làm tiêu chí nào
YC7.4-NT1

## Đọc
YC7.4

## Phạm vi
src/man/S3ChiTietCan.tsx và src/man/S3ChiTietCan.test.tsx.

## Không được
Đổi cách tính giá bán, đổi hàm database.

## Dừng và hỏi nếu
Tài liệu không nói rõ. Cần sửa file ngoài phạm vi. Cần quyền trong CL4.

## Tái hiện
Máy: CI GitHub (máy chậm), test unit. Chưa thấy trên điện thoại thật nhưng máy yếu có thể gặp.
1. Sale mở S3 · Chi tiết căn 1509, mức cộng mặc định +400k.
2. Bấm "+200k" ngay khi màn vừa hiện.
- Thấy: giá bán 3.000.000đ (mức cũ), chip "Mặc định" sáng lại.
- Mong đợi: giá bán 2.600.000đ.
Gốc: `ThanS3` đặt lại lựa chọn theo database trong `useEffect([ct])`. Effect lần đầu chạy trễ hơn cú bấm nên ghi đè lựa chọn vừa bấm.

## Task
- [x] BG3-TA1 Code

## Nhật ký
- 2026-12-29 · Claude · gộp PR #97 theo lời Tùng 29/12 ("gộp đo"), CI xanh, sang cho-test
- 2026-12-10 · Claude · tạo từ CI PR #95 đỏ (test S3 YC7.4-NT1, không thuộc phần US66)
- 2026-12-10 · Claude · bỏ effect, so `ct` ngay khi vẽ; test unit tái hiện bằng MutationObserver ngoài act · 40 phút

## Bằng chứng
- `npx vitest run src/man/S3ChiTietCan.test.tsx -t BG3`: trước khi sửa đỏ đúng như CI ("expected 3.000.000đ to be 2.600.000đ"), sau sửa 17 test qua.
- `npm run typecheck` qua.
