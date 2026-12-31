---
id: BG25
tieu_de: "Nút Chia sẻ lời mời ở tab Căn của sale bấm không thấy gì"
loai: BG
trang_thai: cho-test
thuc_hien: [YC10.1@2]
truoc: []
lien_quan: [US54]
nguon: "Tùng 30/12/2026: ở tài khoản sale, màn hình Căn, có nút Chia sẻ lời mời nhưng không ấn được"
nguoi: tung
rui_ro: thap
muc_do: tb
uoc_luong: 0,5 ngày
thuc_te:
can_duyet: [gộp PR]
based_on: 8e14b94
pr: [114]
ngay_tao: 2026-12-30
---
## Mục tiêu
Bấm "Chia sẻ lời mời" luôn thấy kết quả: bảng chia sẻ mở, hoặc báo đã sao chép tin mời.

## Làm tiêu chí nào
YC10.1-NT9; HV6-NT2; HV6-NT3; HV6-NT4; HV6-NT5

## Đọc
YC10.1, HV6

## Phạm vi
Hàm gửi chữ dùng chung (src/chung/chiaSe.ts), nên các nút chia sẻ chữ khác cũng đổi theo.

## Không được
Đổi cách gửi ảnh và gửi file.

## Dừng và hỏi nếu
Không có.

## Task
- [x] BG25-TA1 Code · PR #114

## Bằng chứng
- `npx vitest run src/chung/chiaSe.test.ts`: lần đầu đỏ 3 test mới (NT3, NT4, NT5), sau khi sửa đạt.

## Nhật ký
- 2026-12-30 · Claude · nút vẫn chạy nhưng trình duyệt không mở bảng chia sẻ thì app im lặng; nay sao chép và báo · chưa biết máy Tùng dùng
- 2026-12-31 · Claude · gộp PR #114 (Tùng: "gộp 114") · cho-test · thử lại US54-KB2 trên điện thoại và máy tính thật
