# Câu hỏi mở về sản phẩm

Hàng đợi chờ Tùng trả lời. Một câu một khối. Mã `YC<n>-H<m>` (hay `QT<n>-H<m>`, `HV<n>-H<m>`, `PQ<n>-H<m>` cho luật chung) không đổi, không dùng lại (CL3). Dựng lại ngày 18/11/2026 theo QD21: câu `CH-xxx` của bản PWA cũ đổi sang mã của YC đang chờ câu trả lời, ba câu lớn chuyển thành QD22, QD23, QD24; bảng đổi mã ở cuối file.

Cách ghi:
- Câu mới: thêm khối ở cuối nhóm, số lớn nhất của nhóm đó cộng 1 (skill ghi-viec-moi). Ghi chỗ gắn, việc bị chặn. Gắn `[MỞ: <mã>]` vào đúng câu trong YC nếu câu hỏi chặn việc.
- Tùng trả lời trong phiên "Tôi là Tùng": đưa câu trả lời vào thân YC (đổi nghĩa thì tăng bản theo CL6), bỏ thẻ `[MỞ]`, đổi trạng thái sang `da-tra-loi`, ghi ngày và câu nguyên văn dưới khối (skill chot-quyet-dinh).
- Câu có nhiều phương án thật và chạm nhiều YC thì chuyển thành QD cho-chot, khối này ghi "chuyển sang QDn".
- Trạng thái: `mo`, `mot-phan`, `da-tra-loi`.

## YC1

### YC1-H1 · da-tra-loi
Ô "Họ và tên" sửa được không?
Gắn ở: YC1.4. Tới khi có câu trả lời: chỉ xem.
Trả lời: Claude tự chốt, 19/11/2026 (QD25, Tùng: "những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): sửa được, luật kiểm như ở A2. Canvas PWA vẽ ô sửa được ở P2.

### YC1-H2 · da-tra-loi
Xuất CSV: đặt phòng thuộc khoảng thời gian đã chọn theo ngày nhận, hay theo có đêm nằm trong khoảng?
Gắn ở: YC1.6. Tới khi có câu trả lời: theo ngày nhận (khớp DLM.
Trả lời (Claude tự chốt, 21/11/2026, theo lời Tùng giao tự quyết, QD25): Theo ngày nhận, như câu tạm đã ghi và khớp DLM.8 ("Tháng này" tháng 10 ra 8 đặt phòng B1 đến B8). Lý do: mỗi đặt phòng chỉ nằm ở một file, không bị đếm hai lần khi xuất hai tháng liền nhau. Chờ Tùng duyệt lại.

### YC1-H3 · da-tra-loi
Xuất CSV: file có gồm đặt phòng đã hủy không (QD12)?
Gắn ở: YC1.6.
Trả lời (Claude tự chốt, 21/11/2026, theo lời Tùng giao tự quyết, QD25): Không gồm đặt phòng đã hủy. Lý do: đã hủy thì không chiếm đêm, không tính doanh thu (QT2), file dùng để tính tiền. Chờ Tùng duyệt lại.

### YC1-H4 · da-tra-loi
Xuất CSV: chọn "Tất cả" có gồm căn đã xóa không (hàng chip chỉ có căn chưa xóa)?
Gắn ở: YC1.6.
Trả lời (Claude tự chốt, 21/11/2026, theo lời Tùng giao tự quyết, QD25): Có. "Tất cả" gồm đặt phòng của căn đã xóa, dù hàng chip chỉ hiện căn chưa xóa. Lý do: xóa căn giữ đặt phòng (YC3.6), file dùng để đối soát tiền đã thu nên không được mất dòng. Chờ Tùng duyệt lại.

### YC1-H5 · da-tra-loi
Xuất CSV: sale có căn của tôi (QD5) xuất được file cho căn đó không?
Gắn ở: YC1.6.
Trả lời (Claude tự chốt, 21/11/2026, theo lời Tùng giao tự quyết, QD25): Không. Sale không xuất được file, kể cả căn tự nhập của mình, theo PQ20.SALE và mục "Ai được làm gì" của YC1; tab Cá nhân của sale cũng không có dòng xuất file (YC1.3). Chờ Tùng duyệt lại.

### YC1-H6 · da-tra-loi
Người dùng xóa tài khoản trên PWA ở đâu, xác nhận thế nào? Bản Zalo nhận sự kiện người dùng gỡ quyền của app từ Zalo, PWA không có.
Chặn: Màn Cá nhân. Đang tạm làm: `fn_xoa_tai_khoan` đã có, chưa có màn. Hỏi ngày 18/11/2026.
Trả lời: Claude tự chốt, 19/11/2026 (QD25, Tùng: "những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): nút "Xóa tài khoản" ở cuối P2, mở P14 liệt kê điều gì mất và điều gì còn, bấm lần hai ở P14-01 mới xóa (canvas PWA, PR #10).

### YC1-H7 · da-tra-loi
Chính sách quyền riêng tư phải nói giữ dữ liệu gì sau khi người dùng xóa tài khoản, giữ bao lâu, để làm gì?
Gắn ở: YC1.8.
Trả lời: Claude tự chốt, chờ Tùng duyệt lại, 21/11/2026 (QD25): số điện thoại xóa ngay; tên, căn, lịch, giá, đặt phòng, khách giữ để đặt phòng đã có còn chiếm đêm, bên kia còn đối soát và người xóa đăng nhập lại dùng tiếp (QD13); bản sao lưu còn số tối đa 60 ngày; muốn xóa hẳn thì nhắn Zalo, làm trong 30 ngày. Nội dung ở trang Chính sách quyền riêng tư (EN7, src/man/TrangPhapLy.tsx).

### YC1-H8 · da-tra-loi
Ảnh đại diện, tên và số chủ căn tự nhập, tên và số khách do người xóa nhập có bị xóa không?
Gắn ở: YC1.8.
Trả lời (Claude tự chốt, 21/11/2026, theo lời Tùng giao tự quyết, QD25): Không xóa. Chỉ số điện thoại của chính người đó bị xóa (QD13, P14 "Sẽ xóa" chỉ ghi số). Ảnh đại diện, tên giữ để người khác vẫn nhận ra (QT6.5) và để đăng nhập lại là dùng tiếp như cũ (YC1.8 bước 6). Tên, số chủ căn tự nhập và khách do người đó nhập là dữ liệu chỉ người đó thấy (QD11, PQ14.SALE), không ai khác đọc được, nên giữ cho lần quay lại. Chờ Tùng duyệt lại.

### YC1-H9 · da-tra-loi
File xuất CSV có cột "Khách", "SĐT" (chỉ khách chủ nhà tự nhập, QD11): giữ hai cột này hay bỏ?
Gắn ở: YC1.6.
Trả lời (Claude tự chốt, 21/11/2026, theo lời Tùng giao tự quyết, QD25): Giữ hai cột. Chỉ điền khách do chính chủ nhà nhập (PQ20.CHU); khách do sale nhập để trống (QD11, YC1.6-NT4). Chờ Tùng duyệt lại.

### YC1-H10 · da-tra-loi
P4 có "Hướng dẫn sử dụng" nhưng P9 chỉ có phần "CHỦ NHÀ". Sale chưa có hướng dẫn.
Gắn ở: YC1.7.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết, QD25): Sale thấy nhóm "SALE" với 6 mục (xin chủ nhà cho xem lịch, tìm phòng trống, gửi ảnh và giá cho khách, cộng giá bán, gửi yêu cầu đặt phòng, thêm căn tự nhập); chủ nhà chỉ thấy nhóm "CHỦ NHÀ", mỗi vai thấy nhóm của mình. Nội dung các mục chủ nhà còn lại viết theo màn hiện có (src/lib/huongDan.ts). Chờ Tùng duyệt lại chữ.

### YC1-H11 · da-tra-loi
Đổi giờ nhận, trả mặc định có đổi booking đã ghi không, và sale đã gửi khách thì thế nào. Ngoài ra căn có giờ riêng không (P5 nói áp dụng cho tất cả căn).
Gắn ở: YC1.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết, QD25): Không đổi đặt phòng đã ghi (YC1.5-NT2; giờ chép vào đặt phòng lúc tạo, US27). Sale đã gửi khách thì tin đã gửi giữ nguyên, lần soạn sau lấy giờ mới. Căn không có giờ riêng ở bản 1: một giờ chung cho mọi căn của chủ nhà (P5). Chờ Tùng duyệt lại.

### YC1-H12 · da-tra-loi
Mã đăng nhập gửi về email: mấy chữ số, còn hạn bao lâu, bao lâu mới được bấm "Gửi lại mã", nhập sai mấy lần thì phải xin mã mới? Đề xuất theo mặc định của Supabase: 6 chữ số, hạn 1 giờ, gửi lại sau 60 giây.
Gắn ở: YC1.2 bước 2, 3. Chặn: màn nhập mã (US2). Hỏi ngày 19/11/2026.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết. Tôi muốn app lên nhanh nhất có thể, tôi sẽ test và điều chỉnh lại sau. Miễn là bạn update tài liệu đầy đủ là được."): Mã 6 chữ số, còn hạn 1 giờ, gửi lại sau 60 giây (mặc định của Supabase). Nhập sai thì nhập lại được tới khi mã hết hạn, theo giới hạn sẵn có của Supabase.

### YC1-H13 · da-tra-loi
Số điện thoại nhập lúc đăng ký trùng với số của một tài khoản khác thì sao: cho đăng ký (hai tài khoản cùng số), hay báo "Số này đã có tài khoản" và không cho? Số không xác minh bằng mã (QD22).
Gắn ở: YC1.2 bước 4. Chặn: lệnh đăng ký (US2). Hỏi ngày 19/11/2026.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết. Tôi muốn app lên nhanh nhất có thể, tôi sẽ test và điều chỉnh lại sau. Miễn là bạn update tài liệu đầy đủ là được."): Một số điện thoại chỉ đăng ký một tài khoản. Số đã có tài khoản khác thì database từ chối và màn đăng ký báo số đã có tài khoản.

## YC2

### YC2-H1 · da-tra-loi
Đổi chip lọc căn thì số tiền và số đêm có đổi theo căn không?
Gắn ở: YC2.3. Tới khi có câu trả lời: khối luôn là tổng mọi căn.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không. Khối doanh thu luôn là tổng mọi căn của chủ nhà, chip lọc chỉ đổi lưới lịch. Lý do: chủ nhà xem khối này để biết tháng thu bao nhiêu; số đổi theo chip dễ bị đọc nhầm là tổng. Doanh thu từng căn để cho màn Thống kê. Ghi vào YC2.3 r3.

### YC2-H2 · da-tra-loi
Lịch tuần nhiều căn: ô trống của đêm chủ nhà chưa đặt giá hiện gì?
Gắn ở: YC2.5. Tới khi có câu trả lời: ô để trống.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Ô hiện dấu "–" màu xám, vẫn chạm được để ghi đặt phòng như ô trống khác. Lý do: ô để trống hẳn dễ bị đọc là lỗi tải; dấu gạch nói rõ "chưa có giá" mà không chiếm chỗ. Chú thích thêm dòng "–: trống, chưa đặt giá". Ghi vào YC2.5 r5.

### YC2-H3 · da-tra-loi
Danh sách đặt phòng sắp tới: đặt phòng đã hủy có hiện với nhãn "Đã hủy" không?
Gắn ở: YC2.4. Tới khi có câu trả lời: không hiện.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không hiện. Danh sách sắp tới là việc chủ nhà sắp phải đón khách; đặt phòng đã hủy không còn việc gì. Xem lại đặt phòng đã hủy ở chi tiết ngày hay chi tiết đặt phòng. Ghi vào YC2.4 r4.

### YC2-H4 · da-tra-loi
Chuyển giữa lịch tháng (CN1) và lịch tuần (CN2) bằng gì? (a) nút đổi; (b) tự đổi theo số căn.
Gắn ở: YC2.5.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): (a) nút đổi. Dưới tiêu đề CN1 và CN2 có cặp nút "Tháng" "Tuần" (mỗi nút cao 44 px), nút đang xem tô đậm. Mở tab Lịch luôn vào lịch tháng. Sang tuần thì mở tuần chứa ngày đang chọn ở CN1 (chưa chọn thì tuần có hôm nay); về tháng thì mở tháng chứa thứ Hai của tuần đang xem. Lý do: tự đổi theo số căn làm người dùng mất chỗ khi thêm, xóa căn và không xem được kiểu còn lại. Ghi vào YC2.5 r5.

### YC2-H5 · da-tra-loi
Ô "Có khách hôm nay", "Trống tối T7" ở CN2 tính cho hôm nay hay cho tuần đang xem?
Gắn ở: YC2.5. Tới khi có câu trả lời: "Có khách hôm nay" tính theo hôm nay, "Trống tối T7" theo thứ Bảy của tuần đang xem, "Chưa cọc" theo các đặt phòng có đêm trong tuần đang xem.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Giữ đúng cách tạm. "Có khách hôm nay" luôn tính theo hôm nay (giờ Việt Nam) vì chữ ghi "hôm nay"; "Trống tối T7" theo thứ Bảy của tuần đang xem; "Chưa cọc" theo các đặt phòng còn hiệu lực có ít nhất một đêm trong tuần đang xem. Ghi vào YC2.5 r5.

