-- BG14 · Hủy đặt phòng đã nhận tiền; đặt phòng khách đã ở (YC5.7, YC5.8, Tùng chốt 29/12/2026). Ngày tính từ hôm nay.
select t.fixture();
select t.tao_booking('L1', t.can('1509'), current_date + 30, current_date + 32, 2200000);
select t.tao_booking('C1', t.can('1509'), current_date + 40, current_date + 42, 2200000, t.id('hung'), 'chu_ghi');
select t.tao_booking('C2', t.can('1509'), current_date + 50, current_date + 52, 2200000, t.id('hung'), 'chu_ghi');
select t.tao_booking('D1', t.can('1509'), current_date - 3, current_date + 2, 5000000);
select t.tao_booking('D2', t.can('1509'), current_date - 20, current_date - 18, 2200000, t.id('hung'), 'chu_ghi');
update public.booking set trang_thai_tien = 'da_coc', tien_coc = 500000 where id in (t.b('L1'), t.b('C1'), t.b('C2'));
update public.booking set trang_thai_tien = 'chua_coc' where id in (t.b('D1'), t.b('D2'));
select t.dang_nhap(t.id('hoa'));
select t.loi(format('select public.fn_xoa_booking(%L)', t.b('L1')), 'Khách đã đưa tiền: chọn đã trả lại khách hay giữ lại',
             'BG14 đã cọc mà không chọn thì không xóa được');
select public.fn_xoa_booking(t.b('L1'), 'giu_lai');
select t.loi(format('select public.fn_xoa_booking(%L)', t.b('D1')),
             'Khách đã nhận phòng nên không hủy cả đặt phòng được. Hãy rút ngắn ngày trả.', 'BG14 đã ở thì không xóa được');
select t.loi(format($$select public.fn_sua_booking(%L, %L, %L, %L, %L, 5000000, 'chua_coc')$$, t.b('D1'),
                    (public.fn_chi_tiet_dat_phong(t.b('D1'))).sua_luc, t.can('1509'), current_date + 5, current_date + 7),
             'Khách đã nhận phòng nên không dời ngày nhận ra sau được', 'BG14 đã ở thì không dời ngày nhận ra sau');
select public.fn_sua_booking(t.b('D1'), (public.fn_chi_tiet_dat_phong(t.b('D1'))).sua_luc, t.can('1509'),
                             current_date - 3, current_date, 3000000, 'chua_coc');
select t.bang(public.fn_tinh_trang_huy(t.b('D2')) ->> 'xin_huy_duoc', 'false', 'BG14 đã ở thì không còn nút xin hủy');
select t.loi(format('select public.fn_xin_huy(%L)', t.b('D2')),
             'Khách đã nhận phòng nên không hủy cả đặt phòng được. Hãy rút ngắn ngày trả.', 'BG14 đã ở thì không xin hủy được');
select t.bang(public.fn_tinh_trang_huy(t.b('C1')) ->> 'hoi_tien', 'true', 'BG14 chủ được hỏi tiền đi đâu');
select t.loi(format('select public.fn_xin_huy(%L)', t.b('C1')), 'Khách đã đưa tiền: chọn đã trả lại khách hay giữ lại',
             'BG14 chủ xin hủy phải chọn');
select public.fn_xin_huy(t.b('C1'), 'da_tra');
select t.thoat();
select t.bang((select trang_thai || ' ' || tien_khi_huy from public.booking where id = t.b('L1')), 'da_huy giu_lai',
              'BG14 đơn đã cọc chuyển Đã hủy, ghi giữ lại');
select t.bang((select (sua_boi = t.id('hoa'))::text from public.booking where id = t.b('D1')), 'true', 'BG14 ghi ai sửa');
select t.dang_nhap(t.id('hung'));
select t.bang(public.fn_tinh_trang_huy(t.b('C2')) ->> 'hoi_tien', 'false', 'BG14 sale không được hỏi tiền');
select public.fn_tra_loi_huy(t.b('C1'), true);
select public.fn_xin_huy(t.b('C2'));
select t.thoat();
select t.bang((select tien_khi_huy from public.booking where id = t.b('C1')), 'da_tra', 'BG14 giữ lựa chọn của chủ khi sale đồng ý');
select t.dang_nhap(t.id('hoa'));
select t.loi(format('select public.fn_tra_loi_huy(%L, true)', t.b('C2')), 'Khách đã đưa tiền: chọn đã trả lại khách hay giữ lại',
             'BG14 chủ đồng ý phải chọn');
select public.fn_tra_loi_huy(t.b('C2'), true, 'giu_lai');
select t.thoat();
