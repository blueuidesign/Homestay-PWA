---
id: BG29
tieu_de: "Chọn một mục ở Thêm lọc mà nút đó không đổi màu"
loai: BG
trang_thai: cho-test
thuc_hien: [YC7.1@1, YC2.5@1]
truoc: []
lien_quan: [US43]
nguon: "Tùng 31/12/2026: thêm lọc khi ấn vào 1 lựa chọn thì ko thấy lựa chọn đó có gì thay đổi"
nguoi: tung
rui_ro: thap
muc_do: nhe
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: d544048
pr: [119]
ngay_tao: 2026-12-31
---
## Mục tiêu
Chạm một mục ở "Thêm lọc" thì thấy ngay mục đó đang được chọn.

## Làm tiêu chí nào
YC7.1 bước 7a, YC2.5 bước 21

## Đọc
YC7.1, YC2.5

## Phạm vi
src/man/LocLich.tsx, LocLich.css.

## Không được
Đổi cách lọc.

## Dừng và hỏi nếu
Không có.

## Task
- [x] BG29-TA1 Code · PR #119

## Bằng chứng
- `tests/e2e/supabase/lich-sale.spec.ts` kiểm màu thật của chip: đỏ với CSS cũ, đạt sau khi sửa.

## Nhật ký
- 2026-12-31 · Claude (Tùng giao) · hai luật màu ngang sức nên file nạp sau thắng, màu "đang chọn" bị đè. Chung PR với BG28 vì cùng nhánh, chưa gộp
- 2026-12-31 · Claude · gộp PR #119 (Tùng: "gộp 119") · cho-test