### YC2-H6 · da-tra-loi
Chạm một ngày đã qua ở lịch tháng thì mở gì?
Gắn ở: YC2.2. Tới khi có câu trả lời: mở chi tiết ngày như ngày khác, nút "Đặt phòng" vẫn có (ghi bù được, YC5).
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Mở chi tiết ngày như ngày khác, nút "Đặt phòng" vẫn có để chủ nhà ghi bù khách đã ở (doanh thu, thống kê mới đủ). Ghi vào YC2 r2.

## YC3

### YC3-H1 · da-tra-loi
Chủ nhà thêm căn mới khi đã chia sẻ "tất cả căn" cho sale: có báo cho sale không?
Gắn ở: YC12, YC3, YC6.7.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Có. Sale cần biết căn mới để chào khách; YC3.2 bước 18 đã ghi trigger báo. Ghi dòng "Chủ nhà thêm căn" vào YC12 r2: chỉ sale đã kết nối, chia sẻ "tất cả căn"; chữ chỉ có tên chủ nhà và mã căn, không có giá; không có công tắc.

### YC3-H3 · da-tra-loi
Nút xóa căn đặt ở đâu, xóa xong về màn nào?
Gắn ở: YC3.6.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Nút chữ đỏ "Xóa phòng" ở cuối tab "Thông tin" của CN5-02 (Sửa căn), dưới nút "Lưu thay đổi", vùng bấm 44 px. Xóa được thì về tab Căn (CN5), toast "Đã xóa phòng 3402". Xóa bị từ chối thì ở lại CN5-02, toast đỏ theo bước 43. Lý do: xóa là việc hiếm, đặt cạnh việc sửa căn như xóa đặt phòng ở chi tiết đặt phòng; không để trên thẻ căn để tránh bấm nhầm. Ghi vào YC3.6 r5.

### YC3-H4 · da-tra-loi
Bỏ một ảnh ở CN5-02 có hỏi lại không?
Gắn ở: YC3.5. Tới khi có câu trả lời: không hỏi (ảnh chỉ thật sự bị bỏ khi bấm "Lưu thay đổi").
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không hỏi. Ảnh bỏ ở form chỉ mất thật khi bấm "Lưu thay đổi"; muốn lấy lại thì bấm quay lại và chọn "Bỏ thay đổi" (bước 41). Hỏi thêm mỗi lần bỏ ảnh làm chậm người dùng một tay mà không giữ thêm được gì. Ghi vào YC3.5 r4.

### YC3-H5 · da-tra-loi
Tòa nhà người dùng tự thêm thì khu vực của tòa ghi gì?
Gắn ở: YC3.4. Tới khi có câu trả lời: tòa mới không có khu vực.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Tòa người dùng thêm không có khu vực, danh sách chỉ hiện tên. Tòa Home247 đặt sẵn có khu vực (cột khu_vuc của toa_nha, nạp bằng seed). Quản trị viên bổ sung khu vực sau ở YC13. Ghi vào YC3.4 r3.

### YC3-H6 · da-tra-loi
Tạo căn có dùng mã lần gửi để chống gửi trùng không (hiện chỉ dựa vào luật mã căn không trùng)?
Gắn ở: YC3.2.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Có. QT5.6 đã ghi thêm căn dùng mã lần gửi, bảng can đã có cột client_id không trùng theo người giữ. Gửi lại cùng mã thì trả căn đã tạo. Ghi vào YC3.2 r2, tiêu chí YC3.2-NT9.

### YC3-H7 · da-tra-loi
Chọn được nhiều loại view cho một căn không?
Gắn ở: YC3.4.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Một loại view cho một căn. Bảng can có một cột loai_view, luật kiểm YC3.2 kiểm một giá trị, sale lọc theo một loại; căn nhìn được cả biển và núi thì chủ nhà chọn loại nổi bật nhất. Ghi vào YC3.4 r3.

### YC3-H8 · da-tra-loi
Xóa căn có hỏi lại một lần không? Gợi ý: có, như xóa đặt phòng.
Gắn ở: YC3.6.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Có, theo quy tắc "Xóa phải bấm hai lần" như xóa đặt phòng. Hộp hỏi "Xóa phòng 3402?", dòng phụ "Căn sẽ không còn ở lịch và với sale. Đặt phòng cũ và doanh thu vẫn giữ.", hai nút "Xóa" và "Không". Ghi vào YC3.6 r5.

### YC3-H9 · mo
Chỗ ở không nằm trong tòa chung cư (nhà mặt đất) thì nhập thế nào, có thêm ô địa chỉ không?
Gắn ở: YC3.4. Tới khi có câu trả lời: để trống ô tòa nhà, mã căn đặt tự do như YC3 "Căn tối thiểu". Claude đề xuất lựa chọn "Nhà riêng" kèm một ô địa chỉ. Nguồn: kanban họp 30/12/2026, thẻ k01. Tùng 30/12/2026: đang suy nghĩ.

## YC4

### YC4-H1 · da-tra-loi
Sao chép giá sang căn khác: chép giá của năm đang xem, hay mọi năm có giá?
Gắn ở: YC4.5. Tới khi có câu trả lời: chép năm đang xem ở tab Giá.
Trả lời (Claude tự chốt, 20/11/2026, chờ Tùng duyệt lại, theo QD25): chép năm đang xem ở tab Giá. Chủ nhà thấy đúng thứ mình đang xem (dòng tóm tắt ghi năm), muốn chép năm sau thì đổi năm rồi chép lại. Ghi vào YC4.5 r5.

### YC4-H2 · da-tra-loi
Giá ngày lễ, dịp đặc biệt: sửa, xóa một dải đã lưu thế nào?
Gắn ở: YC4.3.
Trả lời (Claude tự chọn khi sửa giá theo họp 30/12/2026, chờ Tùng duyệt lại): chạm dải đã lưu thì mở lại màn nhập để sửa; có nút "Xóa giá này", hỏi lại một lần. Ghi vào YC4.3 r8 (US71).

### YC4-H3 · mo
Đặt giá ngày lễ, dịp đặc biệt cho nhiều căn: chưa có màn?
Gắn ở: YC4.4.

### YC4-H4 · da-tra-loi
Lưu ngày tính giá cuối tuần xong thì về Cá nhân với toast "Đã lưu ngày tính giá cuối tuần" phải không (chưa có hình)?
Gắn ở: YC4.6.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Đúng. Lưu xong về Cá nhân, toast "Đã lưu ngày tính giá cuối tuần" theo HV8, giống các màn cài đặt khác. Ghi vào YC4.6 r3.

### YC4-H5 · da-tra-loi
Sau khi lưu giá ở tab Giá của căn, ở lại tab Giá hay quay về màn trước?
Gắn ở: YC4.2. Tới khi có câu trả lời: ở lại tab Giá.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Ở lại tab Giá. Chủ nhà thường đặt giá nhiều nhóm tháng liền nhau, ở lại thì không phải mở lại; toast và ô tháng đổi theo đã cho biết lưu xong. Ghi vào YC4.2 r2.

### YC4-H6 · da-tra-loi
Bỏ trống tên khi bật "Là ngày lễ" thì tên tự đặt là gì?
Gắn ở: YC4.3.
Trả lời (Claude tự chốt, 20/11/2026, chờ Tùng duyệt lại, theo QD25): "Ngày lễ <ngày đầu> – <ngày cuối>", ví dụ "Ngày lễ 01/01". Cùng khuôn với "Dịp đặc biệt <ngày đầu> – <ngày cuối>" để chủ nhà nhận ra dải nằm ở mục Giá ngày lễ. Ghi vào YC4.3 r4.

### YC4-H7 · da-tra-loi
Năm sau chưa đặt giá thì để trống hay lấy theo năm trước?
Gắn ở: YC4.2, QT5.3.
Trả lời (Tùng, 29/12/2026): "giá 2027 phải update theo 2026 chứ". Claude hiểu là: tháng chưa đặt riêng lấy giá cùng tháng của năm gần nhất trước đó, sửa giá 2026 thì 2027 đổi theo. Ghi vào QT5.3 r3, YC4.2 r7 (BG16).
Trả lời lại (Tùng, 30/12/2026, ghi chú trên kanban họp): "giá 2027 không tự lấy theo 2026". Bỏ cách trên: tháng chưa đặt thì chưa có giá. Ghi vào QT5.3 r4, YC4 r8 (BG20).

### YC4-H8 · da-tra-loi
Giá ngày lễ, dịp đặc biệt của năm 2026 có tự lấy sang đúng dịp đó của năm 2027 không?
Gắn ở: YC4.3. Tới khi có câu trả lời: không lấy sang, tab Giá có dòng nhắc đặt riêng.
Trả lời: theo YC4-H7 trả lời lại ngày 30/12/2026, năm sau không tự lấy giá nào của năm trước, giá lễ cũng vậy.

## YC5

### YC5-H1 · da-tra-loi
Form đặt phòng: nhập tên một khách mới chưa có trên hàng chip "Khách / Sale" bằng cách nào?
Gắn ở: YC5.2.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Chọn "Khách lẻ" thì dưới hàng chip hiện ô "Tên khách (không bắt buộc)". Chạm một chip tên đã dùng thì ô này điền sẵn tên đó. Gõ tên mới rồi lưu thì lần sau tên đó thành chip. Ghi vào YC5 r2 (YC5.2 bản 2, NT12).

### YC5-H2 · da-tra-loi
Form đặt phòng chưa có ô số điện thoại khách: có thêm ô không?
Gắn ở: YC5.3.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Có. Cạnh ô tên khách có ô "Số điện thoại khách (không bắt buộc)", chỉ khi người đặt là khách lẻ. Lưu vào phần riêng của chủ nhà, chỉ chủ nhà thấy (QD11). Bỏ khoảng trắng, dấu chấm, gạch ngang rồi phải còn 9 đến 11 chữ số, sai thì "Số điện thoại khách không hợp lệ". Ghi vào YC5 r2 (YC5.2 bản 2, NT13).

### YC5-H3 · da-tra-loi
Tiền phòng 0 đồng (chủ nhà cho người quen ở miễn phí) có được ghi không?
Gắn ở: YC5.6. Tới khi có câu trả lời: database chặn.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không. Tiền phòng phải lớn hơn 0 cả khi ghi lẫn khi sửa, câu lỗi "Tiền phòng phải lớn hơn 0" (giống fn_tao_booking). Cho người quen ở miễn phí là việc hiếm; ghi 0 làm doanh thu và giá bán của sale khó hiểu. Ghi vào YC5.6 bản 2.

### YC5-H4 · da-tra-loi
Đổi căn của đặt phòng có sale: căn mới có phải nằm trong các căn sale được xem không?
Gắn ở: YC5.6.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Có. Đặt phòng có sale chỉ đổi sang căn mà sale đó đang được xem (chia sẻ tất cả, hay chọn căn có căn đó). Không thì database từ chối với câu "Sale này không được xem căn này". Lý do: sale phải luôn thấy đặt phòng mình đứng tên (PQ7.SALE). Ghi vào YC5.6 bản 2.

### YC5-H5 · da-tra-loi
Đổi người đặt (giữa khách lẻ và sale, hay sang sale khác)?
Gắn ở: YC5.6. Tới khi có câu trả lời: ô người đặt khóa ở form sửa.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không đổi người đặt ở form sửa. Ô người đặt khóa, hiện người đặt hiện tại. Muốn đổi thì xóa (khách lẻ) hay xin hủy (có sale) rồi ghi đặt phòng mới. Lý do: phần riêng (khách, giá bán) gắn với người đã nhập (QD11), đổi người đặt sẽ làm mất hay lộ phần riêng đó. Ghi vào YC5.6 bản 2.

### YC5-H6 · da-tra-loi
Đổi trạng thái tiền bằng tay thì bỏ trạng thái nhớ để hoàn tác, hay giữ nút "Hoàn tác"?
Gắn ở: YC5, YC5.6.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Đổi trạng thái tiền ở form sửa thì bỏ trạng thái nhớ: nút "Hoàn tác: chưa thu đủ" không còn, nhãn theo trạng thái mới. Giữ nguyên trạng thái tiền thì trạng thái nhớ còn. Ghi vào YC5.6 bản 2.

### YC5-H7 · mo
Sửa, ghi đã thu đủ khi đặt phòng đang chờ hủy hay đã hủy?
Gắn ở: YC5.8.

### YC5-H8 · da-tra-loi
Chỉ đổi tiền phòng mà giữ ngày thì tiền từng đêm chia lại theo bảng giá lúc nào?
Gắn ở: YC5.6.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Tính lại lúc lưu, theo QT4.2: không đổi căn, ngày, tiền phòng thì giữ nguyên tiền từng đêm cũ. Có đổi một trong ba: tổng bằng tổng bảng giá hiện tại của các đêm mới thì mỗi đêm theo bảng giá; khác thì chia đều tổng cho các đêm, phần lẻ dồn vào đêm cuối. Ghi vào YC5.6 bản 2.

