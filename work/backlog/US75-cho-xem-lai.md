---
id: US75
tieu_de: "Cho sale đã ngừng xem lại lịch"
loai: US
trang_thai: cho-test
thuc_hien: [YC6.2@3]
truoc: [US68]
lien_quan: [US36, US37, US55]
thay_cho: []
nguon: QD31
nguoi: tung
rui_ro: cao
nghiem_thu: khong
uoc_luong: 2 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: 6f00477
pr: [117]
ngay_tao: 2026-12-31
---
## Mục tiêu
Là chủ nhà, tôi mở lại lịch cho sale mình đã ngừng bằng một nút, và biết chắc sale đó không tự vào lại được.

## Màn phải làm
| Màn | Loại | Đổi gì | Theo |
|---|---|---|---|
| CN7-04 | chưa vẽ | Thêm nút "Cho xem lại" và hộp hỏi lại, theo kiểu nút đang có ở màn này | YC6.2 bước 8 |

## Làm tiêu chí nào
YC6.2-NT10, YC6.2-NT11, YC6.2-NT12

## Đọc
YC6.2, QD31, PQ17

## Nhật ký
- 2026-12-31 · Claude (Tùng giao) · thêm nút ở CN7-04, hàm fn_cho_xem_lai; sale bị ngừng bỏ dòng thì kết nối giữ "chủ ngừng" (trước đây mất dấu nên link mời cũ nối lại được)
- 2026-12-31 · Claude · gộp PR #117 (Tùng nhắn "gộp"), staging đã chạy migration trước · cho-test
