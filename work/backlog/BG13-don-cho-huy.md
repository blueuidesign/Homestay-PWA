---
id: BG13
tieu_de: "Đơn đang chờ hủy vẫn sửa và thu tiền được, lời xin treo mãi"
loai: BG
trang_thai: cho-test
thuc_hien: [YC5.8@9]
truoc: []
lien_quan: [BG12]
nguon: Tùng chốt 29/12/2026 sau đợt kiểm thử số liệu
nguoi: tung
rui_ro: cao
muc_do: trung
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR, chạy migration]
based_on: bbea469
pr: [105]
ngay_tao: 2026-12-29
---
## Mục tiêu
Đơn đang chờ hủy có số đứng yên, và không treo mãi.

## Làm tiêu chí nào
YC5.8

## Đọc
YC5.8

## Phạm vi
supabase/migrations/20261229130000_bg13_cho_huy.sql, src/man/KhoiHuyDatPhong.tsx, src/lib/huyDatPhong.ts.

## Không được
Tự sửa dữ liệu cũ.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Sale xin hủy. 2. Chủ nhà sửa tiền hay bấm "Đã thu đủ".
- Thấy: vẫn được.
- Mong đợi: bị chặn tới khi có trả lời; quá 7 ngày thì lời xin hết hạn.

## Task
- [ ] BG13-TA1 Code

## Nhật ký
- 2026-12-29 · Claude · PR #105 đã gộp 29/12, staging đã chạy migration

## Bằng chứng
tests/db/99_bg13_cho_huy.sql.