### YC5-H9 · da-tra-loi
Chỉ sửa ghi chú hay khách thì sale có được báo không?
Gắn ở: YC5.6.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không báo. Sale chỉ được báo khi chủ nhà đổi căn, ngày hay tiền phòng, vì đó là điều sale đã báo khách. Ghi chú, khách, số khách, giờ, trạng thái tiền của chủ nhà không báo. Ghi vào YC5.6 bản 2.

### YC5-H10 · da-tra-loi
Giá bán nhỏ hơn tiền phòng (tiền chênh âm) được không, và sale đã bị ngừng có sửa giá bán không?
Gắn ở: YC5.9.
Trả lời 2026-11-20 (Claude tự chốt, QD25, chờ Tùng duyệt lại): chênh âm được, giá bán phải lớn hơn 0; sale bị ngừng vẫn sửa giá bán đặt phòng cũ; đặt phòng đã hủy thì không sửa. Ghi ở YC5 r6.

### YC5-H11 · da-tra-loi
Màn phía sale (thông báo, chi tiết đặt phòng, sửa giá bán) chưa có hình?
Gắn ở: YC5.9.
Trả lời 2026-11-20 (Claude tự chốt, QD25, chờ Tùng duyệt lại): dựng theo khung S3-10, mở từ S7-03; thông báo nối khi làm YC12. Ghi ở YC5 r6.

### YC5-H12 · da-tra-loi
Chủ nhà ghi tên, số khách cho đặt phòng có sale ở đâu?
Gắn ở: YC5.2. Tới khi có câu trả lời: chọn sale thì không nhập được tên khách.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Chọn sale thì chủ nhà không nhập tên, số điện thoại khách: khách của đặt phòng có sale do sale giữ (QD11). Chủ nhà cần ghi gì thì dùng ô "Ghi chú". Ghi vào YC5 r2.

### YC5-H13 · da-tra-loi
Giá bán điền sẵn khi chủ nhà ghi giúp sale có làm tròn lên 50.000đ khi sale bật làm tròn không?
Gắn ở: YC5, YC5.4.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Có. Giá bán của sale ở mọi chỗ theo một luật QT5.4: từng đêm lấy tiền đêm của đặt phòng (QT4.2) cộng mức cộng của sale cho căn, sale bật làm tròn thì làm tròn lên 50.000đ từng đêm rồi mới cộng (GD13). Nếu không làm tròn, cùng một căn cùng ngày sale thấy giá bán ở S3 khác giá bán của đặt phòng chủ ghi giúp. Ghi vào YC5 r5.

### YC5-H14 · mo
Có xin hủy được đặt phòng đã qua ngày trả không?
Gắn ở: YC5.8.

### YC5-H15 · mo
Sale đã bị ngừng cho xem xin hủy được không?
Gắn ở: YC5.8.

### YC5-H16 · mo
Bên kia của đặt phòng đã xóa tài khoản thì xin hủy thế nào (không ai đồng ý được)?
Gắn ở: YC5.8.

### YC5-H17 · da-tra-loi
Vị trí nút "Xin hủy" và khối trả lời ở chi tiết đặt phòng của chủ nhà (CN3-02) và của sale: chưa có hình?
Gắn ở: YC5.8.
Trả lời 2026-11-20 (Claude tự chốt, QD25, chờ Tùng duyệt lại): cuối chi tiết đặt phòng, chỗ nút "Xóa đặt phòng" của khách lẻ, hỏi lại bằng hộp từ dưới lên. Ghi ở YC5 r7.

### YC5-H18 · da-tra-loi
Xin hủy hết hạn sau bao lâu, và hết hạn thì đặt phòng thành gì?
Gắn ở: YC5.8.
Trả lời (Tùng chốt, 29/12/2026: "đồng ý hết nhưng câu 3 và 7 cần xem lại"): Đang chờ thì khóa sửa và thu tiền. Quá 7 ngày không trả lời thì lời xin hết hạn, đặt phòng vẫn hiệu lực. Bên kia đã xóa tài khoản thì bên còn lại hủy được ngay. Ghi vào YC5 r9.

### YC5-H19 · da-tra-loi
Chọn "Đã cọc · còn thu" thì số tiền cọc có bắt buộc không?
Gắn ở: YC5.2. Tới khi có câu trả lời: ô để trống vẫn lưu được.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không bắt buộc. Để trống vẫn lưu được (chủ nhà có khi chưa nhớ số tiền cọc), chi tiết đặt phòng ghi "Đã cọc · còn thu" không kèm số. Ghi vào YC5 r2.

## YC6

### YC6-H1 · da-tra-loi
Chủ nhà ngừng được sale đã xóa tài khoản không?
Gắn ở: YC6.2.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không cần. Dòng của sale đã xóa tài khoản không mở được và chỉ có nút "Bỏ dòng" (bước 7); tài khoản đã xóa không còn đọc được gì nên không cần ngừng. Ghi vào YC6.2 r5.

### YC6-H2 · da-tra-loi
Sale có thu hồi được link xin lịch của mình không, ở đâu?
Gắn ở: YC6.4.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Bản 1 không có. Link xin lịch chỉ cho chủ nhà mở lời đồng ý cho sale xem lịch của chính chủ nhà đó (YC6.5); người lạ cầm link cũng chỉ có thể chia sẻ lịch của họ cho sale, không đọc được gì của sale. Sale không muốn xem lịch của ai thì bỏ nguồn đó ở Nguồn phòng (YC10.2). Ghi vào YC6.4 r7.

### YC6-H3 · da-tra-loi
Kết nối đã tạo từ link đã thu hồi còn dùng không?
Gắn ở: YC6.3.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Còn dùng, theo QD8 ("sale đã thêm trước đó vẫn giữ kết nối"). Thu hồi link chỉ chặn người mở link sau đó; muốn bỏ một sale thì dùng "Ngừng cho xem lịch" ở CN7-04 (YC6.2). Ghi vào YC6.3 r6.

### YC6-H4 · da-tra-loi
Chủ nhà mở dòng chưa kết nối, đã ngừng thì thấy gì?
Gắn ở: YC6.2. Tới khi có câu trả lời: mở được với những gì có.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Mở được với những gì có. Dòng chưa kết nối (thêm tay): tên, số chủ nhà đã nhập, nút "Gọi", nút "Xóa sale này"; không có công tắc "Tình trạng cọc", không có nút "Ngừng cho xem lịch". Dòng đã ngừng: tên, số (nếu sale đã cho), ngày ngừng, danh sách đặt phòng cũ của sale với chủ nhà; không có công tắc, không có nút ngừng. Ghi vào YC6.2 r5.

### YC6-H5 · da-tra-loi
Người tạo link mời đã xóa tài khoản thì người mở link thấy gì?
Gắn ở: YC6.3. Tới khi có câu trả lời: coi như link không dùng được.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Giữ cách tạm: link không dùng được. Người mở thấy A1-link-01 với câu "Link mời không còn dùng được." như link đã thu hồi; xem trước không trả tên hay căn của người đã xóa tài khoản. Ghi vào YC6.3 r6.

### YC6-H6 · da-tra-loi
Có thông báo khi sale tự bấm "Thêm lịch" không (cho sale, cho chủ nhà)?
Gắn ở: YC6.3. Tới khi có câu trả lời: không.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Giữ cách tạm: không có thông báo. Sale đã thấy toast "Đã thêm lịch …" (A10-02); chủ nhà thấy sale mới ở nhóm "Đã kết nối" của CN7. Thêm thông báo để sau khi có nhu cầu thật. Ghi vào YC6.3 r6.

### YC6-H7 · da-tra-loi
Sale đã kết nối nhận thêm link gửi lịch thì phạm vi có đổi không?
Gắn ở: YC6.6. Tới khi có câu trả lời: giữ phạm vi cũ.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Link gửi lịch chỉ mở rộng, không bao giờ thu hẹp. Đã "tất cả căn" thì giữ. Đang theo danh sách căn thì thêm các căn trong link vào danh sách. Chủ nhà gửi lịch là muốn sale thấy thêm căn; muốn bớt căn thì sửa phạm vi hay ngừng ở CN7-04. Ghi vào YC6.6 r9, thêm NT5.

### YC6-H8 · da-tra-loi
Gửi lịch theo căn: chưa chọn căn nào thì nút gửi có bấm được không?
Gắn ở: YC6.6.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không bấm được, kèm dòng "Chọn ít nhất một căn". Link không có căn nào mở ra trống, sale không làm được gì. Ghi vào YC6.6 r9, thêm NT6.

### YC6-H9 · da-tra-loi
Chủ nhà có thu hồi được link gửi lịch theo căn không?
Gắn ở: YC6.6.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Bản 1 không có nút thu hồi. Mỗi lần gửi tạo một link mới, nên một chủ nhà có thể có nhiều link; làm màn quản lý từng link là việc lớn mà lợi ít. Link hết hạn sau 21 ngày, xem trước không có giá; chủ nhà muốn bỏ một sale đã thêm thì dùng "Ngừng cho xem lịch" ở CN7-04. Ghi vào YC6.6 r9.

### YC6-H10 · da-tra-loi
Chủ nhà thu hồi link mời ở màn nào; người mở link đã hết hạn hay đã thu hồi thấy gì?
Chặn: Màn Thêm lịch khi link hỏng. Đang tạm làm: Hiện "Link mời không còn dùng được" hoặc "Link mời đã hết hạn". Hỏi ngày 18/11/2026.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Thu hồi ở CN7: nút chữ "Đổi link mời" dưới hai nút gửi link, hỏi lại "Đổi link mời? Link cũ sẽ không dùng được nữa. Sale đã thêm lịch vẫn giữ." với "Đổi link" và "Không". Đổi thì link cũ bị thu hồi, lần gửi sau tạo link mới. Người mở link hỏng thấy A1-link-01: thu hồi hoặc người tạo đã xóa tài khoản "Link mời không còn dùng được.", quá 21 ngày "Link mời đã hết hạn.", cả hai kèm dòng "Nhờ chủ nhà gửi link mới." Ghi vào YC6.3 r6.

### YC6-H11 · da-tra-loi
Sale chủ nhà thêm tay bằng tên và số (CN7-05) ghép với tài khoản thật của sale thế nào? (a) ghép khi số điện thoại trùng; (b) chỉ ghép qua link; (c) chủ gộp tay.
Gắn ở: YC6.2. Tới khi có câu trả lời: không ghép, không chặn số trùng.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): (b) Chỉ ghép qua link. Sale chủ nhà thêm tay ở CN7-05 là một dòng ghi nhớ của chủ nhà, ở nhóm "Chưa kết nối", không tự ghép với tài khoản có cùng số, không chặn số trùng. Lý do: số điện thoại trong app không được xác minh, ghép tự động theo số có thể cho nhầm người xem lịch; ghép qua link thì chính sale bấm nhận. Ghi vào YC6.2 r5.

### YC6-H12 · da-tra-loi
Chủ nhà từ chối lời xin xem lịch ở A8 thì sale có được báo không?
Gắn ở: YC6.5.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không báo. Báo từ chối dễ làm hai bên khó xử, chủ nhà ở Hạ Long thường quen biết sale; sale đã thấy số "chủ nhà đã đồng ý" ở A7 không tăng. Từ chối không ghi gì nên chủ nhà đổi ý vẫn bấm lại link được. Ghi vào YC6.5 r8.

### YC6-H13 · da-tra-loi
Nút "Nhắc lại" ở CN7 và "Gửi link cho chủ nhà khác" ở A7 làm gì?
Gắn ở: YC6.2, YC6.4. Tới khi có câu trả lời: mở lại A6.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Bản 1 không có nút "Nhắc lại" ở CN7. Muốn nhắc sale chưa kết nối thì chủ nhà bấm lại "Chia sẻ link mời" hoặc "Sao chép link" ở đầu CN7. Nút "Gửi link cho chủ nhà khác" ở A7 mở lại A6 như cách tạm. Lý do: nhắc lại cũng chỉ là gửi lại link, thêm nút riêng cho mỗi dòng không thêm được gì. Ghi vào YC6.2, YC6.4 r5.

### YC6-H14 · da-tra-loi
Tài khoản chọn vai chủ nhà mở link xin lịch của sale, hay vai sale bấm đồng ý ở A8: xử lý thế nào?
Gắn ở: YC6.3.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không tạo kết nối, báo rõ. Tài khoản vai chủ nhà mở link mời sale: A10 hiện tên chủ nhà và căn như xem trước, thay nút bằng dòng "Link này dành cho sale. Tài khoản của bạn đang là chủ nhà." và nút "Về lịch của tôi". Ngược lại, tài khoản vai sale mở link xin lịch của sale khác (A8): hiện "Link này dành cho chủ nhà." và nút "Về lịch của tôi". Database từ chối tạo kết nối khi vai người gọi không đúng. Lý do: một tài khoản một vai (YC1); tự đổi vai sẽ làm mất dữ liệu đang dùng. Ghi vào YC6.3 r6.

