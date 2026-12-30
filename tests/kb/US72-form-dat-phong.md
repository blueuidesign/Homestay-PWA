---
id: US72-KB
us: US72
rev: 1
---
# Kịch bản test tay US72 · Form đặt phòng: thêm sale tại chỗ, đổi căn dời ngày, hỏi lại ngày đã qua

Đăng nhập chủ nhà có hai căn, một căn có khách đêm nay.
Cách ghi kết quả: đánh dấu ☑ OK hoặc ☑ NG, ngày, tên. NG thì ghi thấy gì và mở BG trỏ tới mã kịch bản (skill bao-loi).

### US72-KB1 · Thêm sale ngay trong form `[Chính]`
- **Làm:** "Đặt phòng", nhập ghi chú, bấm "+ Sale mới", nhập tên và số, lưu; rồi lưu đặt phòng.
- **Mong đợi:** không rời form, ghi chú còn nguyên, sale mới được chọn; lưu được.
- **Nguồn:** YC5.2-NT14
- **Kết quả:** ☐ OK ☐ NG · Ngày: · Người:
- **Nếu NG, thấy gì:**

### US72-KB2 · Ghi vào ngày đã qua `[Chính]`
- **Làm:** chọn ngày nhận hôm qua, bấm "Thêm đặt phòng"; chọn "Sửa lại ngày", rồi bấm lại và chọn "OK, vẫn lưu".
- **Mong đợi:** lần đầu chưa lưu, lần sau lưu được.
- **Nguồn:** YC5.3-NT8
- **Kết quả:** ☐ OK ☐ NG · Ngày: · Người:
- **Nếu NG, thấy gì:**

### US72-KB3 · Đổi căn `[Biên]`
- **Làm:** mở form, đổi sang căn đang có khách mà chưa chọn ngày; làm lại nhưng tự chọn ngày trước rồi mới đổi căn.
- **Mong đợi:** lần đầu ngày dời về chỗ trống gần nhất; lần sau ngày giữ nguyên và báo trùng.
- **Nguồn:** YC5.1-NT7, NT8
- **Kết quả:** ☐ OK ☐ NG · Ngày: · Người:
- **Nếu NG, thấy gì:**

## Lịch sử sửa đổi
| Rev | Ngày | Người | Commit hoặc PR | Thay đổi | Mục bị đổi |
|---|---|---|---|---|---|
| r1 | 2026-12-30 | Claude | US72 | Bản đầu | Cả file |
