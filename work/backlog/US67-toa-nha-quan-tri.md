---
id: US67
tieu_de: "Tòa nhà ở trang quản trị"
loai: US
trang_thai: cho-test
thuc_hien: [YC13.3@1]
truoc: [US65]
lien_quan: []
thay_cho: []
nguon: YC13 r2 (QD25, tự chạy)
nguoi: tung
rui_ro: tb
nghiem_thu: khong
uoc_luong:
thuc_te:
can_duyet: []
based_on: 8edb992
pr: [99]
ngay_tao: 2026-11-21
---
## Mục tiêu
Là quản trị viên Home247, tôi làm được việc "Tòa nhà ở trang quản trị" đúng như YC13.3 mô tả.

## Vì sao sửa
Sau khi mọi chức năng app đã code (21/11/2026), YC13 là phần duy nhất của bản 1 chưa có item. Không có trang quản trị thì "Chọn nhanh ngày lễ" (YC4.3) trống và tóm tắt lỗi hằng sáng (YC15.3) không có người nhận.

## Màn phải làm
| Màn | Loại | Đổi gì | Theo |
|---|---|---|---|
| Q4, Q4-01, Q4-02 | mới, Claude dựng (tự chốt, chờ Tùng duyệt lại) | Chưa có trên canvas | YC13.3 |

## Làm tiêu chí nào
YC13.3-NT*

## Quy tắc, hành vi dùng
HV1, HV2, HV4

## Màn hình
Q4, Q4-01, Q4-02

## Quyền
PQ21, QT6.3. Mỗi ô chạm tới có test vi phạm ở lớp database (CL2.5).

## Phạm vi
supabase/migrations/20261121050000_us67_toa_nha_quan_tri.sql, tests/db/96_us67_toa_nha_quan_tri.sql, src/man/Q4ToaNha.tsx, src/man/Q4ToaNha.test.tsx, src/lib/dichVuQuanTri.ts, tests/e2e/supabase/quan-tri.spec.ts; thêm tab ở src/man/QuanTri.tsx, QuanTri.css, bản giả ở QuanTri.test.tsx; scripts/thu-lam-hong.txt, supabase/bang-va-cot.md (sinh lại)

## Ngoài phạm vi
- Thiết kế trên artifact canvas: chưa vẽ, chỉ có ảnh chụp màn đã code (ghi ở work/cho-tung.md).

## Đọc
YC13.3 HV1 HV2 HV4 PQ21 QT6.3
YC13-quan-tri.md#Quy tắc của nhóm
YC13-quan-tri.md#Ai được làm gì
YC13-quan-tri.md#Dữ liệu
YC13-quan-tri.md#Trạng thái màn (mọi mục)
thiet-ke-db.md#3. Bất biến (sai là hỏng sản phẩm)

## Test case
Kịch bản test tay: tests/kb/US67-toa-nha-quan-tri.md.

## Task
- [x] US67-TA1 Code · Claude Code (opus): viết trước test database cho các NT lớp database của YC13.3, kể cả test vi phạm quyền. Task sau không sửa file test này (CL14.5)
- [x] US67-TA2 Code · Claude Code (opus): migration, hàm fn_* cho tới khi test database xanh
- [x] US67-TA3 Code · Claude Code: màn Q4, Q4-01, Q4-02, test unit, e2e
- [ ] US67-TA4 Test tay · Đức: chạy tests/kb/US67-toa-nha-quan-tri.md

## Kế hoạch
fn_quan_tri_ds_toa (mọi tòa kèm số căn, để Q4-02 nói rõ bao nhiêu căn chuyển), fn_quan_tri_luu_toa (thêm thì cờ home247_dat_san = true; sửa giữ cờ; tên trùng tòa khác báo "Đã có tòa tên này, hãy gộp"), fn_quan_tri_gop_toa một giao dịch chuyển căn rồi xóa tòa. Tab "Tòa nhà" đứng giữa "Ngày lễ" và "Quản trị viên". Nhánh dựa trên US66 (PR #95) vì cùng sửa QuanTri.tsx, dichVuQuanTri.ts.

## Nhật ký
- 2026-12-29 · Claude · gộp PR #99 theo lời Tùng 29/12 ("gộp đo"), CI xanh, sang cho-test
- 2026-12-10 · Claude · chụp 9 màn quản trị Q1 đến Q4-02 từ code (dịch vụ giả) vào docs/design/canvas/man/Q*.webp như YC13 "Màn hình" ghi; nút gộp đỏ, khung chọn tòa không đè chữ
- 2026-12-10 · Claude · nhánh đã có bản 21/11 chưa mở PR (gần giống); giữ bản mới vì thêm số căn và e2e, gộp nhánh cũ bằng merge -s ours
- 2026-12-10 · Claude · test database trước (đỏ: chưa có hàm), migration 3 hàm fn_quan_tri_*_toa, màn Q4, Q4-01, Q4-02, test unit, e2e · 50 phút. Bất ngờ: test tự viết so thứ tự chữ "À" theo collation, sửa so bằng collate "C"
- 2026-11-21 · Claude (tự chạy, QD25) · tạo item từ YC13.3@1

## Bằng chứng
- `CHI_FILE_CO_MA=1 scripts/test-db.sh YC13.3`: lần đầu file lỗi (chưa có hàm). Sau migration 21 qua 1 hỏng (test NT1 so thứ tự tên theo collation máy, không phải lỗi hàm), sửa câu so sang `collate "C"`: 22 qua.
- `scripts/thu-lam-hong.sh YC13.3`: 1 đạt (gộp mà không chuyển căn thì YC13.3-NT5 đỏ).
- `npx vitest run src/man/Q4ToaNha.test.tsx src/man/QuanTri.test.tsx`: lần đầu đỏ (chưa có màn), sau 8 qua. `npm run typecheck` qua.
- e2e `quan-tri.spec.ts` (YC13.3-NT2, NT5) để CI chạy. Chưa chạy kiem-luong-chinh trên trình duyệt (phiên cloud không dựng Supabase trên máy); e2e thay phần luồng chính.