### YC6-H15 · da-tra-loi
Người tạo link tự bấm link của mình (chủ nhà mở link mời sale của chính họ, sale mở link xin kết nối của chính họ): chặn, bỏ qua, hay coi như thường? Nguồn chưa nói. Thêm ngày 2026-11-04.
Gắn ở: YC6.3.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Coi như xem trước, không cho thêm. Người tạo link mở link của chính mình: thấy xem trước, dòng "Đây là link mời của bạn. Gửi link này cho sale để họ xem lịch." thay nút "Thêm lịch"; database từ chối kết nối với chính mình. Lý do: chủ nhà hay tự bấm thử link trước khi gửi, nên cho xem được để yên tâm. Ghi vào YC6.3 r6.

### YC6-H16 · da-tra-loi
Chủ nhà có xem lại và xóa được dòng kết nối đã dừng (sale thêm tay chưa kết nối, sale đã bị ngừng) không?
Gắn ở: YC6.2.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Có xem, xóa có điều kiện. Dòng sale thêm tay (chưa kết nối) mở được và có nút "Xóa sale này" (hỏi lại một lần); xóa thì dòng biến mất. Dòng sale đã bị ngừng nằm ở nhóm "Đã ngừng" cuối CN7, mở được để xem đặt phòng cũ, không xóa được (giữ lịch sử đặt phòng). Bản 1 không có nút "Cho xem lại"; muốn cho xem lại thì gửi link mời, sale nhận link thì kết nối trở lại (YC6.3). Ghi vào YC6.2 r5.
Đổi (Tùng chốt, 31/12/2026: "làm cho xem lại. chạy đi"): có nút "Cho xem lại", link mời không mở lại được. Ghi vào QD31, YC6.2 r12.

## YC7

### YC6-H17 · da-tra-loi
Chủ nhà bấm Đồng ý ở A8 khi đã có kết nối với sale đó (đã kết nối, sale đã bỏ nguồn, chưa kết nối, chủ đã ngừng), hoặc mở link của chính mình thì sao?
Gắn ở: YC6.5.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Đã kết nối thì giữ nguyên, không tạo dòng mới (mỗi cặp chủ nhà, sale một dòng). Sale đã bỏ nguồn hay chưa kết nối thì chuyển thành đã kết nối, vì sale chủ động xin. Chủ đã ngừng thì A8-01 như NT4, cho xem lại dùng CN7-04. Link của chính mình thì A8-01. Ghi vào YC6.5 r8, thêm NT6, NT7.

### YC6-H18 · da-tra-loi
Người mở link xin lịch chưa chọn vai, hoặc đang ở vai sale thì sao?
Gắn ở: YC6.5.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Chưa chọn vai thì chọn sẵn vai chủ nhà (giống link mời chọn sẵn vai sale, YC6.3). Đang ở vai sale vẫn thấy A8, đồng ý xong chuyển sang vai chủ nhà, vì người bấm link xin lịch là người có phòng. Ghi vào YC6.5 r8.

### YC6-H19 · da-tra-loi
Toast "chủ nhà đã đồng ý" ghi căn thế nào khi chủ nhà có nhiều căn hay chưa có căn; gom thông báo tính 10 phút từ lúc nào?
Gắn ở: YC6.8.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Ghi tên tòa và mã căn, tối đa 3 căn rồi "và N căn khác", để toast không dài quá hai dòng trên điện thoại. Chưa có căn: "Chưa có căn nào, căn mới sẽ tự hiện" (YC6.7). Gom vào dòng chưa đọc tạo chưa quá 10 phút (GD15); đã đọc thì dòng mới, để sale không bỏ sót lần đồng ý sau khi đã xem. Ghi vào YC6.8 r11, thêm NT3.

### YC6-H20 · da-tra-loi
Toast hiện lại mỗi lần mở app không, tắt khi nào, nút "Xem" đi đâu khi chưa có Nguồn phòng?
Gắn ở: YC6.8.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Mỗi dòng thông báo hiện toast một lần trên một máy; máy nhớ dòng đã hiện trong bộ nhớ máy (mất thì hiện lại một lần, chấp nhận được). Tự tắt sau 6 giây theo HV8. Hiện toast không phải là đã đọc; đọc ở YC12. Tới khi có YC10.1, "Xem" về lịch của sale. Ghi vào YC6.8 r11, thêm NT4.

### YC7-H1 · da-tra-loi
Tìm phòng: có cho chọn ngày nhận trước hôm nay không?
Gắn ở: YC7.2. Tới khi có câu trả lời: không chọn được ngày trước hôm nay.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không chọn được ngày nhận trước hôm nay (giờ Việt Nam). Tìm phòng là để báo khách đêm sắp tới; đêm đã qua không bán được nữa. Lịch ô ngày trước hôm nay mờ, không bấm được. Ghi vào YC7.2 r3.

### YC7-H2 · da-tra-loi
Chip tòa "Khác" ở màn tìm phòng làm gì?
Gắn ở: YC7.2.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Bản 1 không có chip "Khác". Danh sách tòa chỉ gồm tòa người gọi đã dùng rồi tòa có sẵn; căn không có tòa vẫn ra khi không lọc tòa. Thêm "Khác" để sau khi có nhu cầu thật. Ghi vào YC7.2 r3.

### YC7-H3 · da-tra-loi
Lọc "Giá mỗi đêm" ở màn tìm phòng làm gì?
Gắn ở: YC7.2.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Bản 1 không có lọc "Giá mỗi đêm". Kết quả đã sắp được theo "Giá tăng dần" (YC7.1), đủ để sale tìm căn rẻ; thêm lọc giá làm màn dày hơn với người lớn tuổi. Ghi vào YC7.2 r3.

### YC7-H4 · da-tra-loi
Kết quả tìm phòng: lịch tuần S4 bắt đầu từ ngày nào?
Gắn ở: YC7.3. Tới khi có câu trả lời: từ ngày nhận.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Từ ngày nhận. Bảng 7 cột bắt đầu ở đêm khách hỏi nên các đêm được tô nằm bên trái, sale thấy ngay; khoảng dài hơn 7 đêm thì bấm › như S1. Ghi vào YC7.3 r4.

### YC7-H5 · da-tra-loi
"Tìm gần đây": tìm hai lần cùng điều kiện thì ghi hai dòng hay một?
Gắn ở: YC7.2. Tới khi có câu trả lời: lần tìm trùng đưa lên đầu, không thêm dòng.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Một dòng. Lần tìm trùng hệt điều kiện (ngày nhận, ngày trả, số phòng ngủ, tòa, view) đưa lên đầu, cập nhật lúc tìm, không thêm dòng; nhờ vậy 5 dòng không bị lặp. Ghi vào YC7.2 r3.

### YC7-H6 · da-tra-loi
Mở S3 từ lịch 7 ngày (không có ngày khách hỏi) thì ngày ở là gì?
Gắn ở: YC7.4. Tới khi có câu trả lời: hôm nay, 1 đêm.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Ngày đầu của khoảng 7 ngày đang xem ở S1 (hôm nay nếu chưa bấm ›), 1 đêm; không tô "Ngày khách hỏi" vì khách chưa hỏi ngày nào. Sale đã lùi tiến tuần là đang nghĩ tới tuần đó, nên mở đúng tuần đó có ích hơn hôm nay. Ghi vào YC7.4 r5.

### YC7-H7 · da-tra-loi
Sale đã đặt mức cộng riêng cho một căn: quay về dùng mức cộng mặc định bằng cách nào?
Gắn ở: YC7.4. Tới khi có câu trả lời: chip "Mặc định" đầu hàng.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Chip "Mặc định" đứng đầu hàng chip, ghi kèm mức mặc định (ví dụ "Mặc định +400k"). Chọn nó thì database xóa mức cộng riêng của sale cho căn đó, giá bán tính lại theo mức mặc định. Đang dùng mặc định thì chip này được chọn sẵn. Ghi vào YC7.4 r5.

