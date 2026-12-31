---
id: YC14
tieu_de: Đội nhóm sale
trang_thai: da-chot
nguoi_chu: tung
rev: 2
ban: 1
---
# YC14 · Đội nhóm sale

## Mục tiêu

Là trưởng nhóm sale, tôi muốn cả nhóm dùng chung nguồn phòng và thấy ai đang chờ chủ nhà cho căn nào, để không gửi trùng khách. Là thành viên, tôi muốn biết mình đóng góp bao nhiêu và vẫn giữ nguồn phòng riêng.

Vì sao quan trọng: các nhóm sale ở Hạ Long thường bán chung nguồn của vài chủ nhà; hai người cùng hứa một căn cho hai khách là mất uy tín cả nhóm. Nhưng nhóm chạm vào ba điều đã chốt: chủ nhà đồng ý chia cho từng sale (QD8), sale không thấy yêu cầu và tiền chênh của sale khác (PQ10, PQ15), căn tự nhập chỉ sale đó thấy (YC10). Ba điều này đã có lời giải ở QD30. `[r2 · sửa]`

## Luồng chính

Sale Hùng vào Cá nhân > "Đội nhóm", bấm "Tạo nhóm", đặt tên nhóm, chọn nguồn "Chị Hoa · 2 căn", "Anh Tuấn · 4 căn" và tạo nhóm. Chị Hoa, Anh Tuấn nhận thông báo và bấm "Đồng ý" ở tab Sale. Hùng gửi link mời qua Zalo cho Sale Lan. Lan mở link, đọc "Bạn tìm được 7 căn chung của nhóm", "Trưởng nhóm thấy số điện thoại, số đặt phòng và tiền chênh của bạn", "Nguồn phòng riêng của bạn vẫn là của bạn", bấm "Vào nhóm". Từ đó Lan tìm được các căn chung, và thấy Hùng đang chờ Chị Hoa cho 1509 · 17/10 → 19/10 nên không gửi trùng.

Số trên hình (21 đặt phòng, 12,6tr) chưa có trong DLM; test database dùng số riêng ghi trong file test. `[r2 · sửa]`

## Phạm vi

YC này gồm: vào Đội nhóm, tạo nhóm, mời thành viên, mở link mời, màn nhóm của trưởng nhóm, chi tiết thành viên và xóa khỏi nhóm, màn nhóm của thành viên và rời nhóm, sửa và giải tán nhóm, chủ nhà đồng ý hay tắt chia sẻ cho nhóm. `[r2 · sửa]`

Không thuộc YC này: đổi trưởng nhóm; vai cộng tác viên (YC14-H6); danh sách người đã mời chưa vào, "Nhắc lại" (app không biết trưởng nhóm đã gửi link cho ai). `[r2 · sửa]`

## Quy tắc của nhóm

`[r2 · sửa]` cả bảng (QD30).

