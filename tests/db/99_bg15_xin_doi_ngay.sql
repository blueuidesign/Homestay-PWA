-- BG15 · Chủ nhà đổi ngày đặt phòng của sale phải được sale đồng ý (YC5.6, YC5-H23). Ngày tính từ hôm nay.
select t.fixture();
select t.tao_booking('A', t.can('1509'), current_date + 10, current_date + 13, 3000000, t.id('hung'), 'chu_ghi');
select t.tao_booking('L', t.can('1509'), current_date + 30, current_date + 32, 2000000);
update public.booking set trang_thai_tien = 'da_thanh_toan', da_thu = 3000000 where id = t.b('A');
select t.dang_nhap(t.id('hoa'));
select t.loi(format($$select public.fn_sua_booking(%L, %L, %L, %L, %L, 4000000, 'da_thanh_toan')$$, t.b('A'),
                    (public.fn_chi_tiet_dat_phong(t.b('A'))).sua_luc, t.can('1509'), current_date + 10, current_date + 14),
             'Đổi ngày đặt phòng của sale phải được sale đồng ý', 'BG15 chủ không tự kéo dài đơn của sale');
select t.loi(format('select public.fn_xin_doi_ngay(%L, %L, %L, 2000000)', t.b('L'), current_date + 30, current_date + 33),
             'Đặt phòng này sửa thẳng được, không cần xin', 'BG15 khách lẻ sửa thẳng');
select public.fn_xin_doi_ngay(t.b('A'), current_date + 10, current_date + 14, 4000000);
select t.loi(format('select public.fn_tra_loi_doi_ngay(%L, true, 4500000)', t.b('A')), 'Không tìm thấy đặt phòng',
             'BG15 chủ không tự đồng ý thay sale');
select t.thoat();
select t.bang((select (ngay_tra - ngay_nhan) || ' ' || tien_phong from public.booking where id = t.b('A')), '3 3000000',
              'BG15 đang chờ thì đơn cũ giữ nguyên');
select t.loi(format('select t.tao_booking(''X'', %L, %L, %L, 900000)', t.can('1509'), current_date + 13, current_date + 14),
             'Đêm này đang giữ cho một lời xin đổi ngày', 'BG15 đêm xin thêm được giữ');
select t.bang(public.dem_dang_giu(t.can('1509'), current_date + 13)::text, 'true', 'BG15 đêm thêm đang giữ');
select t.dang_nhap(t.id('hung'));
select t.bang(public.o_lich(t.can('1509'), current_date + 13), 'kin', 'BG15 sale khác nhìn thấy kín');
select t.loi(format('select public.fn_tra_loi_doi_ngay(%L, true)', t.b('A')), 'Nhập giá bán cho khách', 'BG15 đồng ý phải nhập giá bán');
select public.fn_tra_loi_doi_ngay(t.b('A'), true, 4800000);
select t.thoat();
select t.bang((select (ngay_tra - ngay_nhan) || ' ' || tien_phong || ' ' || da_thu from public.booking where id = t.b('A')),
              '4 4000000 3000000', 'BG15 đồng ý thì đổi ngày, tiền; đã thu giữ nguyên');
select t.bang((select tien_thu_khach::text from public.booking_rieng where booking_id = t.b('A') and nguoi_id = t.id('hung')),
              '4800000', 'BG15 ghi giá bán mới của sale');
select t.bang((select count(*)::text from public.booking_dem where booking_id = t.b('A')), '4', 'BG15 đủ tiền bốn đêm');
select t.dang_nhap(t.id('hoa'));
select public.fn_xin_doi_ngay(t.b('A'), current_date + 10, current_date + 16, 6000000);
select t.thoat();
update public.doi_ngay set han_luc = now() - interval '1 second' where trang_thai = 'cho';
select t.bang(public.dem_dang_giu(t.can('1509'), current_date + 15)::text, 'false', 'BG15 quá 7 ngày thì nhả đêm');
select t.dang_nhap(t.id('hung'));
select t.bang(public.fn_doi_ngay(t.b('A')) ->> 'tinh_trang', 'het_han', 'BG15 lời xin hết hạn');
select t.loi(format('select public.fn_tra_loi_doi_ngay(%L, true, 7000000)', t.b('A')), 'Lời xin đổi ngày không còn chờ trả lời',
             'BG15 hết hạn thì không đồng ý được');
select t.thoat();
select t.dang_nhap(t.id('hoa'));
select public.fn_xin_doi_ngay(t.b('A'), current_date + 10, current_date + 12, 2000000);
select public.fn_rut_doi_ngay(t.b('A'));
select t.bang(coalesce(public.fn_doi_ngay(t.b('A')) ->> 'tinh_trang', 'khong'), 'khong', 'BG15 rút thì hết lời xin');
select t.thoat();
