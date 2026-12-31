---
id: BG30
tieu_de: "Mở căn từ Lịch phòng của sale thì không đổi được ngày"
loai: BG
trang_thai: cho-test
thuc_hien: [YC7.4@1, YC8.1@2]
truoc: []
lien_quan: [US46, US48, US50]
nguon: "Tùng 31/12/2026: ở lịch phòng, ấn vào 1 phòng, thì bên trong không thể chọn ngày, nó cứ mặc định 1 ngày duy nhất"
nguoi: tung
rui_ro: thap
muc_do: trung
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: e007c40
pr: [120]
ngay_tao: 2026-12-31
---
## Mục tiêu
Sale đổi được ngày nhận, ngày trả ngay trong Chi tiết căn, rồi gửi yêu cầu hay gửi khách theo đúng ngày đó.

## Làm tiêu chí nào
YC7.4-NT9, YC7.4-NT10, YC8.1-NT17

## Đọc
YC7.4, YC8.1

## Phạm vi
src/man/S3ChiTietCan.tsx, S3ChiTietCan.css, src/lib/chiTietCanSale.ts, src/chung/HaiNgay.tsx, src/man/S5GuiKhach.tsx, ManSale.tsx.

## Không được
Đổi database, cách tính giá, cách chặn trùng.

## Dừng và hỏi nếu
Không có.

## Task
- [x] BG30-TA1 Code · PR #120

## Bằng chứng
- `src/man/S3ChiTietCan.test.tsx`, `tests/e2e/supabase/chi-tiet-can-sale.spec.ts`; chụp ở 360 và 390 px.

## Nhật ký
- 2026-12-31 · Claude (Tùng giao) · thêm ô ngày và chạm ô lịch để chọn ngày nhận; ngày chọn sẵn vẫn theo YC7-H6
- 2026-12-31 · Claude (Tùng: "sửa đi") · thêm ô ngày ở Gửi cho khách khi mở từ căn của sale và căn tự nhập; chung PR #120 vì cùng lỗi
- 2026-12-31 · Claude · gộp PR #120 (Tùng: "gộp") · cho-test