| Tên | Quy tắc | Ví dụ |
|---|---|---|
| Chia sẻ nguồn phòng cho nhóm | Trưởng nhóm chọn chủ nhà đang cho mình xem lịch. Chủ nhà phải đồng ý trước, một lần cho cả nhóm, kể cả người vào sau (QD30). Căn chung là đúng những căn trưởng nhóm đang thấy của chủ đó | Chị Hoa cho Hùng xem 1509, 3402 thì nhóm thấy hai căn đó |
| Khi nào mất căn chung | Chủ tắt; chủ ngừng trưởng nhóm; trưởng nhóm bỏ nguồn, giải tán hay xóa tài khoản; thành viên rời hay bị xóa. Mất là mất ngay cả lịch lẫn giá; đặt phòng đã chốt vẫn giữ. Chủ đã ngừng riêng một sale thì sale đó không thấy lại căn qua nhóm | |
| Chủ đã từ chối hay tắt | Trưởng nhóm không xin lại được bằng cách bỏ rồi thêm lại; chỉ chủ nhà bật lại | |
| Căn tự nhập | Không chia cho nhóm (YC14-H3) | |
| Trưởng nhóm thấy đặt phòng và tiền chênh | Số đặt phòng và tiền chênh từng người, chỉ của căn chung, chỉ đặt phòng ghi từ lúc người đó vào nhóm, tính theo tháng như QT3.2. Thành viên chỉ thấy của mình (QD30) | "6 đặt phòng · chênh 3,1tr" |
| Thấy ai đang chờ chủ | Cả nhóm thấy yêu cầu đang chờ của nhau ở căn chung: tên sale, căn, ngày. Không có khách, lời nhắn, giá | "Sale Hùng · chờ chủ nhà trả lời" |
| Nguồn phòng riêng vẫn của riêng | Vào hay rời nhóm không đổi nguồn phòng riêng | |
| Link mời của nhóm | `/n/<mã>`, dùng 21 ngày, cho nhiều người; trưởng nhóm đổi link thì link cũ hết dùng. App không tự gửi tin | |
| Số nhóm, số người | Mỗi sale một nhóm, nhóm tối đa 20 người (YC14-H4, YC14-H5) | |
| Yêu cầu đang chờ khi mất căn chung | Tự rời nhóm thì yêu cầu đang chờ ở căn đó hủy theo. Bị xóa, chủ tắt hay nhóm giải tán thì như PQ10.SALE "Bị ngừng": giữ nguyên, chủ không chấp nhận được | |

## Ai được làm gì

PQ22, PQ10, PQ15 trong `docs/security/PQ-ma-tran-quyen.md`. `[r2 · sửa]`

## Dữ liệu

Mô hình chung: `docs/architecture/thiet-ke-db.md` mục 2, dòng Đội nhóm. `[r2 · sửa]`

## Trạng thái màn (mọi mục)

Đang tải HV1, mất mạng HV2, quay lại từ nền HV3, không còn quyền HV5, báo lỗi HV8. Link hỏng, đang ở nhóm khác, tài khoản chủ nhà: S8-03 nói lý do và nút "Về Lịch". `[r2 · sửa]`

## YC14.1 · Tạo nhóm và mời

Bản 1 · rủi ro: cao · Màn: S8-00, S8-01, S8-02, S8-03

| Bước | Người dùng | App |
|---|---|---|
| 1 | Sale chưa có nhóm mở "Đội nhóm" | S8-00: "Bán theo nhóm", "Cả nhóm dùng chung nguồn phòng và thấy ai đang đặt căn nào, không gửi trùng khách.", nút "Tạo nhóm", "Được mời vào nhóm? Mở link trưởng nhóm gửi trong Zalo, nhóm sẽ hiện ở đây." |
| 2 | Bấm "Tạo nhóm" | S8-01: ô "Tên nhóm *" ("Thành viên thấy tên này khi nhận link mời."), danh sách nguồn "Chị Hoa · 2 căn", "Anh Tuấn · 4 căn", ghi chú "Chủ nhà nhận thông báo và phải đồng ý thì cả nhóm mới thấy căn, giá. Chủ nhà tắt được bất cứ lúc nào. Căn tự nhập không chia được." `[r2 · sửa]` |
| 3 | Bấm "Tạo nhóm" | Người tạo là trưởng nhóm; các chủ nhà đã chọn nhận thông báo; sang S8-02 `[r2 · sửa]` |
| 4 | Bấm "+ Mời" | S8-02: link, "Chia sẻ" (bảng chia sẻ), "Sao chép link"; "THÀNH VIÊN SẼ": tìm được căn và thấy giá chủ nhà trong nguồn phòng chung, thấy ai đang chờ chủ nhà căn nào, không thấy số của người khác `[r2 · sửa]` |
| 5 | Sale khác mở link | S8-03: tên nhóm, "Sale Hùng mời bạn vào nhóm", "4 thành viên · 3 chủ nhà · 7 căn", "KHI VÀO NHÓM": căn chung, trưởng nhóm thấy số điện thoại, số đặt phòng, tiền chênh, cả nhóm thấy đang chờ chủ nào, chủ nhà của căn chung thấy tên, không ai thấy khách; nút "Vào nhóm", "Từ chối" `[r2 · sửa]` |
| 6 | Trưởng nhóm bấm "Sửa nhóm" | Đổi tên, thêm bớt nguồn, "Đổi link mời", "Giải tán nhóm" (hai việc sau hỏi lại) `[r2 · thêm]` |