### YC7-H8 · da-tra-loi
Tab Lịch của sale chưa có nguồn phòng nhưng đã gửi link xin lịch: hiện A5 hay A7? YC7.1-NT1 nói A5 khi chưa có nguồn phòng; A7 và A7-00 ghi "Vào từ: tab Lịch của sale chưa có nguồn", A7-00 ghi "gần giống A5, có thể gộp". Thêm: hai nút "Gửi link cho chủ nhà khác", "Thêm căn tự nhập" ở A7 chưa nối màn nào trong A7, còn A7-01 vẽ nút "Gửi link cho chủ nhà khác" mở A6 (YC6.4 bước 5 ghi chưa vẽ). Phương án: a) chưa gửi lần nào thì A5, đã gửi thì A7 (bả
Gắn ở: YC7.1. Tới khi có câu trả lời: A5.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Phương án a. Chưa gửi lần nào thì A5, đã gửi thì A7, vừa chia sẻ thì A7-01; có căn thì S1. A7 cho sale thấy lời xin đang chờ, A5 thì chưa có gì để chờ. US38 đã làm đúng như vậy. Ghi vào YC7.1 r2.

### YC7-H9 · da-tra-loi
"Bán nhiều nhất" (sắp xếp) đếm theo gì: booking đã chấp nhận, doanh số hay số lần gửi khách.
Gắn ở: YC7.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Đếm số đặt phòng chưa hủy của chính sale ở căn đó có ngày nhận trong 90 ngày gần nhất. Sale chỉ thấy đặt phòng của mình (QD7), nên chỉ đếm được của mình; đếm số lần thay vì tiền để không phụ thuộc giá; 90 ngày để căn bán tốt gần đây lên đầu. Bằng nhau thì theo tên. Ghi vào YC7 r2 (Quy tắc Sắp xếp).

### YC7-H10 · da-tra-loi
Chip "Tùy chọn" của mức cộng nhập thế nào, giới hạn bao nhiêu?
Gắn ở: YC7.4, YC7.5.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Ô nhập số bằng bàn phím số, theo nghìn đồng, 0 tới 5.000.000đ mỗi đêm. Giá phòng ở Hạ Long vài trăm nghìn tới vài triệu một đêm, 5 triệu là trần rộng mà vẫn chặn gõ nhầm thêm số 0. Database cũng kiểm. Ghi vào YC7.5 r6, thêm NT6.

### YC7-H11 · da-tra-loi
Ví dụ ở P10 lấy giá căn nào?
Gắn ở: YC7.5.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Giá cố định 1.100.000đ một đêm, 2 đêm. Sale mới chưa có căn vẫn thấy ví dụ; ví dụ chỉ để hiểu cách cộng, không cần là căn thật. Ghi vào YC7.5 r6.

## YC8

### YC8-H1 · da-tra-loi
Gửi khách: mỗi lần gửi tối đa bao nhiêu căn?
Gắn ở: YC8.1. Tới khi có câu trả lời: 10 căn.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Tối đa 10 căn mỗi lần gửi. Lệnh soạn tin quá 10 căn thì database từ chối; S5 ghi "Mỗi lần gửi tối đa 10 căn. Quay lại bỏ bớt căn." 10 căn đã dài cho một khách đọc trên Zalo. Ghi vào YC8.1 r4, thêm YC8.1-NT12.

### YC8-H2 · da-tra-loi
Chủ nhà đổi ngày một đặt phòng (YC5.6) sang đêm của lần gửi có tính là "vừa có người đặt" để báo sale không?
Gắn ở: YC8.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Có. Chủ nhà đổi ngày một đặt phòng mà đêm mới chiếm ít nhất một đêm của lần gửi còn hiệu lực thì báo sale như đặt phòng mới, trừ khi sale đó là người đứng tên đặt phòng. Với sale, căn đã hết đêm đó, giống hệt một đặt phòng mới. Ghi vào YC8 r4, thêm YC8.1-NT16.

### YC8-H3 · da-tra-loi
Sao chép chữ (không qua bảng chia sẻ) có ghi lần gửi để báo khi căn có người đặt không?
Gắn ở: YC8.1.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Có ghi. Sao chép chữ là cách gửi thay khi máy không có bảng chia sẻ (HV6), sale vẫn gửi cho khách, nên không ghi thì sale không được báo khi căn có người đặt. Báo thừa một lần ít hại hơn hứa với khách một căn đã hết. "Sao chép chữ cả N căn" ghi lần gửi cho cả N căn. Ghi vào YC8.1 r4, thêm YC8.1-NT13.

### YC8-H4 · da-tra-loi
Căn chưa có giá cho một đêm trong khoảng thì chữ ghi gì?
Gắn ở: YC8.1. Tới khi có câu trả lời: ghi "Giá: hỏi lại".
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Căn thiếu giá ít nhất một đêm trong khoảng thì chỗ giá ghi "Giá: hỏi lại", không ghi tổng của các đêm có giá (tổng thiếu đêm sẽ làm khách hiểu sai). Ghi vào YC8.1 r4, thêm YC8.1-NT14.

### YC8-H5 · da-tra-loi
Sale gửi căn cho khách thế nào trên PWA? Bản Zalo dùng cửa sổ chia sẻ của Zalo (YC8.1). Đề xuất: nút "Gửi cho khách" mở bảng chia sẻ của điện thoại (Web Share API) với chữ và ảnh; sale chọn Zalo trong bảng đó. Điện thoại không hỗ trợ chia sẻ ảnh thì chép chữ và tải ảnh về.
Chặn: Màn gửi khách. Đang tạm làm: Chưa làm. Hỏi ngày 18/11/2026.
Trả lời: Tùng, 19/11/2026 (thread design): "Gửi qua Zalo thì thành "Chia sẻ" sau này có thể gửi trong app luôn, bên kia nhận được luôn." Nút gửi đều mở bảng chia sẻ của điện thoại, chữ nút bắt đầu bằng "Chia sẻ". Bước chọn sale ở CN10 chỉ để nhắc người nhận, link dùng được cho sale nào mở (Claude tự chốt, QD25).

### YC8-H6 · da-tra-loi
Số ảnh gửi mỗi lần. Căn có thể có tới 12 ảnh (YC3, YC4), còn S5 ghi "Gửi 6 ảnh qua Zalo". Cửa sổ chia sẻ của Zalo nhận tối đa 10 ảnh một lần. Căn có 12 ảnh thì sale gửi sao: chọn ảnh, chia hai lần, hay chỉ gửi 10 ảnh đầu. Thiết kế chưa vẽ chọn ảnh.
Gắn ở: YC8.1. Tới khi có câu trả lời: gửi 10 ảnh đầu.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Gửi 10 ảnh đầu theo thứ tự ảnh của căn. Căn có hơn 10 ảnh thì dòng số ảnh ghi "12 ảnh, gửi 10 ảnh đầu", nút ghi "Gửi 10 ảnh". Chưa làm chọn ảnh vì thiết kế chưa vẽ. Ghi vào YC8.1 r4, thêm YC8.1-NT15.

### YC8-H7 · da-tra-loi
Có hiện nhãn "Đã gửi" trên căn đã gửi khách, và có đếm lần gửi cho thống kê không?
Gắn ở: YC8.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Bản 1 không có nhãn "Đã gửi" và không đếm lần gửi cho thống kê. YC11 không có chỉ số nào cần lần gửi; lần gửi chỉ dùng để báo căn có người đặt. Ghi vào YC8 r4 mục Phạm vi.

### YC8-H8 · da-tra-loi
Mẫu tin có [Danh sách căn] cho cả tin, còn S5 chia sẻ chữ từng căn một. Mẫu áp vào chỗ nào ở S5, và mỗi dòng căn trong [Danh sách căn] ghi thế nào (hình P11 ghi "1. Căn view biển Bãi Cháy, 2PN: 2.600.000đ / 2 đêm", khác chữ khối ở S5)?
Gắn ở: YC8.1, YC8.2. Hỏi ngày 19/11/2026 khi chuẩn bị US49.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Mẫu tin áp cho "Sao chép chữ cả N căn": cả tin theo mẫu, [Danh sách căn] là các dòng căn đánh số theo thứ tự trên màn. "Chia sẻ chữ" và "Sao chép chữ" của một khối chỉ gửi chữ của căn đó, không theo mẫu, vì khách nhận từng căn kèm ảnh. Mỗi dòng căn dùng đúng chữ của khối ở S5 ("ICON40 1509 · 2PN · 3 giường, view biển Bãi Cháy", xuống dòng "10/10 → 12/10 (2 đêm): 2.600.000đ"), để hai nơi không lệch nhau; hình P11 lệch thì theo YC. [Ngày] là "10/10 → 12/10", [Số đêm] là "2 đêm", [Số căn] là số, [Tên sale] là tên trong hồ sơ. Mẫu mặc định lấy từ hình P11. Ghi vào YC8 r5.

### YC8-H9 · da-tra-loi
Sale lưu mẫu rỗng, hoặc mẫu không có [Danh sách căn], thì sao?
Gắn ở: YC8.2. Hỏi ngày 19/11/2026 khi chuẩn bị US49.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không cho lưu. Mẫu thiếu [Danh sách căn] thì tin gửi khách không có căn nào, chắc chắn là lỗi. Nút Lưu mờ và ghi "Mẫu cần có [Danh sách căn]"; database cũng từ chối mẫu rỗng, thiếu [Danh sách căn] hay quá 2.000 ký tự, mẫu cũ giữ nguyên. Ghi vào YC8.2 r5, thêm YC8.2-NT5.

## YC9

### YC9-H1 · da-tra-loi
Sale gửi yêu cầu với ngày nhận trước hôm nay thì sao?
Gắn ở: YC9.1.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Ngày nhận trước hôm nay (giờ Việt Nam) thì database từ chối, báo "Ngày nhận đã qua". Ngày nhận là hôm nay vẫn gửi được, vì khách hay đặt phòng trong ngày. Ghi vào YC9.1 r3, thêm YC9.1-NT11.

### YC9-H2 · da-tra-loi
Có đêm chủ nhà chưa đặt giá thì sale gửi yêu cầu được không, giá ghi gì?
Gắn ở: YC9.1.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không gửi được. Giá chốt lúc gửi do database tính, đêm chưa có giá thì không có giá để chốt. Database từ chối, app báo "Căn chưa có giá cho đêm 11/10. Nhắn chủ nhà để hỏi giá." Ghi vào YC9.1 r3, thêm YC9.1-NT12.

### YC9-H3 · da-tra-loi
Sale bị ngừng còn đọc được yêu cầu cũ của mình với chủ nhà đó không?
Gắn ở: YC9.4.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Có. Yêu cầu là của chính sale, nên sale bị ngừng vẫn đọc được yêu cầu cũ của mình (căn, ngày, trạng thái, giá đã chốt lúc gửi), giống phần riêng của sale trong đặt phòng (QD11). Sale không mở được chi tiết căn nữa (HV5) và không thấy lịch mới. Ghi vào YC9.4 r3, thêm YC9.4-NT7.

### YC9-H4 · da-tra-loi
Chấp nhận khi sale đã bị ngừng hay đã bỏ nguồn sau lúc gửi?
Gắn ở: YC9.2.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không chấp nhận được. Chủ nhà đã ngừng sale hay sale đã bỏ nguồn thì hai bên không còn làm việc với nhau (QT6.2); database từ chối lệnh chấp nhận, app báo "Sale này không còn kết nối với bạn, không nhận được đặt phòng." Chủ nhà vẫn từ chối được; không từ chối thì yêu cầu hết hạn như thường. Ghi vào YC9.2 r3, thêm YC9.2-NT9.

### YC9-H5 · da-tra-loi
Chủ nhà chấp nhận yêu cầu khi ngày nhận đã qua thì sao?
Gắn ở: YC9.2.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Yêu cầu chờ mà ngày nhận đã qua (trước hôm nay) thì coi như Hết hạn, giống quá 14 ngày: việc chạy định kỳ đổi trạng thái và báo sale một lần, chủ nhà không chấp nhận được nữa. S3-09 ghi "Yêu cầu đã hết hạn vì đã qua ngày nhận phòng 10/10." Ngày nhận là hôm nay vẫn chấp nhận được. Ghi vào YC9.2, YC9.4 r3, thêm YC9.2-NT10.

### YC9-H6 · da-tra-loi
Thông báo cho chủ nhà khi sale hủy yêu cầu, và thông báo yêu cầu cũ chủ nhà đã nhận còn giữ không?
Gắn ở: YC12, YC9.4.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Sale hủy thì chủ nhà không có thông báo mới, vì yêu cầu chưa chiếm đêm nào và chủ nhà không phải làm gì. Thông báo "yêu cầu mới" cũ vẫn giữ trong danh sách; chạm vào thì CN9 chỉ ghi "Sale đã hủy yêu cầu này.", không còn ngày, giá, lời nhắn. Ghi vào YC9.1 r3, thêm YC9.1-NT13.

### YC9-H7 · da-tra-loi
Tiêu đề màn S3-02 ("Đặt phòng" trùng chữ nút của chủ nhà)?
Gắn ở: YC9.1, YC9.4.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Tiêu đề S3-02 là "Gửi yêu cầu đặt phòng", để không trùng nút "Đặt phòng" của chủ nhà. Ghi vào YC9 r3 mục Màn hình.

### YC9-H8 · da-tra-loi
Chủ nhà chưa cho số thì hai nút "Nhắn chủ nhà qua Zalo", "Gọi chủ nhà" làm gì?
Gắn ở: YC9.1.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Từ QD22 mọi hồ sơ có số từ lúc đăng ký, nên hai nút luôn có số khi chủ nhà còn tài khoản: "Nhắn chủ nhà qua Zalo" mở https://zalo.me/<số>, "Gọi chủ nhà" mở tel:<số> (pwa.md P5). Chủ nhà đã xóa tài khoản (số đã xóa, QD13) thì ẩn hai nút. Ghi vào YC9.1 r3.

### YC9-H9 · da-tra-loi
"Đã bán 12 đặt phòng của bạn" ở CN9 đếm những đặt phòng nào?
Gắn ở: YC9, YC9.4.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Bản 1 không làm dòng "đã bán N đặt phòng của bạn" ở CN9. Ghi vào YC9 r3 mục Phạm vi.

### YC9-H10 · da-tra-loi
CN9 có ba chip lý do "Đã có khách đặt", "Đang sửa phòng", "Lý do khác" (Tùng duyệt 02/11/2026, bản Zalo). Còn mở: chọn "Lý do khác" có ô nhập chữ không, và có bắt buộc chọn lý do không?
Gắn ở: YC9.2. Tới khi có câu trả lời: chỉ có ba chip, lý do không bắt buộc.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Chỉ ba chip, không bắt buộc chọn, "Lý do khác" không có ô nhập chữ. Không chọn lý do thì sale thấy "Lý do: Chị Hoa không nhận đặt phòng." Chọn "Lý do khác" thì sale thấy "Lý do: Chị Hoa không nhận đặt phòng · Lý do khác." Ít bước cho chủ nhà lớn tuổi; sale cần biết thêm thì nhắn Zalo. Ghi vào YC9.2 r3, thêm YC9.2-NT11.

### YC9-H11 · da-tra-loi
Yêu cầu của sale dài tối đa bao nhiêu đêm?
Gắn ở: YC9.1.
Trả lời (Tùng chốt, 29/12/2026: "đồng ý hết nhưng câu 3 và 7 cần xem lại", rồi "câu 7 chia đều như đề xuất"): 365 đêm như đặt phòng. Ghi vào YC9 r4.

## YC10

### YC10-H1 · da-tra-loi
Sale bỏ dòng của chủ nhà đã ngừng mình được không?
Gắn ở: YC10.2.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Được. Dòng chủ nhà đã ngừng cho sale xem hiện nhãn "đã ngừng cho bạn xem lịch", không căn, không giá, và có nút "Bỏ khỏi danh sách" như dòng chủ nhà đã xóa tài khoản (S6-08). Giữ dòng đó mãi chỉ làm rối danh sách. Ghi vào YC10.2 r4, thêm YC10.2-NT6.

### YC10-H2 · da-tra-loi
Dòng chủ nhà ở Nguồn phòng ghi "Cập nhật … trước" tính theo mốc nào (lần đổi lịch hay giá gần nhất của bất kỳ căn nào của chủ nhà đó)?
Gắn ở: YC10.1, YC10.4.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Mốc là lần đổi lịch hay giá gần nhất của bất kỳ căn nào chủ nhà đó chia sẻ cho sale này (lấy lúc đổi mới nhất). Sale cần biết những gì mình đang thấy mới tới đâu; căn chủ nhà không chia sẻ thì sale không thấy, nên không tính. Ghi vào YC10.1 r4.

### YC10-H3 · da-tra-loi
Mã căn tự nhập trùng thì trùng với căn nào (căn tự nhập khác của chính sale, hay mọi căn của sale)?
Gắn ở: YC10.3.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Trùng khi cùng tòa và cùng mã căn với một căn tự nhập khác của chính sale đó (không phân biệt hoa thường, bỏ khoảng trắng hai đầu); căn không có tòa thì so mã giữa các căn tự nhập không có tòa. Không so với căn của chủ nhà hay căn tự nhập của sale khác (QT1.3-VD2: Lan có Villa Tuần Châu riêng). Mã "1509" ở hai tòa khác nhau là chuyện thường. Ghi vào YC10.3 r4, thêm YC10.3-NT10.

### YC10-H4 · da-tra-loi
Chủ căn tự nhập sau này dùng app thì căn tự nhập và đặt phòng cũ làm gì: ghép, giữ riêng hay xóa?
Gắn ở: YC10.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Bản 1 không ghép. Căn tự nhập và đặt phòng sale đã ghi giữ nguyên, riêng của sale; khi đã kết nối chủ căn thật, sale tự xóa căn tự nhập nếu muốn. Ghép đòi biết hai căn là một, dễ ghép nhầm và làm sai thống kê. Ghi vào YC10 r4 mục Phạm vi.

### YC10-H5 · da-tra-loi
Sale đã bấm "Bỏ khỏi danh sách" dòng chủ nhà đã xóa tài khoản; sau đó chủ nhà nhập lại số thì kết nối có nối lại không?
Gắn ở: YC10.1.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không tự nối lại. Bấm "Bỏ khỏi danh sách" là sale tự bỏ, như bỏ nguồn; muốn xem lại thì xin link mới (YC6.4). Ghi vào YC10.1 r4, thêm YC10.1-NT11.

### YC10-H6 · da-tra-loi
Màn chi tiết chủ nhà (S6-04) khi sale không còn quyền xem chủ nhà đó trông thế nào?
Gắn ở: YC10.2.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Theo HV5: màn ghi "Bạn không còn xem được mục này" kèm lý do (chủ nhà đã ngừng cho bạn xem lịch, hay chủ nhà đã xóa tài khoản) và nút về tab Căn; database không trả chi tiết kết nối, căn, giá. Ghi vào YC10.2 r4, thêm YC10.2-NT7.

### YC10-H7 · da-tra-loi
Sửa thông tin căn tự nhập và sửa booking đã ghi chưa có màn. Xóa booking sale đã ghi cũng chưa có màn.
Gắn ở: YC10, YC10.3.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Sửa căn tự nhập dùng lại S6-02 điền sẵn, nút "Lưu thay đổi" (giả định GD23, giữ). Chạm một đặt phòng ở "ĐẶT PHÒNG BẠN ĐÃ GHI" mở S6-05 điền sẵn ngày và tiền, nút "Lưu thay đổi"; có nút "Xóa đặt phòng", bấm một lần đổi thành "Xác nhận xóa đặt phòng?", bấm lần nữa thì xóa và về S6-03. Đây là dữ liệu riêng của sale, không có bên kia phải đồng ý (khác QD12). Ghi vào YC10.4 r4, thêm YC10.4-NT8, NT9.

### YC10-H8 · da-tra-loi
Sale đã bỏ nguồn của một chủ nhà: có còn xem lại đặt phòng cũ với chủ nhà đó không, và yêu cầu đặt phòng đang chờ giữa hai bên xử lý thế nào?
Gắn ở: YC10.2.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Đặt phòng đã chốt với chủ nhà đó vẫn ở danh sách đặt phòng của sale, như khi chủ nhà xóa tài khoản (YC10.1 bước 10). Yêu cầu đang chờ giữa hai bên chuyển Đã hủy ngay lúc bỏ nguồn, vì sale đã tự bỏ thì không còn đặt qua chủ nhà đó; chủ nhà không có thông báo mới (giống YC9-H6). Ghi vào YC10.2 r4, thêm YC10.2-NT8.

### YC10-H9 · da-tra-loi
Căn tự nhập có giá chủ ngày thường mà không có giá cuối tuần thì đêm cuối tuần lấy giá nào?
Gắn ở: YC10.4.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Lấy giá ngày thường. Giá cuối tuần không bắt buộc, nên để trống nghĩa là chú căn lấy một giá cho mọi đêm (DLM: Villa Tuần Châu "1.400.000đ mỗi đêm"). Để trống ô tiền ở đêm cuối tuần sẽ bắt sale gõ lại một số đã lưu. Ghi vào YC10 r5, thêm YC10.4-NT10.

### YC10-H10 · da-tra-loi
Sale xóa căn tự nhập thì số các tháng cũ có giữ không?
Gắn ở: YC10.3.
Trả lời (Tùng chốt, 29/12/2026: "đồng ý hết nhưng câu 3 và 7 cần xem lại", rồi "câu 7 chia đều như đề xuất"): Giữ số cũ, chỉ ẩn căn. Đặt phòng chưa tới ngày nhận vẫn xóa (Claude chọn cách hiểu này). Ghi vào YC10 r6.

## YC11

### YC11-H1 · da-tra-loi
Sale có căn của tôi (QD5) xem thống kê căn đó ở đâu, và đặt phòng ở căn đó có tính vào thống kê sale không?
Gắn ở: YC11.1, YC11.2.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Bản 1 không có thống kê riêng cho căn của tôi, và đặt phòng ở căn của tôi không tính vào thống kê sale. Thống kê sale đo việc bán qua chủ nhà (doanh số, tiền chênh giữa giá bán và giá chủ); đặt phòng ở căn của mình không có giá chủ nên không có tiền chênh, cộng vào sẽ làm sai số. Cần thì làm ở bản sau. Ghi vào YC11 r2, thêm YC11.2-NT11.

### YC11-H2 · da-tra-loi
Đặt phòng vắt qua hai tháng chia giá bán cho các đêm thế nào?
Gắn ở: YC11.2.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Mỗi đêm lấy phần giá bán theo tỉ lệ tiền đêm đó trong tiền phòng (giá chủ từng đêm), làm tròn xuống tới đồng, phần dư dồn vào đêm cuối. Tiền phòng bằng 0 thì chia đều theo số đêm. Tiền chênh của một tháng là phần giá bán của các đêm trong tháng trừ giá chủ các đêm đó. Như vậy cộng hai tháng luôn ra đúng tổng giá bán, không tính trùng. Ghi vào YC11 r2, thêm YC11.2-NT9.
Đổi lại (Tùng chốt, 29/12/2026: "câu 7 chia đều như đề xuất"): tiền chênh chia đều theo đêm. Ghi vào YC11 r6, QT3 r2.

### YC11-H3 · da-tra-loi
Đặt phòng sale tự ghi cho căn tự nhập có trong danh sách không?
Gắn ở: YC11.3.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không có. Danh sách S7-03 là để theo dõi việc với chủ nhà dùng app (yêu cầu, đặt phòng chủ nhà chốt hay ghi giúp). Đặt phòng tự ghi đã xem ở S6-03 của từng căn tự nhập, và vẫn tính vào số liệu ở S7 theo quy tắc Đặt phòng của sale. Ghi vào YC11 r2, thêm YC11.3-NT8.

### YC11-H5 · da-tra-loi
S7 mở danh sách S7-03 bằng cách nào; chạm dòng chờ chủ ở S7 mở S7-03 (hình) hay S3-03 (story cũ); chạm dòng yêu cầu ở S7-03 mở đâu?
Gắn ở: YC11.2, YC11.3.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Thẻ "CHỜ CHỦ NHÀ CHẤP NHẬN" ở S7 có dòng cuối "Xem tất cả đặt phòng và yêu cầu" mở S7-03; nếu không có yêu cầu chờ thì dòng đó vẫn hiện dưới thẻ. Chạm một dòng chờ chủ ở S7 mở S3-03 của yêu cầu đó (như story cũ, màn trạng thái của YC9). Chạm dòng yêu cầu ở S7-03 mở màn kết quả theo trạng thái: chờ S3-03, bị từ chối S3-05, hết hạn S3-09, đã hủy S3-03 ở trạng thái đã hủy. Quay lại về chỗ vừa mở. Ghi vào YC11 r2, thêm YC11.3-NT9.

### YC11-H6 · da-tra-loi
Số booking trong thống kê tháng đếm theo tháng của ngày nhận, hay đếm ở mọi tháng có đêm của booking?
Chặn: Màn thống kê. Đang tạm làm: Chưa làm thống kê. Hỏi ngày 18/11/2026.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Đếm theo tháng của ngày nhận phòng. Mỗi đặt phòng chỉ đếm một lần, nên cộng số đặt phòng các tháng không bị trùng; doanh số và tiền chênh vẫn cộng theo đêm. Ghi vào YC11 r2, thêm YC11.2-NT10.

### YC11-H7 · da-tra-loi
Giữa tháng thêm hay xóa căn thì mẫu số công suất tính thế nào?
Gắn ở: YC11, YC3.6.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Mẫu số là tổng, trên mọi căn, số đêm của tháng mà căn đã có và chưa ẩn: đêm từ ngày tạo căn (giờ Việt Nam), tới trước ngày ẩn hay xóa. Đêm có khách của căn đã ẩn vẫn tính ở tử số. Căn thêm ngày 16/10 góp 16 đêm tháng 10, không phải 31. Như vậy công suất không bị kéo xuống vì đêm căn chưa tồn tại. Ghi vào YC11 r2, thêm YC11.1-NT12.

### YC11-H8 · da-tra-loi
Thống kê của sale có chọn tháng khác không?
Gắn ở: YC11.2.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Bản 1 chỉ tháng hiện tại, theo hình S7 (chỉ có nhãn tháng, không có nút chọn). Lệnh đọc số liệu ở database vẫn nhận tháng như của chủ nhà, để bản sau thêm nút không phải đổi database. Ghi vào YC11 r2.

### YC11-H9 · da-tra-loi
"Chưa thu tiền" gồm chỉ đặt phòng chưa cọc, hay cả phần còn thu của đặt phòng đã cọc?
Gắn ở: YC11.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Chỉ đặt phòng "Chưa cọc", như quy tắc gốc, DLM.5 và hình CN8 (3.700.000đ). Sửa lại ngày 20/11/2026: lần chốt đầu (gồm cả phần còn lại của đặt phòng đã cọc) làm số tháng 10 thành 4.900.000đ vì B1 đã cọc, trái DLM.5, canvas và YC11.1-NT9. Phần còn thu của đặt phòng đã cọc xem ở chi tiết đặt phòng (YC5.5). Ghi vào YC11 r3, sửa YC11.1-NT13.

### YC11-H10 · da-tra-loi
"Chưa thu tiền" có gồm phần còn thu của đặt phòng đã cọc không (hỏi lại, thay YC11-H9 do Claude tự chốt)?
Gắn ở: YC11.
Trả lời (Tùng chốt, 29/12/2026: "tôi đồng ý 5 đề xuất của phần này" rồi "ok theo ý vừa trao đổi để sửa vào 5 đề xuất kia"): Có. Tính theo tiền phòng lúc khách đặt, vào tháng nhận phòng; tháng 10 của bộ số mẫu là 4.900.000đ. Canvas CN8 còn ghi 3.700.000đ, sửa sau. Ghi vào YC11 r5.

### YC5-H20 · da-tra-loi
Đặt phòng đã thu đủ mà tiền phòng đổi thì ghi thế nào?
Gắn ở: YC5.5, QT6.1.
Trả lời (Tùng chốt, 29/12/2026: "nếu giá phòng lúc tôi đặt và cọc là 1000000, thì khi tôi đến ở giá phòng có thay đổi theo thời điểm thì đấy là việc của homestay, chứ tôi chỉ biết thuê phòng 1 triệu thôi chứ", rồi "ok theo ý vừa trao đổi để sửa vào 5 đề xuất kia"): Giá lúc khách đặt được giữ, đổi bảng giá không đổi đơn cũ. Chỉ khi chủ nhà tự sửa tiền của chính đơn đã thu đủ thì ghi còn thu hoặc khách trả thừa. Tiền phòng mới thấp hơn cọc thì chặn hoàn tác. Ghi vào YC5 r8, QT6 r2.

### YC11-H11 · da-tra-loi
Ghi bù đơn trước ngày thêm căn thì công suất tính thế nào?
Gắn ở: YC11.1.
Trả lời (Tùng chốt, 29/12/2026: "đồng ý hết nhưng câu 3 và 7 cần xem lại", rồi "câu 7 chia đều như đề xuất"): Tính căn có từ đêm có khách đầu tiên. Ghi vào YC11 r6.

## YC12

### YC12-H2 · da-tra-loi
Báo chủ nhà khi sale gửi link xin xem lịch thế nào, khi link đi ngoài app và database chưa biết gì cho tới khi chủ nhà mở link? Công tắc "Sale xin xem lịch" ở P3 làm gì?
Gắn ở: YC12, YC12.4.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết, QD25, giả định GD32): Bản 1 không báo chủ nhà khi sale gửi link, vì database chưa biết gì trước khi chủ nhà mở link. Công tắc "Sale xin xem lịch" vẫn hiện ở P3 theo hình và lưu được, nhưng chưa có nguồn sinh thông báo loại đó; có nguồn thì công tắc chặn ghi đã sẵn (trigger thong_bao_cong_tac). Chờ Tùng duyệt lại.

