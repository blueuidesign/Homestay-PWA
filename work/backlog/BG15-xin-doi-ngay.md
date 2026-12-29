---
id: BG15
tieu_de: "Chủ nhà tự đổi số đêm đặt phòng của sale mà sale không được hỏi"
loai: BG
trang_thai: cho-test
thuc_hien: [YC5.6@11]
truoc: [BG14]
lien_quan: []
nguon: Tùng chốt 29/12/2026 sau đợt kiểm thử số liệu
nguoi: tung
rui_ro: cao
muc_do: trung
uoc_luong: 2 giờ
thuc_te:
can_duyet: [gộp PR, chạy migration]
based_on: bbea469
pr: []
ngay_tao: 2026-12-29
---
## Mục tiêu
Đổi ngày đơn của sale chỉ có hiệu lực khi sale đồng ý và đã nhập giá bán mới.

## Làm tiêu chí nào
YC5.6

## Đọc
YC5.6

## Phạm vi
supabase/migrations/20261229150000_bg15_xin_doi_ngay.sql, form sửa CN4, KhoiDoiNgay ở CN3-02 và S3-10, thông báo.

## Không được
Tự sửa dữ liệu cũ.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Chủ nhà mở đơn của sale, đổi ngày trả thêm một đêm, lưu.
- Thấy: lưu thẳng, sale chỉ nhận thông báo.
- Mong đợi: sale phải đồng ý.

## Task
- [ ] BG15-TA1 Code

## Nhật ký
- 2026-12-29 · Claude · làm trên máy, chờ gộp PR 105 mới đẩy lên; e2e Supabase chưa chạy

## Bằng chứng
tests/db/99_bg15_xin_doi_ngay.sql, src/man/KhoiDoiNgay.test.tsx.
