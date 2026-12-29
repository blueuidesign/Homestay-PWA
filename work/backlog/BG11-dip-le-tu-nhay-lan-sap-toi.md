---
id: BG11
tieu_de: "Bấm dịp lễ phải tự nhảy đúng dải ngày của lần sắp tới"
loai: BG
trang_thai: cho-test
thuc_hien: [YC4.3@6]
truoc: []
lien_quan: [BG10, US22]
nguon: Tùng 29/12/2026 kèm ảnh màn giá ngày lễ
nguoi: tung
rui_ro: cao
muc_do: trung
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: 587109a
pr: [103]
ngay_tao: 2026-12-29
---
## Mục tiêu
Bấm một dịp là có đúng ngày, không phải đổi năm; chỉnh ngày sau đó nếu muốn.

## Làm tiêu chí nào
YC4.3-NT1, YC4.3-NT10

## Đọc
YC4.3

## Phạm vi
src/man/CN6GiaDip.tsx, src/man/CN6GiaCan.tsx.

## Không được
Tự sửa dữ liệu cũ.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Hôm nay 29/12/2026, tab Giá năm 2026. 2. Bấm "Quốc khánh 2/9".
- Thấy: ngày vẫn là 29/12/2026.
- Mong đợi: 02/09/2027 đến 05/09/2027.
Gốc: yêu cầu cũ chỉ lấy dải của năm đang chọn ở tab Giá.

## Task
- [x] BG11-TA1 Code · PR #103

## Nhật ký
- 2026-12-29 · Claude · Tùng yêu cầu tự nhảy đúng dải ngày; sửa trên nhánh claude/project-thread-b9asbw, chưa gộp

## Bằng chứng
src/man/CN6GiaDip.test.tsx YC4.3-NT1 (đổi theo yêu cầu mới), YC4.3-NT10.
