---
id: BG12
tieu_de: "Chênh chia đều, công suất khi ghi bù, xóa căn tự nhập giữ số cũ, yêu cầu tối đa 365 đêm"
loai: BG
trang_thai: cho-test
thuc_hien: [YC11.2@6, YC10.3@6, YC9.1@4]
truoc: []
lien_quan: []
nguon: Tùng chốt 29/12/2026 sau đợt kiểm thử số liệu
nguoi: tung
rui_ro: cao
muc_do: trung
uoc_luong: 2 giờ
thuc_te:
can_duyet: [gộp PR, chạy migration]
based_on: bbea469
pr: [104]
ngay_tao: 2026-12-29
---
## Mục tiêu
Bốn con số đúng theo quy tắc Tùng chốt.

## Làm tiêu chí nào
YC11.2-NT9, YC10.3-NT9, YC9.1 Luật kiểm, YC11.1 công suất

## Đọc
YC11.2, YC10.3, YC9.1

## Phạm vi
supabase/migrations/20261229120000_bg12_quy_tac_so_lieu.sql.

## Không được
Tự sửa dữ liệu cũ.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Đơn 31/10 đến 02/11 chênh 400.000đ: thấy 236.363đ và 163.637đ, mong mỗi tháng 200.000đ.
2. Ghi bù 20 đêm cho căn thêm ngày 16/10: thấy 125%, mong 64,5%.
3. Xóa căn tự nhập đã có đơn tháng 9: thấy số tháng 9 mất, mong giữ.
4. Gửi yêu cầu 366 đêm: thấy gửi được, mong bị chặn.

## Task
- [x] BG12-TA1 Code · PR #104

## Nhật ký
- 2026-12-29 · Claude · Tùng chốt quy tắc; sửa trên nhánh claude/project-thread-b9asbw; đã gộp PR #104 theo "gộp 104", migration 20261229120000 đã chạy trên staging

## Bằng chứng
tests/db/66, 72, 73, 75 đổi theo quy tắc mới, 99 mới.