### YC12-H3 · da-tra-loi
Đặt phòng tạo khi đã còn dưới 3 ngày tới ngày nhận thì có nhắc không?
Gắn ở: YC12.3.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết, QD25, giả định GD34): Có, nhắc một lần ở lần chạy kế tiếp, miễn còn chưa qua ngày nhận. Lý do: mục đích của nhắc là chủ nhà không quên đòi cọc trước khi khách tới; đặt phòng tạo muộn càng cần nhắc, và nếu không nhắc thì loại đặt phòng này không bao giờ được nhắc. Mỗi đặt phòng vẫn chỉ một lần. Chờ Tùng duyệt lại.

### YC12-H4 · mo
Tắt một loại thì thông báo loại đó đã ghi trước còn ở P13 không?
Gắn ở: YC12.4. Tới khi có câu trả lời: còn (giả định GD29).

## YC13

### YC13-H1 · da-tra-loi
Trang quản trị hiện gì khi đang tải, mất mạng, không có quyền?
Gắn ở: YC13.
Trả lời (Claude tự chốt, chờ Tùng duyệt lại, 21/11/2026, chế độ tự chạy QD25: "Toàn quyền quyết: việc gì suy luận được từ khung tài liệu hiện có thì tự nghiên cứu, tự quyết"): Theo HV chung như mọi màn của app: đang tải HV1, mất mạng HV2. Đăng nhập được mà email không còn trong danh sách quản trị viên thì trang hiện "Email này không có quyền quản trị" với nút "Đăng xuất", không hiện dữ liệu (YC13.1 bước 6).

