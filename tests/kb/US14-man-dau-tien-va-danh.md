---
id: US14-KB
us: US14
rev: 2
---
# Kịch bản test tay US14 · Màn đầu tiên và danh sách căn

Dữ liệu dùng chung theo docs/product/du-lieu-mau.md: Chị Hoa (2 căn ICON40 1509 và 3402), Anh Tuấn (căn riêng). Một tài khoản chủ nhà mới chưa có căn.
Cách ghi kết quả: đánh dấu ☑ OK hoặc ☑ NG, ngày, tên. NG thì ghi thấy gì và mở BG trỏ tới mã kịch bản (skill bao-loi). Cuối lượt test trả lời câu hỏi cải tiến và ghi CT ở work/cai-tien.md (skill test-tay). Chạy lại sau khi sửa thì thêm một dòng Kết quả mới, không xóa dòng cũ. Luật viết kịch bản: CL14.5a.

### US14-KB1 · Chủ nhà mới chưa có căn `[Chính]`
- **Mục đích:** người mới biết bước đầu tiên phải làm.
- **Chuẩn bị:** tài khoản chủ nhà vừa chọn vai, chưa có căn.
- **Làm:**
  1. Mở tab Lịch.
  2. Bấm "Thêm căn đầu tiên".
- **Mong đợi:**
  - Bước 1: "Chưa có căn nào", nút "Thêm căn đầu tiên", khối "3 BƯỚC ĐỂ BẮT ĐẦU".
  - Bước 2: mở form Thêm căn.
- **Nguồn:** YC3.1-NT1
- **Kết quả:** ☐ OK ☐ NG · Ngày: · Người:
- **Nếu NG, thấy gì:**

### US14-KB2 · Danh sách căn của Chị Hoa `[Chính]`
- **Mục đích:** chủ nhà thấy đúng căn của mình, thông tin đúng cách ghi.
- **Chuẩn bị:** đăng nhập Chị Hoa.
- **Làm:**
  1. Mở tab Căn.
  2. Xem thẻ 1509 và thẻ 3402.
- **Mong đợi:**
  - Tiêu đề "Căn của tôi", ghi "2 căn", đúng 2 thẻ, không có căn của Anh Tuấn.
  - Thẻ 1509 ghi "2PN · 3 người lớn · view biển · ICON40".
  - Không thẻ nào có chữ "khách", "người lớn", "trẻ em".
  - Thẻ có dưới 6 ảnh có dòng "Nên thêm ảnh: sale cần ít nhất 6 ảnh".
- **Nguồn:** YC3.1-NT2, NT3, NT4, NT5
- **Kết quả:** ☐ OK ☐ NG · Ngày: · Người:
- **Nếu NG, thấy gì:**

## Lịch sử sửa đổi
| Rev | Ngày | Người | Commit hoặc PR | Thay đổi | Mục bị đổi |
|---|---|---|---|---|---|
| r1 | 2026-11-19 | Claude | main | Bản đầu (QD25) | Cả file |
| r2 | 2026-12-30 | Claude | US70 | Theo app sau họp 30/12/2026 | Các kịch bản có chữ đổi |
