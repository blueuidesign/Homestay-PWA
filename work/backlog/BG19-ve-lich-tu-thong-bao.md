---
id: BG19
tieu_de: "Mở yêu cầu từ thông báo, trả lời xong bấm Về lịch lại về Thông báo"
loai: BG
trang_thai: cho-test
thuc_hien: [YC9.2@4]
truoc: []
lien_quan: [US51]
nguon: Claude thấy khi chụp demo chủ nhà và sale 30/12/2026
nguoi: tung
rui_ro: thap
muc_do: thap
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: f1cd3e3
pr: [115]
ngay_tao: 2026-12-30
---
## Mục tiêu
Nút ghi "Về lịch" luôn mở Lịch, dù yêu cầu được mở từ đâu.

## Làm tiêu chí nào
YC9.2 bước 3 và bước 5 (nút "Về lịch" ở CN9-02, CN9-03)

## Đọc
YC9.2, YC12.2

## Phạm vi
src/man/ManChu.tsx và test cạnh nó.

## Không được
Đổi nút quay lại (‹) ở CN9: mở từ P13 thì vẫn quay lại P13.

## Dừng và hỏi nếu
Phải đổi câu chữ trên nút.

## Tái hiện
1. Sale gửi yêu cầu đặt phòng. Chủ nhà mở app, chạm dòng yêu cầu ở popup thông báo, vào CN9 Trả lời yêu cầu.
2. Bấm "Chấp nhận đặt phòng", rồi "Về lịch" ở CN9-02.
3. Thấy: màn P13 Thông báo. Mong đợi: tab Lịch, có đặt phòng vừa nhận.
Chạy trên Chromium cỡ điện thoại, Supabase máy. Mở từ khối yêu cầu ở tab Lịch thì đúng.

Nguyên nhân: ManChu dùng chung hàm `veLich` cho nút quay lại và nút "Về lịch"; hàm này về /thong-bao khi CN9 mở từ thông báo.

## Task
- [x] BG19-TA1 Code · PR #115

## Nhật ký
- 2026-12-30 · Claude · Ghi lỗi, chưa sửa
- 2026-12-31 · Claude · tách nút "Về lịch" (về Lịch) khỏi nút quay lại (về Thông báo); test đỏ với code cũ, đạt sau khi sửa (Tùng: "sửa 1 nhỏ đi")
- 2026-12-31 · Claude · gộp PR #115 (Tùng: "gộp 115") · cho-test
