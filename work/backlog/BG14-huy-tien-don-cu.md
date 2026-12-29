---
id: BG14
tieu_de: "Hủy đơn đã nhận tiền không ghi tiền đi đâu; đơn khách đã ở vẫn hủy được"
loai: BG
trang_thai: cho-test
thuc_hien: [YC5.7@10, YC5.8@10]
truoc: [BG13]
lien_quan: [BG12]
nguon: Tùng chốt 29/12/2026 sau đợt kiểm thử số liệu
nguoi: tung
rui_ro: cao
muc_do: trung
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR, chạy migration]
based_on: bbea469
pr: []
ngay_tao: 2026-12-29
---
## Mục tiêu
Tiền khách đã đưa luôn có nơi ghi, và số liệu tháng cũ không mất vì một lần bấm.

## Làm tiêu chí nào
YC5.7, YC5.8

## Đọc
YC5.7, YC5.8

## Phạm vi
supabase/migrations/20261229140000_bg14_huy_tien_don_cu.sql, CN302, CN4 (dòng báo tháng cũ), khối hủy đặt phòng.

## Không được
Tự sửa dữ liệu cũ.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Xóa đặt phòng đã cọc. 2. Xóa đặt phòng tuần trước.
- Thấy: xóa mất, không hỏi gì.
- Mong đợi: hỏi trả hay giữ; khách đã ở thì không xóa được.

## Task
- [ ] BG14-TA1 Code

## Nhật ký
- 2026-12-29 · Claude · làm trên máy, chờ gộp PR 104 mới đẩy lên; e2e Supabase chưa chạy

## Bằng chứng
tests/db/99_bg14_huy_tien_don_cu.sql, src/man/KhoiHuyDatPhong.test.tsx.
