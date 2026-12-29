-- BG6 (mất tiền cọc khi sửa đặt phòng đã thu đủ), BG7 (gửi lại cùng mã với nội dung khác), YC5-H20, YC11-H10
-- (Tùng chốt 29/12/2026). YC5.3, YC5.5, YC5.6, YC9.1, YC10.4, YC11.1, QT5.6, QT6.1. Đáp án tính tay từ quy tắc.
select t.fixture();

create or replace function pg_temp.sua(p_ma text, p_tien bigint, p_tt text, p_coc bigint, p_ghi_chu text) returns text language sql as $$
  select t.gt(format('select public.fn_sua_booking(p_booking_id => %L, p_sua_luc => (select b.sua_luc from public.booking b where b.id = %L),
    p_can_id => %L, p_ngay_nhan => ''2026-10-10'', p_ngay_tra => ''2026-10-12'', p_tien_phong => %s, p_trang_thai_tien => %L,
    p_tien_coc => %s, p_ghi_chu => %L) is not null', t.b(p_ma), t.b(p_ma), t.can('1509'), p_tien, p_tt, coalesce(p_coc::text, 'null'), p_ghi_chu))
$$;
create or replace function pg_temp.ct(p_ma text) returns text language sql as $$
  select t.gt(format('select concat_ws(''|'', tien_phong, coalesce(tien_coc::text, ''-''), trang_thai_tien, coalesce(da_thu::text, ''-''))
                      from public.fn_chi_tiet_dat_phong(%L)', t.b(p_ma)))
$$;
create or replace function pg_temp.csv() returns text language sql as $$
  select t.gt('select concat_ws(''|'', tong_tien, da_coc, con_lai) from public.fn_xuat_csv(''2026-10-10'', ''2026-10-10'')')
$$;
create or replace function pg_temp.chua_thu() returns text language sql as $$
  select t.gt('select (j ->> ''tong_chua_thu'') || ''|'' || coalesce((select string_agg((e ->> ''trang_thai_tien'') || '' '' || (e ->> ''so_tien''), '','')
               from jsonb_array_elements(j -> ''chua_thu'') e), '''') from public.fn_thong_ke_chu(''2026-10-01'') j')
$$;

-- ===== BG6: thu đủ rồi sửa ghi chú =====
select t.tao_booking('B1', t.can('1509'), '2026-10-10', '2026-10-12', 2200000);
update public.booking set trang_thai_tien = 'da_coc', tien_coc = 1000000 where id = t.b('B1');
select t.dang_nhap(t.id('hoa'));
select t.bang(pg_temp.chua_thu(), '1200000|da_coc 1200000', 'YC11.1-NT13 YC11-H10 đã cọc 1.000.000đ của 2.200.000đ: chưa thu ghi phần còn thu 1.200.000đ');
select t.khong_loi($$select public.fn_da_thu_du(t.b('B1'))$$, 'BG6 bấm Đã thu đủ');
select t.bang(pg_temp.ct('B1'), '2200000|1000000|da_thanh_toan|2200000', 'YC5.5-NT2 BG6 thu đủ: cọc vẫn 1.000.000đ, đã thu 2.200.000đ');
select t.bang(pg_temp.sua('B1', 2200000, 'da_thanh_toan', null, 'đón ở bến xe'), 'true', 'BG6 sửa ghi chú khi đã thanh toán (form không gửi cọc) thì lưu được');
select t.bang(pg_temp.csv(), '2200000|1000000|0', 'BG6 file xuất: cột Đã cọc vẫn 1.000.000đ sau khi sửa ghi chú');
select t.khong_loi($$select public.fn_hoan_tac_thu_du(t.b('B1'))$$, 'BG6 hoàn tác sau khi sửa ghi chú');
select t.bang(pg_temp.ct('B1'), '2200000|1000000|da_coc|-', 'BG6 hoàn tác về đã cọc 1.000.000đ, còn 1.200.000đ');
select t.bang(pg_temp.csv(), '2200000|1000000|1200000', 'BG6 file xuất còn lại 1.200.000đ');

-- ===== YC5-H20: chủ nhà tự sửa tiền của chính đặt phòng đã thu đủ =====
select t.khong_loi($$select public.fn_da_thu_du(t.b('B1'))$$, 'YC5-H20 thu đủ lại');
select t.bang(pg_temp.sua('B1', 2700000, 'da_thanh_toan', null, null), 'true', 'YC5-H20 tăng lên 2.700.000đ');
select t.bang(pg_temp.ct('B1'), '2700000|1000000|da_thanh_toan|2200000', 'YC5-H20 tăng lên 2.700.000đ: khách đã trả 2.200.000đ, còn thu 500.000đ');
select t.bang(pg_temp.csv(), '2700000|1000000|500000', 'YC5-H20 file xuất ghi còn lại 500.000đ');
select t.bang(pg_temp.chua_thu(), '500000|da_thanh_toan 500000', 'YC5-H20 YC11-H10 chưa thu tiền có 500.000đ');
select t.khong_loi($$select public.fn_da_thu_du(t.b('B1'))$$, 'YC5-H20 thu nốt 500.000đ');
select t.bang(pg_temp.ct('B1') || '/' || pg_temp.chua_thu(), '2700000|1000000|da_thanh_toan|2700000/0|', 'YC5-H20 thu nốt thì hết phần chưa thu');
select t.bang(pg_temp.sua('B1', 1900000, 'da_thanh_toan', null, null), 'true', 'YC5-H20 giảm còn 1.900.000đ');
select t.bang(pg_temp.ct('B1'), '1900000|1000000|da_thanh_toan|2700000', 'YC5-H20 giảm còn 1.900.000đ: khách trả thừa 800.000đ');
select t.bang(pg_temp.csv() || '/' || pg_temp.chua_thu(), '1900000|1000000|0/0|', 'YC5-H20 trả thừa thì còn lại 0đ, không có số âm trong chưa thu');
select t.bang(pg_temp.sua('B1', 900000, 'da_thanh_toan', null, null), 'true', 'YC5-H20 giảm còn 900.000đ, thấp hơn cọc 1.000.000đ');
select t.loi($$select public.fn_hoan_tac_thu_du(t.b('B1'))$$, 'P0001', 'YC5-H20 cọc lớn hơn tiền phòng thì không hoàn tác được');
select t.bang(pg_temp.ct('B1'), '900000|1000000|da_thanh_toan|2700000', 'YC5-H20 hoàn tác bị chặn thì không số nào đổi');
-- Đổi bảng giá không đụng đặt phòng đã ghi (giá lúc khách đặt được giữ).
select t.khong_loi($$select public.fn_dat_gia_thang(t.can('1509'), array['2026-10-01'::date], 5000000, 5000000)$$, 'YC5-H20 chủ nhà đổi bảng giá');
select t.bang(pg_temp.ct('B1'), '900000|1000000|da_thanh_toan|2700000', 'YC5-H20 đổi bảng giá thì đặt phòng cũ không đổi');
select t.thoat();
-- Dữ liệu ghi trước 29/12/2026: không có số đã thu thì coi như bằng tiền phòng.
select t.tao_booking('CU', t.can('1509'), '2026-10-20', '2026-10-21', 900000);
update public.booking set trang_thai_tien = 'da_thanh_toan' where id = t.b('CU');
select t.dang_nhap(t.id('hoa'));
select t.bang(pg_temp.ct('CU'), '900000|-|da_thanh_toan|900000', 'YC5-H20 đặt phòng cũ đã thanh toán: đã thu bằng tiền phòng');
select t.thoat();

-- ===== BG7: gửi lại cùng mã lần gửi =====
create or replace function pg_temp.ghi(p_can uuid, p_nhan date, p_tra date, p_tien bigint, p_ghi_chu text) returns text language sql as $$
  select format('select public.fn_tao_booking(p_can_id => %L, p_ngay_nhan => %L, p_ngay_tra => %L, p_tien_phong => %s, p_client_id => %L, p_ten_khach => '' Bà Lan '', p_sdt_khach => ''0900 000 011'', p_ghi_chu => %L)',
                p_can, p_nhan, p_tra, p_tien, '00000000-0000-0000-0009-000000000001', p_ghi_chu)
$$;
select t.dang_nhap(t.id('hoa'));
select t.khong_loi(pg_temp.ghi(t.can('1509'), '2026-11-10', '2026-11-12', 2200000, null), 'BG7 lần đầu ghi 1509, 2.200.000đ');
select t.khong_loi(pg_temp.ghi(t.can('1509'), '2026-11-10', '2026-11-12', 2200000, null), 'BG7 QT5.6 gửi lại y nguyên thì được');
select t.loi(pg_temp.ghi(t.can('1509'), '2026-11-10', '2026-11-12', 2000000, null), 'P0001', 'BG7 gửi lại với tiền 2.000.000đ thì báo, không nói đã lưu');
select t.loi(pg_temp.ghi(t.can('3402'), '2026-11-10', '2026-11-12', 2200000, null), 'P0001', 'BG7 gửi lại với căn 3402 thì báo');
select t.loi(pg_temp.ghi(t.can('1509'), '2026-11-20', '2026-11-22', 2200000, null), 'P0001', 'BG7 gửi lại với ngày khác thì báo');
select t.loi(pg_temp.ghi(t.can('1509'), '2026-11-10', '2026-11-12', 2200000, 'thêm'), 'P0001', 'BG7 gửi lại với ghi chú khác thì báo');
select t.bang(t.so($$select 1 from public.booking where ngay_nhan >= '2026-11-01'$$), 1::bigint, 'BG7 vẫn đúng một đặt phòng');
select t.thoat();
select t.dang_nhap(t.id('hung'));
select t.khong_loi($$select public.fn_ghi_dat_phong_tu_ghi(t.can('villa'), '2026-11-10', '2026-11-12', 2800000, 3400000, '00000000-0000-0000-0009-000000000002')$$, 'BG7 sale tự ghi 3.400.000đ');
select t.khong_loi($$select public.fn_ghi_dat_phong_tu_ghi(t.can('villa'), '2026-11-10', '2026-11-12', 2800000, 3400000, '00000000-0000-0000-0009-000000000002')$$, 'BG7 sale gửi lại y nguyên thì được');
select t.loi($$select public.fn_ghi_dat_phong_tu_ghi(t.can('villa'), '2026-11-10', '2026-11-12', 2800000, 3600000, '00000000-0000-0000-0009-000000000002')$$, 'P0001', 'BG7 sale gửi lại với 3.600.000đ thì báo');
select t.thoat();
