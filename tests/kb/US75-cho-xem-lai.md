---
id: US75-KB
us: US75
rev: 1
---
# Kịch bản test tay US75 · Cho sale đã ngừng xem lại lịch

Cần hai điện thoại: chủ nhà và một sale đang kết nối. Trước khi bắt đầu, chủ nhà chia sẻ link mời cho sale và giữ lại tin đó.
Cách ghi kết quả: đánh dấu ☑ OK hoặc ☑ NG, ngày, tên. NG thì ghi thấy gì và mở BG trỏ tới mã kịch bản (skill bao-loi).

### US75-KB1 · Ngừng rồi cho xem lại `[Chính]`
- **Làm:** chủ nhà mở tab Sale, chạm sale đó, "Ngừng cho xem lịch", đồng ý. Mở lại sale ở nhóm "Đã ngừng", bấm "Cho xem lại", đồng ý.
- **Mong đợi:** sale về nhóm "Đã kết nối". Máy sale thấy lại căn, lịch, giá như trước và có thông báo.
- **Nguồn:** YC6.2-NT10
- **Kết quả:** ☐ OK ☐ NG · Ngày: · Người:
- **Nếu NG, thấy gì:**

### US75-KB2 · Sale bị ngừng không tự vào lại được `[Biên]`
- **Làm:** chủ nhà ngừng sale. Máy sale vào tab Căn, bấm "Bỏ khỏi danh sách" ở dòng chủ nhà đó, rồi mở lại link mời cũ và bấm "Thêm lịch".
- **Mong đợi:** app báo chủ nhà đã ngừng cho xem lịch, sale không thấy căn nào. Chủ nhà vẫn bấm "Cho xem lại" được.
- **Nguồn:** YC6.2-NT11
- **Kết quả:** ☐ OK ☐ NG · Ngày: · Người:
- **Nếu NG, thấy gì:**

## Lịch sử sửa đổi
| Rev | Ngày | Người | Commit hoặc PR | Thay đổi | Mục bị đổi |
|---|---|---|---|---|---|
| r1 | 2026-12-31 | Claude | US75 | Bản đầu | Cả file |