Chưa có nguồn phòng nào vẫn tạo được nhóm (YC14-H7). Link cần đăng nhập trước; chưa chọn vai thì chọn sẵn vai sale. `[r2 · sửa]`

Tiêu chí:
- **YC14.1-NT1** Khi sale chưa thuộc nhóm, thì "Đội nhóm" mở S8-00; đã thuộc nhóm thì mở màn nhóm. · unit
- **YC14.1-NT2** Khi chưa nhập tên nhóm, thì bấm "Tạo nhóm" báo "Chưa nhập tên nhóm" ở ô và không tạo. · unit
- **YC14.1-NT3** Khi sale tạo nhóm xong, thì sale là "Trưởng nhóm" và nhóm có đúng các nguồn đã chọn, ở trạng thái chờ chủ nhà. · database
- **YC14.1-NT4** Khi trưởng nhóm bấm "Chia sẻ", thì bảng chia sẻ mở với link của đúng nhóm; "Sao chép link" thì bộ nhớ tạm có link. · unit
- **YC14.1-NT5** Khi sale mở link, thì thấy tên nhóm, người mời, số thành viên, chủ nhà, căn trước khi đồng ý; "Vào nhóm" thì thấy căn chung chủ nhà đã đồng ý và nguồn riêng vẫn nguyên; "Từ chối" thì không thấy gì của nhóm. · database, unit

## YC14.2 · Màn nhóm

Bản 1 · rủi ro: cao · Màn: S8, S8-04, S8-05

| Bước | Người dùng | App |
|---|---|---|
| 1 | Trưởng nhóm mở "Đội nhóm" | S8: "ĐẶT PHÒNG NHÓM THÁNG 10", "TIỀN CHÊNH NHÓM", "CHỜ CHỦ CHẤP NHẬN · 2" (căn, ngày, tên sale, "Chờ chủ"), "THÀNH VIÊN · 4" (tên, "Trưởng nhóm" hay số đặt phòng và tiền chênh), "NGUỒN PHÒNG CHUNG" từng chủ nhà kèm "Chờ chủ đồng ý", "Đang chia sẻ", "Chủ không đồng ý", "Chủ đã tắt" `[r2 · sửa]` |
| 2 | Chạm một thành viên | S8-04: tên, số điện thoại, "vào nhóm 12/09/2026", "Gọi", "ĐẶT PHÒNG THÁNG 10", "TIỀN CHÊNH", "ĐANG LÀM", nút "Xóa khỏi nhóm" |
| 3 | Bấm "Xóa khỏi nhóm" | Hỏi xác nhận lần hai (YC14-H8); xác nhận thì thành viên rời nhóm |
| 4 | Thành viên mở "Đội nhóm" | S8-05: tên nhóm, "Trưởng nhóm: Sale Hùng", "Gọi", "ĐẶT PHÒNG CỦA BẠN", "TIỀN CHÊNH CỦA BẠN", "CHỜ CHỦ CHẤP NHẬN" gồm của mình và người khác, "THÀNH VIÊN" không có số của người khác, nút "Rời nhóm" |
| 5 | Bấm "Rời nhóm" | Xác nhận lần hai (YC14-H8); rời nhóm |

