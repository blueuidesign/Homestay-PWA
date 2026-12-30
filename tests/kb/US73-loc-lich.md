---
id: US73-KB
us: US73
rev: 1
---
# Kịch bản test tay US73 · Lịch: hai nút dưới lịch, bỏ ô tóm tắt, lọc theo mã căn và trạng thái

Một chủ nhà có từ ba căn; một sale đã kết nối hai chủ nhà.
Cách ghi kết quả: đánh dấu ☑ OK hoặc ☑ NG, ngày, tên. NG thì ghi thấy gì và mở BG trỏ tới mã kịch bản (skill bao-loi).

### US73-KB1 · Lọc lịch tuần `[Chính]`
- **Làm:** chủ nhà mở lịch tuần, "Mã căn" chọn một căn; bỏ chọn; "Trạng thái" chọn "Đã cọc".
- **Mong đợi:** bảng chỉ còn căn khớp, căn đó hiện đủ cả tuần; không có ba ô tóm tắt.
- **Nguồn:** YC2.5-NT3, NT4, NT9
- **Kết quả:** ☐ OK ☐ NG · Ngày: · Người:
- **Nếu NG, thấy gì:**

### US73-KB2 · Lọc lịch của sale `[Chính]`
- **Làm:** sale mở tab Lịch, "Thêm lọc", chọn một chủ nhà, rồi "Bỏ lọc" hoặc "Xóa lọc".
- **Mong đợi:** chỉ còn căn của chủ nhà đó; bỏ lọc thì đủ căn.
- **Nguồn:** YC7.1-NT10
- **Kết quả:** ☐ OK ☐ NG · Ngày: · Người:
- **Nếu NG, thấy gì:**

### US73-KB3 · Hai nút dưới lịch tháng `[Biên]`
- **Làm:** chủ nhà mở lịch tháng, bấm từng nút ngay dưới lưới.
- **Mong đợi:** "Đặt phòng" mở form, "Gửi lịch cho sale" mở màn gửi lịch.
- **Nguồn:** YC2.1-NT7
- **Kết quả:** ☐ OK ☐ NG · Ngày: · Người:
- **Nếu NG, thấy gì:**

## Lịch sử sửa đổi
| Rev | Ngày | Người | Commit hoặc PR | Thay đổi | Mục bị đổi |
|---|---|---|---|---|---|
| r1 | 2026-12-30 | Claude | US73 | Bản đầu | Cả file |
