---
id: BG10
tieu_de: "Chọn dịp lễ chưa có ngày thì ô ngày vẫn là hôm nay, dễ lưu nhầm"
loai: BG
trang_thai: cho-test
thuc_hien: [YC4.3@1]
truoc: []
lien_quan: [US22, US66]
nguon: Tùng báo 29/12/2026 kèm ảnh màn giá ngày lễ
nguoi: tung
rui_ro: cao
muc_do: trung
uoc_luong: 1 giờ
thuc_te:
can_duyet: [gộp PR]
based_on: 33a0f43
pr: [102]
ngay_tao: 2026-12-29
---
## Mục tiêu
Dịp chọn nhanh chưa có ngày thì app báo rõ và không lưu vào ngày cũ.

## Làm tiêu chí nào
YC4.3 bước 2

## Đọc
YC4.3

## Phạm vi
src/man/CN6GiaDip.tsx.

## Không được
Tự sửa dữ liệu cũ.

## Dừng và hỏi nếu
Tài liệu không nói rõ.

## Tái hiện
1. Home247 chưa đặt ngày lễ cho năm đang chọn. 2. Bấm "Quốc khánh 2/9", nhập giá, bấm "Lưu giá".
- Thấy: giá lễ được lưu vào hôm nay.
- Mong đợi: app báo chưa có ngày, không lưu tới khi chủ nhà chọn ngày (Claude tự chọn cách này, chờ Tùng duyệt).
Gốc: YC4.3 không nói trường hợp chưa có ngày; màn chỉ báo thoáng rồi vẫn cho lưu.

## Task
- [x] BG10-TA1 Code · PR #102

## Nhật ký
- 2026-12-29 · Claude · Tùng báo lỗi, sửa trên nhánh claude/project-thread-b9asbw, chưa gộp

## Bằng chứng
src/man/CN6GiaDip.test.tsx "BG10": đỏ trước, xanh sau.
