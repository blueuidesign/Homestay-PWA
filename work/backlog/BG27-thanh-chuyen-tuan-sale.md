---
id: BG27
tieu_de: "Nút chuyển tuần ở lịch của sale nhìn rời rạc, khó hiểu"
loai: BG
trang_thai: cho-test
thuc_hien: [YC7.1@1]
truoc: []
lien_quan: [US43, US45]
nguon: "Tùng 31/12/2026: giao diện <> để next tuần của sale xấu quá"
nguoi: tung
rui_ro: thap
muc_do: nhe
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: e2d2dd3
pr: [118]
ngay_tao: 2026-12-31
---
## Mục tiêu
Thanh chuyển 7 ngày của sale là một khối gọn, nút có chữ "Trước", "Sau" như lịch tuần của chủ nhà.

## Làm tiêu chí nào
YC7.1 bước 6

## Đọc
YC7.1, YC7.3

## Phạm vi
src/man/ChuyenTuan.tsx, S1LichSale, S4LichTuanKetQua và CSS của chúng.

## Không được
Đổi cách lùi, tiến 7 ngày. Làm chật khung xoay ngang (BG24).

## Dừng và hỏi nếu
Không có.

## Task
- [x] BG27-TA1 Code

## Bằng chứng
- `src/man/S1LichSale.test.tsx`: test BG27. Chụp thử ở máy rộng 360 và 390 px, dọc và xoay ngang: không tràn, vùng bấm 44 px.

## Nhật ký
- 2026-12-31 · Claude (Tùng giao) · một thành phần ChuyenTuan dùng chung cho S1 Lịch phòng và S4 Lịch tuần kết quả tìm
- 2026-12-31 · Claude · gộp PR #118 (Tùng: "gộp 118") · cho-test