Tiêu chí:
- **YC14.2-NT1** Khi nhóm có 4 thành viên với 8, 6, 5, 2 đặt phòng tháng 10, thì "ĐẶT PHÒNG NHÓM" ghi 21. · database, unit
- **YC14.2-NT2** Khi có 2 yêu cầu chờ chủ trong nhóm, thì "CHỜ CHỦ CHẤP NHẬN · 2" có đúng 2 dòng kèm tên sale gửi; thành viên thường cũng thấy hai dòng đó. · database
- **YC14.2-NT3** Khi trưởng nhóm bấm "Xóa khỏi nhóm" một lần, thì chưa xóa; xác nhận thì thành viên không còn thấy nguồn chung và đặt phòng họ đã làm vẫn ở thống kê của họ. · database, unit
- **YC14.2-NT4** Khi thành viên thường mở màn nhóm, thì chỉ thấy số đặt phòng và tiền chênh của mình; dữ liệu trả về không có của người khác. · database
- **YC14.2-NT5** Khi thành viên bấm "Rời nhóm" và xác nhận, thì mất nguồn chung, giữ nguồn riêng. · database

## YC14.3 · Chủ nhà đồng ý hay tắt cho nhóm

`[r2 · thêm]` Bản 1 · rủi ro: cao · Màn: CN7 (khu "Nhóm sale"), thông báo

| Bước | Người dùng | App |
|---|---|---|
| 1 | Chủ nhà chạm thông báo "Sale Hùng muốn cho nhóm xem căn của bạn" hay mở tab Sale | CN7 có khu "NHÓM SALE · 1": tên nhóm, trưởng nhóm, tên thành viên, số căn. Không có nhóm nào thì không có khu này |
| 2 | Bấm "Đồng ý" hay "Không đồng ý" | Đồng ý thì cả nhóm thấy căn và giá ngay; trưởng nhóm được báo |
| 3 | Bấm "Tắt chia sẻ cho nhóm" | Hỏi lại; xác nhận thì cả nhóm mất căn và giá ngay, trưởng nhóm vẫn xem như trước |
| 4 | Bấm "Cho nhóm xem" ở nhóm đã từ chối hay đã tắt | Bật lại |

Tiêu chí:
- **YC14.3-NT1** Khi trưởng nhóm chọn nguồn của chủ nhà, thì chủ nhà có đúng một thông báo và thấy tên nhóm, trưởng nhóm, thành viên, số căn. · database, unit
- **YC14.3-NT2** Khi chủ nhà chưa đồng ý, thì thành viên không thấy căn, giá; đồng ý rồi thì thấy. · database, unit
- **YC14.3-NT3** Khi chủ nhà tắt, thì thành viên mất căn, giá, không gửi yêu cầu được, đặt phòng đã chốt còn nguyên; trưởng nhóm bỏ rồi thêm lại không xin lại được; chủ bật lại được. · database, unit
- **YC14.3-NT4** Khi người không phải chủ của nguồn đó gọi lệnh đồng ý, thì bị từ chối. · database

## Màn hình

S8-00, S8-01, S8-02, S8-03, S8, S8-04, S8-05: nhãn "On Hold" trên hình đã hết hiệu lực (QD30). Vào từ Cá nhân của sale (P4) > "Đội nhóm", không từ tab "Sale" (QD5).

## Lịch sử sửa đổi
| Rev | Ngày | Người | Commit hoặc PR | Thay đổi | Mục bị đổi |
|---|---|---|---|---|---|
| r1 | 2026-11-18 | Claude | QD21-lam-lai-tai-lieu | Tạo từ story US20 (QD21) | Cả file |
| r2 | 2026-12-31 | Claude (Tùng chốt) | QD30, US68, US69 | Làm ở bản 1; chủ nhà đồng ý trước; trưởng nhóm thấy số đơn, tiền chênh; trả lời YC14-H1 đến H8; thêm YC14.3 | Quy tắc của nhóm, YC14.1, YC14.2, YC14.3 |
