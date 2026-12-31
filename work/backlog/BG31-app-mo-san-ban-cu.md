---
id: BG31
tieu_de: "App đang mở bản cũ nên thông báo loại mới không hiện nội dung"
loai: BG
trang_thai: dang-lam
thuc_hien: [YC12.2@1]
truoc: []
lien_quan: [US62, US69]
nguon: "Tùng 31/12/2026: tài khoản chủ nhà có 1 thông báo lúc 15:48, nhưng không hiện nội dung"
nguoi: tung
rui_ro: thap
muc_do: trung
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: ed2f48e
pr: [121]
ngay_tao: 2026-12-31
---
## Mục tiêu
App đang mở tự báo khi web đã có bản mới, để người dùng không dùng mãi bản cũ.

## Làm tiêu chí nào
HV3-NT5, HV3-NT6

## Đọc
HV3, YC12.2

## Phạm vi
src/pwa/banMoi.ts, src/chung/BaoBanMoi.tsx, src/main.tsx, src/styles.css, src/lib/thongBao.ts.

## Không được
Tự tải lại app khi người dùng đang nhập.

## Dừng và hỏi nếu
Không có.

## Task
- [x] BG31-TA1 Code · PR #121

## Bằng chứng
- `src/chung/BaoBanMoi.test.tsx`, `tests/e2e/vo-app.spec.ts`.

## Nhật ký
- 2026-12-31 · Claude (Tùng báo lỗi) · staging: thông báo 15:48 là loại nhom_xin_chia, nội dung đủ; bản đang chạy trên web có chữ của loại này. Suy ra máy của Tùng mở bản trước PR #116, chưa xác nhận trên máy đó
