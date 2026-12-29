-- BG16 · Tháng chưa đặt giá thì lấy giá cùng tháng của năm trước (YC4.2-NT9, NT10, YC4.5-NT8, QT5.3; Tùng 29/12/2026).
-- Bộ mẫu: 1509 (900.000đ / 1.300.000đ) và 3402 (800.000đ / 1.100.000đ) có giá tháng 10 đến 12/2026.
select t.fixture();
create or replace function public.local_today() returns date
language sql stable security definer set search_path = ''
as $$ select date '2026-10-07' $$;

-- Giá một đêm theo lịch giá của chủ nhà, chạy bằng vai hiện tại.
create or replace function pg_temp.dem(p_can uuid, p_dem date) returns text language sql stable as $$
  select coalesce(l.gia::text, '-') from public.fn_lich_gia_thang(p_can, p_dem) l where l.dem = p_dem
$$;

-- Danh mục: hàm nội bộ, app không gọi được (không thì ai cũng đọc được giá căn người khác).
select t.ok(not has_function_privilege('authenticated', 'public.gia_thang_ap_dung(uuid, date)', 'execute')
            and not has_function_privilege('anon', 'public.gia_thang_ap_dung(uuid, date)', 'execute'),
            'YC4.2-NT9 PQ5 danh mục: app không gọi được gia_thang_ap_dung');

select t.dang_nhap(t.id('hoa'));
select t.bang(pg_temp.dem(t.can('1509'), '2027-10-04'), '900000', 'YC4.2-NT9 đêm T2 04/10/2027 của 1509 lấy giá ngày thường tháng 10/2026');
select t.bang(pg_temp.dem(t.can('1509'), '2027-10-01'), '1300000', 'YC4.2-NT9 đêm T6 01/10/2027 lấy giá cuối tuần, theo thứ của năm 2027');
select t.bang(pg_temp.dem(t.can('1509'), '2027-03-01'), '-', 'YC4.2-NT9 tháng 3 chưa năm nào có giá thì vẫn chưa có giá');
select t.bang(pg_temp.dem(t.can('1509'), '2026-09-01'), '-', 'YC4.2-NT9 không lấy ngược: tháng 9/2026 không có giá');
select t.bang(pg_temp.dem(t.can('3402'), '2027-10-24'), '800000', 'YC4.2-NT9 giá dịp 24/10/2026 không lặp sang năm 2027');

-- Sửa giá 2026 thì 2027 đổi theo; đặt riêng 2027 thì thôi theo.
select public.fn_dat_gia_thang(t.can('1509'), array['2026-11-01']::date[], 950000, 1350000);
select t.bang(pg_temp.dem(t.can('1509'), '2027-11-01'), '950000', 'YC4.2-NT10 sửa giá tháng 11/2026 thì tháng 11/2027 chưa đặt riêng đổi theo');
select public.fn_dat_gia_thang(t.can('1509'), array['2027-11-01']::date[], 1000000, 1500000);
select public.fn_dat_gia_thang(t.can('1509'), array['2026-11-01']::date[], 700000, 700000);
select t.bang(pg_temp.dem(t.can('1509'), '2027-11-01'), '1000000', 'YC4.2-NT10 tháng 11/2027 đã đặt riêng thì giữ giá riêng');
select t.bang(pg_temp.dem(t.can('1509'), '2026-11-02'), '700000', 'YC4.2-NT10 đặt giá 2027 không đổi giá 2026');
select t.thoat();
select t.bang(public.gia_chu_dem(t.can('1509'), '2028-11-01'), 1000000::bigint, 'YC4.2-NT9 năm 2028 lấy năm gần nhất có giá là 2027');

-- Sale và lệnh điền sẵn tiền phòng ra cùng một giá.
select t.bang(public.gia_chu_dem(t.can('1509'), '2027-10-01'), 1300000::bigint, 'YC4.2-NT9 giá chủ nhà sale thấy ở đêm 01/10/2027 cũng là 1.300.000đ');
select t.dang_nhap(t.id('hoa'));
select t.bang((select sum(g.gia)::bigint from public.fn_gia_chu_cac_dem(t.can('1509'), '2027-10-01', '2027-10-04') g), 3500000::bigint,
              'YC4.2-NT9 QT4.1 tiền phòng điền sẵn 01/10 → 04/10/2027 là 1.300.000 + 1.300.000 + 900.000');

-- YC4.5-NT8: sao chép năm 2027 khi nguồn đang lấy theo 2026.
select public.fn_sao_chep_gia(t.can('3402'), array[t.can('1509')], true, false, false, 2027);
select t.bang(pg_temp.dem(t.can('1509'), '2027-10-04') || ' ' || pg_temp.dem(t.can('1509'), '2027-11-01'), '800000 800000',
              'YC4.5-NT8 1509 năm 2027 bằng giá đang áp dụng của 3402, kể cả tháng 1509 đã đặt riêng');
select t.bang(pg_temp.dem(t.can('1509'), '2026-10-05'), '900000', 'YC4.5-NT8 sao chép năm 2027 không đổi giá 2026 của 1509');
select t.thoat();