### YC13-H2 · da-tra-loi
Hai dải ngày lễ cùng năm chồng ngày được không?
Gắn ở: YC13.2.
Trả lời (Claude tự chốt, chờ Tùng duyệt lại, 21/11/2026, chế độ tự chạy QD25: "Toàn quyền quyết: việc gì suy luận được từ khung tài liệu hiện có thì tự nghiên cứu, tự quyết"): Không. Hai dải cùng năm không được chồng ngày, database chặn; câu báo "Dải này trùng ngày với <tên dịp>". Lý do: "Chọn nhanh ngày lễ" (YC4.3) đặt giá dịp theo dải, mà giá dịp của một căn không được chồng ngày (gia_dip_khong_chong), nên hai dải chồng nhau sẽ không dùng được cùng lúc.

### YC13-H3 · da-tra-loi
Sửa hoặc xóa một dải sau khi chủ nhà đã đặt giá theo dải đó: giá chủ nhà đã lưu giữ theo dải cũ hay đổi theo dải mới, có báo chủ nhà không.
Gắn ở: YC13.2. Tới khi có câu trả lời: giá dịp của chủ nhà không đổi.
Trả lời (Claude tự chốt, chờ Tùng duyệt lại, 21/11/2026, chế độ tự chạy QD25: "Toàn quyền quyết: việc gì suy luận được từ khung tài liệu hiện có thì tự nghiên cứu, tự quyết"): Giá dịp chủ nhà đã lưu giữ nguyên ngày cũ, không báo chủ nhà. Giá dịp là bản riêng của từng căn, chỉ lấy ngày từ dải lúc chủ nhà chọn; sửa hay xóa dải chỉ đổi "Chọn nhanh ngày lễ" từ lúc đó.

### YC13-H4 · da-tra-loi
Giới hạn "một dải tối đa 10 ngày" (quy tắc Dải ngày lễ do Home247 đặt) có áp cho dải người quản trị nhập không, hay chỉ cho dải chủ nhà sửa.
Gắn ở: YC13.2.
Trả lời (Claude tự chốt, chờ Tùng duyệt lại, 21/11/2026, chế độ tự chạy QD25: "Toàn quyền quyết: việc gì suy luận được từ khung tài liệu hiện có thì tự nghiên cứu, tự quyết"): Có. Dải quản trị viên nhập tối đa 10 ngày, giống dải giá dịp (YC4.3), vì chủ nhà dùng dải này để đặt giá dịp; dải dài hơn sẽ không lưu được thành giá dịp. Câu báo "Một dải tối đa 10 ngày".

### YC13-H5 · da-tra-loi
Hai người thêm cùng một tòa với tên khác nhau ("ICON 40", "Icon40"): người quản trị gộp hay xóa thế nào, căn đang gắn tòa bị xóa thì sao. Người dùng thêm thoải mái nên chuyện này sẽ xảy ra.
Gắn ở: YC13.3.
Trả lời (Claude tự chốt, chờ Tùng duyệt lại, 21/11/2026, chế độ tự chạy QD25: "Toàn quyền quyết: việc gì suy luận được từ khung tài liệu hiện có thì tự nghiên cứu, tự quyết"): Quản trị viên chọn tòa giữ lại và tòa gộp vào. Trong một lệnh: mọi căn của tòa gộp vào chuyển sang tòa giữ lại, rồi tòa gộp vào bị xóa. Tòa giữ lại giữ tên, khu vực và cờ của nó. Không gộp một tòa vào chính nó. Bấm hai lần (HV chung). Không có lệnh xóa tòa riêng ở bản này, vì xóa tòa đang có căn sẽ làm căn mất tòa; tòa trùng thì gộp.

### YC13-H6 · da-tra-loi
Người đồng quản trị bị gỡ khi đang đăng nhập thì phiên đó còn dùng được không?
Gắn ở: YC13.1.
Trả lời (Claude tự chốt, chờ Tùng duyệt lại, 21/11/2026, chế độ tự chạy QD25: "Toàn quyền quyết: việc gì suy luận được từ khung tài liệu hiện có thì tự nghiên cứu, tự quyết"): Không. Quyền quản trị kiểm ở mỗi lệnh; người vừa bị gỡ bấm gì tiếp theo cũng bị từ chối, trang chuyển sang "Email này không có quyền quản trị".

### YC13-H7 · da-tra-loi
Người quản trị có sửa được tên, khu vực của tòa do người dùng thêm không (ví dụ sửa lỗi chính tả).
Gắn ở: YC13.3.
Trả lời (Claude tự chốt, chờ Tùng duyệt lại, 21/11/2026, chế độ tự chạy QD25: "Toàn quyền quyết: việc gì suy luận được từ khung tài liệu hiện có thì tự nghiên cứu, tự quyết"): Được. Quản trị viên sửa tên, khu vực của mọi tòa, kể cả tòa người dùng thêm; cờ "người dùng thêm" giữ nguyên. Tên mới không được trùng tòa khác (không phân biệt hoa thường), trùng thì báo "Đã có tòa tên này, hãy gộp".

## YC14

### YC14-H1 · da-tra-loi
Mâu thuẫn chặn cả YC: PQ15.SALE (tiền chênh, doanh số chỉ của mình) và PQ10.SALE (không thấy yêu cầu của sale khác) trái với quy tắc Trưởng nhóm thấy đặt phòng và tiền chênh, Thấy ai đang chờ chủ?
Gắn ở: YC14, YC14.1.
Trả lời (Tùng, 31/12/2026, QD30): Trưởng nhóm thấy số đặt phòng và tiền chênh của từng thành viên ở căn chung, cả nhóm thấy ai đang chờ chủ nhà. "Số đơn và tiền chênh".

### YC14-H2 · da-tra-loi
Chia sẻ nguồn phòng cho nhóm có bỏ qua việc chủ nhà đồng ý từng sale (QD8) không?
Gắn ở: YC14.
Trả lời (Tùng, 31/12/2026, QD30): Không bỏ qua. Chủ nhà phải đồng ý trước, một lần cho cả nhóm, tắt được bất cứ lúc nào. "Chủ nhà đồng ý trước".

### YC14-H3 · da-tra-loi
Căn tự nhập có chia cho nhóm được không (S8-01 liệt kê "Chú Bình · tự nhập"), khi quy tắc là căn tự nhập chỉ sale đó thấy?
Gắn ở: YC14.
Trả lời (Claude tự chốt, đã báo Tùng 31/12/2026): Không. Căn tự nhập chỉ sale đó thấy (PQ14.SALE).

### YC14-H4 · da-tra-loi
Một sale ở nhiều nhóm được không. Chưa thiết kế. Phương án: một nhóm một sale để đơn giản; hoặc nhiều nhóm nhưng nguồn chung nào cũng cộng vào Nguồn phòng.
Gắn ở: YC14.
Trả lời (Claude tự chốt, đã báo Tùng 31/12/2026): Mỗi sale một nhóm. Muốn sang nhóm khác thì rời nhóm cũ trước.

### YC14-H5 · da-tra-loi
Chưa có màn: giải tán nhóm, đổi trưởng nhóm, trưởng nhóm rời nhóm, đổi tên nhóm, thêm hoặc bớt nguồn chung sau khi tạo, link hết hạn hoặc nhóm đầy, số thành viên tối đa.
Gắn ở: YC14.
Trả lời (Claude tự chốt, đã báo Tùng 31/12/2026): Trưởng nhóm đổi tên, thêm bớt nguồn chung, đổi link, giải tán được ở "Sửa nhóm". Trưởng nhóm không rời nhóm, chưa có đổi trưởng nhóm. Link dùng được 21 ngày như QD8. Nhóm tối đa 20 người.

### YC14-H6 · da-tra-loi
Cộng tác viên: canvas không có vai trò này. Phương án: coi cộng tác viên là thành viên nhóm; hoặc là vai trò riêng (không có quyền xem giá, chỉ gửi khách) cần đặc tả thêm; hoặc bỏ khỏi tên nhóm YC14.
Gắn ở: YC14.
Trả lời (Claude tự chốt, đã báo Tùng 31/12/2026): Chưa làm vai cộng tác viên. Ai vào nhóm cũng là thành viên.

### YC14-H7 · da-tra-loi
Tạo nhóm khi sale chưa có nguồn phòng nào. S8-01 không nói. Phương án: cho tạo nhóm trống; hoặc báo cần có ít nhất một nguồn.
Gắn ở: YC14.1.
Trả lời (Claude tự chốt, đã báo Tùng 31/12/2026): Tạo được nhóm trống, thêm nguồn sau ở "Sửa nhóm".

### YC14-H8 · da-tra-loi
Xóa khỏi nhóm (S8-04) và Rời nhóm (S8-05) chưa vẽ bước xác nhận lần hai, trong khi quy tắc chung là bấm hai lần.
Gắn ở: YC14.2.
Trả lời (Claude tự chốt, đã báo Tùng 31/12/2026): Xóa khỏi nhóm, rời nhóm, giải tán, đổi link, tắt chia sẻ đều hỏi lại một lần rồi mới làm.

## YC15

### YC15-H1 · da-tra-loi
Điều khoản và Chính sách quyền riêng tư: có link ở A1 nhưng chưa có màn nội dung.
Gắn ở: YC15.
Trả lời: Claude tự chốt, chờ Tùng duyệt lại, 10/12/2026: hai trang /dieu-khoan và /chinh-sach-rieng-tu đã có từ EN7 (21/11/2026, src/man/TrangPhapLy.tsx), link ở A1 mở đúng trang. Chữ do Claude soạn theo QD11, QD13, YC1-H7; Tùng duyệt chữ ở work/cho-tung.md (dòng 21/11). YC15.3-NT2 chỉ tính xong khi Tùng duyệt.

## QT2

### QT2-H1 · da-tra-loi
Đặt phòng đã hủy (xóa) có còn chiếm đêm không, hay QT2.1 chỉ tính đặt phòng chưa hủy?
Gắn ở: QT.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không chiếm. Chỉ đặt phòng chưa hủy chiếm đêm, khớp YC2.1 bước 1 ("đặt phòng chưa hủy"), QD12 và ràng buộc chặn trùng booking_khong_trung (bỏ qua trang_thai da_huy). Ghi vào QT2 r2.

## QT5

### QT5-H1 · da-tra-loi
Viết số tiền rút gọn ("900k", "1,1tr", "1,15tr") làm tròn thế nào khi số không chẵn? Ví dụ 950.500đ ghi "950k" hay "951k"; 1.125.000đ ghi "1,12tr", "1,13tr" hay "1,125tr"; 999.999đ ghi "999k" hay "1tr"; 1.000.000đ ghi "1tr" hay "1,0tr".
Gắn ở: glossary.md mục Viết số tiền (QT5.2). Chặn: hàm viết rút gọn dùng chung, cần cho YC2.5, YC4.1, YC4.2, YC7.1. EN1 chỉ làm cách viết đầy đủ. Hỏi ngày 18/11/2026.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Chỉ để hiển thị. Dưới một triệu làm tròn tới nghìn gần nhất, ghi "k"; từ một triệu làm tròn tới chục nghìn, tối đa hai chữ số sau dấu phẩy, bỏ số 0 thừa. 950.500đ "951k", 999.999đ "1tr", 1.000.000đ "1tr", 1.125.000đ "1,13tr". Ghi vào glossary.md r2.

## HV1

### HV1-H1 · mo
Chờ database bao lâu thì coi là lỗi và chuyển sang HV2 bước 5?
Gắn ở: HV1.

## HV3

### HV3-H1 · da-tra-loi
Nháp đặt phòng được chứa tên, số khách (QD11), xóa khi lưu xong hay hủy. Nháp giữ bao lâu?
Gắn ở: HV3.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): 7 ngày kể từ lần sửa cuối, quá hạn thì bỏ. Đủ dài cho người bị ngắt giữa chừng quay lại, không giữ tên, số khách quá lâu trên máy. Ghi vào HV3 r4.

## PQ1

### PQ1-H1 · mo
Quản trị viên có sửa hồ sơ người dùng được không?
Gắn ở: PQ1.

## PQ2

### PQ2-H1 · da-tra-loi
Sale bị ngừng còn thấy số điện thoại của chủ nhà không?
Gắn ở: PQ2.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không. Chủ nhà ngừng cho xem là rút quyền, nên database không trả số chủ nhà cho sale đó nữa (YC10-H6, YC10.2-NT7). Đặt phòng cũ vẫn xem được theo PQ7, nhưng không kèm số chủ nhà. Ghi vào PQ r4.

## PQ6

### PQ6-H1 · mo
Sale có thấy ngày tính giá cuối tuần của chủ nhà không?
Gắn ở: PQ6.

## PQ7

### PQ7-H1 · mo
Sale bị ngừng còn xin hủy đặt phòng cũ với chủ nhà đó được không?
Gắn ở: PQ7.

## PQ8

### PQ8-H1 · mo
Sale thấy nhãn "Đã thanh toán", "còn thu" của đặt phòng của mình không, hay chỉ đã cọc hay chưa?
Gắn ở: PQ8.

## PQ10

