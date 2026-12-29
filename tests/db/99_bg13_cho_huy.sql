-- BG13 · Đơn đang chờ hủy (YC5.8, Tùng chốt 29/12/2026): khóa sửa và thu tiền, hết hạn sau 7 ngày, bên kia xóa tài khoản.
select t.fixture();
select t.tao_booking('B1', t.can('1509'), '2027-03-10', '2027-03-12', 2200000, t.id('hung'), 'chu_ghi');
select t.tao_booking('B2', t.can('1509'), '2027-03-20', '2027-03-22', 2200000, t.id('hung'), 'chu_ghi');
update public.booking set trang_thai_tien = 'chua_coc' where id in (t.b('B1'), t.b('B2'));
select t.dang_nhap(t.id('hung'));
select public.fn_xin_huy(t.b('B1'));
select t.thoat();
select t.dang_nhap(t.id('hoa'));
select t.loi(format('select public.fn_da_thu_du(%L)', t.b('B1')),
             'Đặt phòng đang chờ trả lời xin hủy, chưa sửa hay thu tiền được.', 'BG13 đang chờ hủy thì không thu đủ được');
select t.loi(format($$select public.fn_sua_booking(%L, null, %L, '2027-03-10', '2027-03-12', 2300000, 'chua_coc')$$, t.b('B1'), t.can('1509')),
             'Đặt phòng đang chờ trả lời xin hủy, chưa sửa hay thu tiền được.', 'BG13 đang chờ hủy thì không sửa được');
select t.thoat();
update public.booking set huy_xin_luc = now() - interval '8 days' where id = t.b('B1');
select t.dang_nhap(t.id('hoa'));
select t.bang(public.fn_tinh_trang_huy(t.b('B1')) ->> 'tinh_trang', 'hieu_luc', 'BG13 quá 7 ngày thì lời xin hết hạn');
select t.loi(format('select public.fn_tra_loi_huy(%L, true)', t.b('B1')), 'Lời xin hủy đã hết hạn sau 7 ngày',
             'BG13 lời xin hết hạn thì không đồng ý được nữa');
select t.bang(public.fn_da_thu_du(t.b('B1')), 'da_thanh_toan', 'BG13 hết hạn thì thu tiền lại được');
select t.thoat();
update public.profiles set da_xoa_luc = now(), so_dien_thoai = null where id = t.id('hung');
select t.dang_nhap(t.id('hoa'));
select t.bang(public.fn_tinh_trang_huy(t.b('B2')) ->> 'huy_thang', 'true', 'BG13 sale đã xóa tài khoản thì chủ được hủy thẳng');
select public.fn_xin_huy(t.b('B2'));
select t.bang(public.fn_tinh_trang_huy(t.b('B2')) ->> 'tinh_trang', 'da_huy', 'BG13 hủy luôn, không chờ ai trả lời');
select t.thoat();
