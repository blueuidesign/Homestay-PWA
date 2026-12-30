-- BG20 · Tháng chưa đặt giá là chưa có giá, không lấy giá cùng tháng của năm khác (YC4.2-NT9, YC4.5-NT8, QT5.3; Tùng 30/12/2026).
-- Thay quy tắc của BG16 (29/12/2026, lấy giá năm trước). Bộ mẫu: 1509 (900.000đ / 1.300.000đ) và 3402 (800.000đ / 1.100.000đ)
-- có giá tháng 10 đến 12/2026.
select t.fixture();
create or replace function public.local_today() returns date
language sql stable security definer set search_path = ''
as $$ select date '2026-10-07' $$;

-- Giá một đêm theo lịch giá của chủ nhà, chạy bằng vai hiện tại.
create or replace function pg_temp.dem(p_can uuid, p_dem date) returns text language sql stable as $$
  select coalesce(l.gia::text, '-') from public.fn_lich_gia_thang(p_can, p_dem) l where l.dem = p_dem
$$;

select t.ok(not has_function_privilege('authenticated', 'public.gia_thang_ap_dung(uuid, date)', 'execute')
            and not has_function_privilege('anon', 'public.gia_thang_ap_dung(uuid, date)', 'execute'),
            'YC4.2-NT9 PQ5 danh mục: app không gọi được gia_thang_ap_dung');

select t.dang_nhap(t.id('hoa'));
select t.bang(pg_temp.dem(t.can('1509'), '2026-10-05'), '900000', 'YC4.2-NT9 tháng 10/2026 đã đặt thì có giá');
select t.bang(pg_temp.dem(t.can('1509'), '2027-10-04'), '-', 'YC4.2-NT9 tháng 10/2027 chưa đặt thì chưa có giá, dù 2026 đã đặt');
select t.bang(pg_temp.dem(t.can('1509'), '2026-09-01'), '-', 'YC4.2-NT9 tháng 9/2026 chưa đặt thì chưa có giá');
-- Đặt riêng 2027 thì chỉ 2027 đổi.
select public.fn_dat_gia_thang(t.can('1509'), array['2027-11-01']::date[], 1000000, 1500000);
select t.bang(pg_temp.dem(t.can('1509'), '2027-11-01') || ' ' || pg_temp.dem(t.can('1509'), '2026-11-02'), '1000000 900000',
              'YC4.2-NT9 đặt giá tháng 11/2027 không đổi giá 2026');
select t.thoat();
-- Sale và lệnh điền sẵn tiền phòng ra cùng kết quả với lịch giá.
select t.ok(public.gia_chu_dem(t.can('1509'), '2027-10-01') is null and public.gia_chu_dem(t.can('1509'), '2028-11-01') is null,
            'YC4.2-NT9 QT5.3 giá chủ nhà sale thấy ở đêm chưa đặt giá là chưa có, không lấy năm khác');
select t.dang_nhap(t.id('hoa'));
select t.ok((select bool_and(g.gia is null) from public.fn_gia_chu_cac_dem(t.can('1509'), '2027-10-01', '2027-10-04') g),
            'YC4.2-NT9 QT4.1 tiền phòng điền sẵn 01/10 → 04/10/2027: không đêm nào có giá');

-- YC4.5-NT8: sao chép năm 2027 khi căn nguồn chưa đặt tháng nào của 2027 thì không mang giá 2026 sang.
select public.fn_dat_gia_thang(t.can('3402'), array['2027-12-01']::date[], 600000, 650000);
select public.fn_sao_chep_gia(t.can('3402'), array[t.can('1509')], true, false, false, 2027);
select t.bang(pg_temp.dem(t.can('1509'), '2027-10-04') || ' ' || pg_temp.dem(t.can('1509'), '2027-12-01'), '- 600000',
              'YC4.5-NT8 sao chép năm 2027 chỉ chép tháng căn nguồn đã đặt của năm 2027');
select t.bang(pg_temp.dem(t.can('1509'), '2026-10-05'), '900000', 'YC4.5-NT8 sao chép năm 2027 không đổi giá 2026 của 1509');
select t.thoat();