### PQ10-H1 · da-tra-loi
Sale bị ngừng thì yêu cầu đang chờ của sale với chủ nhà đó xử lý thế nào?
Gắn ở: PQ10.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Theo YC9-H4 và YC9-H3: yêu cầu giữ nguyên trạng thái Chờ chủ; chủ nhà không chấp nhận được (database từ chối), vẫn từ chối được; không ai trả lời thì hết hạn như thường. Sale vẫn đọc và hủy được yêu cầu của mình. Ghi vào PQ r3.

## PQ17

### PQ17-H1 · da-tra-loi
Sale bị ngừng: chủ nhà đó còn hiện ở Nguồn phòng của sale không?
Gắn ở: PQ17.
Trả lời (Claude tự chốt, 20/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Còn hiện, theo YC10-H1: dòng ghi "đã ngừng cho bạn xem lịch", không căn, không giá, không số, có nút "Bỏ khỏi danh sách"; không tính vào số đếm nhóm. Ghi vào PQ r4.

## PQ18

### PQ18-H1 · da-tra-loi
Link xin lịch của sale có hạn không?
Gắn ở: PQ18.
Trả lời (Claude tự chốt, 19/11/2026, theo lời Tùng giao tự quyết: "Theo tôi những phần có thể suy luận bằng logic này thì bạn cứ tự làm nhé, tự nghiên cứu, tự quyết."): Không hết hạn ở bản 1. Link xin lịch chỉ cho người mở đồng ý chia sẻ lịch của chính họ cho sale (YC6.5), không lộ dữ liệu của sale, nên hạn dùng không bảo vệ thêm gì; giữ một link cố định để sale gửi lại nhiều lần (YC6.4, mỗi sale một link). Đi cùng YC6-H2 (không thu hồi). Ghi vào PQ r2.

## PQ20

### PQ20-H1 · mo
Quản trị viên có xuất được dữ liệu của người dùng không?
Gắn ở: PQ20.

## PQ21

### PQ21-H1 · da-tra-loi
Sale có quyền gì ở trang quản trị (dải ngày lễ, tòa nhà) không?
Gắn ở: PQ21.
Trả lời (Claude tự chốt, chờ Tùng duyệt lại, 21/11/2026, chế độ tự chạy QD25: "Toàn quyền quyết: việc gì suy luận được từ khung tài liệu hiện có thì tự nghiên cứu, tự quyết"): Sale không có quyền gì ở trang quản trị: không thêm, sửa, xóa dải ngày lễ hay tòa nhà ở đó. Sale vẫn đọc được dải ngày lễ và tòa nhà như mọi người đã đăng nhập (policy đọc chung), và vẫn thêm tòa mới ở form căn tự nhập theo YC3.4, YC10.3.

## PQ23

### PQ23-H1 · mo
Quản trị viên còn xem được số điện thoại của người đã xóa tài khoản ở đâu không (ngoài bản sao lưu tự động)?
Gắn ở: PQ23.

## Bảng đổi mã (18/11/2026, QD21)

| Mã cũ | Mã mới |
|---|---|
| CH-001 | QD22 |
| CH-002 | QD23 |
| CH-003 | YC8-H5 |
| CH-004 | YC5-H18 |
| CH-005 | YC6-H10 |
| CH-006 | YC11-H6 |
| CH-007 | YC1-H6 |
| CH-008 | QD24 |
| CH-009 | YC6-H11 |
| CH-010 | YC6-H12 |
| CH-011 | YC6-H13 |
| CH-012 | YC6-H14 |
| CH-014 | PQ18-H1 |
| CH-015 | YC2-H4 |
| CH-016 | YC2-H5 |
| CH-017 | YC2-H6 |
| CH-018 | YC3-H7 |
| CH-019 | YC4-H5 |
| CH-020 | YC4-H6 |
| CH-021 | YC3-H8 |
| CH-022 | YC9-H9 |
| CH-025 | YC5-H19 |
| CH-027 | YC10-H4 |
| CH-028 | YC10-H5 |
| CH-029 | YC11-H7 |
| CH-030 | YC11-H8 |
| CH-031 | YC11-H9 |
| CH-032 | YC1-H7 |
| CH-033 | YC1-H8 |
| CH-034 | PQ23-H1 |
| CH-035 | YC13-H3 |
| CH-036 | YC13-H4 |
| CH-038 | YC13-H5 |
| CH-039 | YC13-H6 |
| CH-042 | PQ2-H1 |
| CH-043 | PQ1-H1 |
| CH-044 | PQ6-H1 |
| CH-045 | PQ20-H1 |
| CH-046 | PQ21-H1 |
| CH-047 | PQ17-H1 |
| CH-048 | PQ7-H1 |
| CH-049 | PQ8-H1 |
| CH-050 | PQ10-H1 |
| CH-056 | YC15-H1 |
| CH-057 | YC6-H15 |
| CH-059 | YC7-H8 |
| CH-067 | YC9-H10 |
| CH-070 | YC8-H6 |
| CH-071 | YC7-H9 |
| CH-072 | YC8-H7 |
| CH-074 | YC10-H6 |
| CH-076 | YC10-H7 |
| CH-081 | YC14-H2 |
| CH-082 | YC14-H3 |
| CH-083 | YC14-H4 |
| CH-084 | YC14-H5 |
| CH-085 | YC14-H6 |
| CH-086 | YC14-H7 |
| CH-087 | YC14-H8 |
| CH-088 | YC1-H9 |
| CH-090 | YC1-H10 |
| CH-091 | YC1-H11 |
| CH-095 | YC13-H7 |
| CH-096 | YC6-H16 |
| CH-098 | YC10-H8 |
| HV-H1 | HV1-H1 |
| HV-H3 | HV3-H1 |
| LC-H1 | QT2-H1 |

## Đã trả lời trước khi dựng lại (bản PWA cũ)

- CH-023 · 04/11/2026 (bản Zalo) · Tùng chốt điểm 2 trong 13 điểm ngày 04/11/2026: lưu sửa hoặc xóa đặt phòng xong thì quay về màn đã mở chức năng đó. Đã áp dụng ở: YC5 (bước 26, 31, YC5.6-NT7).
- CH-066 · trước 18/11/2026 (bản Zalo) · Tùng 03/11: "tạo ra một thư mục lưu ảnh trên production. Sau này production sẽ chạy ở server Việt nam." Ở PR #88 bản Zalo Tùng trả lời bốn câu về ảnh: "Đồng ý hết, ko cần Đức xem" (giữ HEIC, ngưỡng 40 triệu điểm ảnh, ảnh tạm không gắn quá 24 giờ thì xóa). Bản PWA: ảnh ở Storage của Supabase (nơi đặt: QD23); nhận JPEG, PNG, HEIC tới 15 MB, thu về JPEG cạnh dài 1600 px. Đã áp dụng ở: YC3.
- CH-062 · trước 18/11/2026 (bản Zalo) · Đã trả lời bởi du-lieu-mau.md (DLM.3): sau khi áp dụng, Tháng 11 và Tháng 12 ghi "800k–1,1tr"; "Giá 7 tháng" là T6 đến T12. Sửa canvas CN6-04, CN6-08. `[r4 · sửa]` Câu hỏi cũ: Toast "Đã áp dụng giá cho Tháng 11 – 12" (CN6-04, CN6-08) nhưng cùng màn Tháng 11 và Tháng 12 còn ghi "Chưa đặt", và CN6-07 ghi "Giá 7 tháng". Phương án: sửa dữ liệu minh họa của CN6-04 và CN6-08; hoặc toast ghi sai. Đã áp dụng ở: docs/luat-chung/Nghiep_vu.md.
- CH-063 · trước 18/11/2026 (bản Zalo) · Đã trả lời: hai dải ngày lễ hoặc dịp đặc biệt của cùng căn không được chồng ngày, lưu thì báo lỗi (YC4.3 bước 8, quy tắc Giá dịp không chồng ngày). Dịp và giá tháng: dịp thay giá tháng (quy tắc Giá dịp thay giá tháng). Tùng 03/11: "Giá chồng ngày không thể được, lúc setting giá đã chặn rồi." `[r13 · sửa]` Câu hỏi cũ: Thứ tự ưu tiên khi ngày lễ, dịp đặc biệt và giá tháng chồng nhau, hoặc hai dịp trùng ngày. Phương án: dịp ghi sau cùng thắng; ngày Đã áp dụng ở: src/services/api.ts.
- CH-064 · trước 18/11/2026 (bản Zalo) · Đã trả lời: xóa căn là ẩn căn (YC3.6). Tùng 03/11: "thêm chức năng xoá căn, thực chất là chỉ ẩn căn đó đi khỏi màn hình. Các data khác về thống kê vẫn còn." Còn đặt phòng sắp tới hoặc yêu cầu chờ thì không xóa được, sale không còn thấy căn, mã dùng lại được, bản đầu không hiện lại: Tùng chọn theo đề xuất ("Theo đề xuất"). Màn:. `[r13 · sửa]` Câu hỏi cũ: Xóa hoặc ẩn một căn chưa có màn. Căn đang có booking thì xử lý ra sao. Đã áp dụng ở: YC3.
- CH-065 · trước 18/11/2026 (bản Zalo) · Đã trả lời: một danh sách chung, người quản trị đặt sẵn (YC13.3), người dùng thêm tòa mới không cần duyệt và tòa đó hiện cho mọi người (quy tắc Tòa nhà dùng chung). Tùng 03/11: "Danh sách toà nhà có thể seting bởi admin, ngoài ra thêm thoải mái." và chọn theo đề xuất cho phần tòa người dùng thêm. Còn mở: khu vực của tòa người dùng thêm nhập thế nào. `[r13 · sửa]` Câu hỏi cũ: Danh sách tòa nhà chung cho mọi chủ nhà hay riêng từng chủ nhà, ai duyệt Đã áp dụng ở: YC3, `work/cau-hoi.md`.
- CH-073 · trước 18/11/2026 (bản Zalo) · Đã trả lời: tạm thời không lọc, không ghi số khách; S4 bỏ "· 4 khách" (YC7.3 bước 5). Tùng 03/11: "Tạm thời chưa lọc theo số khách". `[r11 · thêm]` `[r13 · sửa]` Đã áp dụng ở: YC7, src/pages/s1-tim-man.tsx.
- CH-080 · trước 18/11/2026 (bản Zalo) · Đã trả lời (Tùng, 28/10): booking đã xóa không tính vào doanh thu, đêm có khách và chưa thu. Đã áp dụng ở: tests/kich-ban/YC11.md.
- CH-093 · trước 18/11/2026 (bản Zalo) · Đã trả lời bởi YC13.1: đăng nhập bằng mã gửi tới email. `[r6 · sửa]` Đã áp dụng ở: `docs/_lich-su/zalo/bao-mat.md`.
- CH-094 · trước 18/11/2026 (bản Zalo) · Đã trả lời bởi YC13.1: quản trị viên đầu tiên là email ghi trong `bootstrap_admins` (không ghi vào repo), thêm người đồng quản trị trên web (YC13.1). Phần cấp và gỡ còn lại ở câu 12, 13. Đã áp dụng ở: `docs/_lich-su/zalo/bao-mat.md`.
- CH-037 · 18/11/2026 · Bản 1 nạp dải ngày lễ và tòa nhà bằng seed; trang quản trị làm sau (pwa.md P11, YC13). Đã áp dụng ở: YC13, YC15.

### YC5-H21 · da-tra-loi
Hủy đặt phòng khách đã đưa tiền thì tiền đó ghi thế nào?
Gắn ở: YC5.7, YC5.8.
Trả lời (Tùng chốt, 29/12/2026: "đồng ý hết nhưng câu 3 và 7 cần xem lại"): App hỏi "đã trả lại" hay "giữ cọc", lưu vào đơn, không tính doanh thu phòng. Áp cho đặt phòng chủ nhà ghi; chủ nhà là người chọn. Ghi vào YC5 r10.

### YC5-H22 · da-tra-loi
Đặt phòng tháng đã qua có được sửa, hủy không?
Gắn ở: YC5.6, YC5.7, YC5.8.
Trả lời (Tùng chốt, 29/12/2026: "đồng ý hết nhưng câu 3 và 7 cần xem lại"): Cho sửa, báo trước và ghi ai sửa. Khách đã ở ít nhất một đêm thì chỉ rút ngắn, không hủy cả đơn. Claude hiểu thêm: cũng không dời ngày nhận ra sau, vì làm vậy rồi sẽ hủy được. Ghi vào YC5 r10.

### YC5-H23 · da-tra-loi
Chủ nhà có được tự đổi số đêm hay ngày của đặt phòng có sale không?
Gắn ở: YC5.6.
Trả lời (Tùng chốt, 29/12/2026: "nếu chủ kéo thành 4 đêm thì không được chứ chỉ, phải qua sale đã chứ", rồi "ok" với đề xuất): Không. Chủ nhà gửi xin đổi ngày, đơn cũ giữ nguyên trong lúc chờ, đêm mới giữ tạm; sale nhập giá bán mới rồi đồng ý, hoặc từ chối; quá 7 ngày hết hạn. Áp dụng kéo dài, rút ngắn, dời ngày. Sale đã xóa tài khoản thì chủ nhà sửa thẳng. Ghi vào YC5 r11.
