---
id: BG9
tieu_de: "Hai máy cùng sửa đặt phòng tự ghi thì máy lưu sau ghi đè không báo"
loai: BG
trang_thai: cho-test
thuc_hien: [YC10.4@1]
truoc: []
lien_quan: [BG6, BG7]
nguon: Đợt kiểm thử số liệu 29/12/2026
nguoi: tung
rui_ro: cao
muc_do: trung-binh
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR, chạy migration]
based_on: 786e33e
pr: [101]
ngay_tao: 2026-12-29
---
## Mục tiêu
Máy lưu sau được báo, không ghi đè số của máy trước.

## Làm tiêu chí nào
YC10.4-NT8

## Đọc
YC10.4

## Phạm vi
supabase/migrations/20261229030000, src/man/S606SuaDatPhong.tsx, src/man/S603CanTuNhap.tsx, hai dịch vụ căn tự nhập.

## Không được
Tự sửa dữ liệu cũ.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Hai máy cùng mở sửa một đặt phòng tự ghi. 2. Máy A lưu thu khách 3.200.000đ. 3. Máy B lưu 3.500.000đ.
- Thấy: cả hai báo đã lưu, chỉ còn 3.500.000đ.
- Mong đợi: máy B được báo "Đặt phòng vừa được sửa ở máy khác. Mở lại để xem bản mới."
Gốc: lệnh sửa không so lúc sửa cuối như đặt phòng của chủ nhà.

## Task
- [x] BG9-TA1 Code · PR #101

## Nhật ký
- 2026-12-29 · Claude · Tùng "ok sửa đi" sau đề xuất ở báo cáo kiểm thử; sửa trên nhánh claude/project-thread-b9asbw, chưa gộp
- 2026-12-29 · Claude · gộp PR #101 (Tùng: "gộp luôn đi"), staging đã chạy migration 20261229030000 · cho-test

## Bằng chứng
tests/db/98_bg9_sua_tu_ghi_hai_may.sql, src/man/S606SuaDatPhong.test.tsx "BG9".
