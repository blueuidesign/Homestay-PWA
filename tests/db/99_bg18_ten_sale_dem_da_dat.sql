-- BG18 · Đêm sale đã đặt hiện tên chính sale đó, sale khác chỉ thấy kín (YC7.1-NT9, YC7.4-NT8, Tùng 30/12/2026).
-- Chị Hoa chia sẻ 1509 cho Sale Hùng và Sale Lan.
select t.fixture();
select t.tao_booking('HUNG', t.can('1509'), '2026-10-20', '2026-10-22', 1800000, t.id('hung'), 'tu_yeu_cau');
select t.tao_booking('LAN', t.can('1509'), '2026-10-22', '2026-10-23', 900000, t.id('lan'), 'tu_yeu_cau');
select t.tao_booking('LE', t.can('1509'), '2026-10-23', '2026-10-24', 900000);

-- Ô 'o|ten_sale' của 1509 các đêm 20 đến 24/10, theo lịch 7 ngày (S1, S4) và theo chi tiết căn (S3), bằng vai hiện tại.
create or replace function pg_temp.lich() returns text language sql as $$
  select string_agg(l.o || '|' || coalesce(l.ten_sale, '-'), ' ' order by l.dem)
  from public.fn_sale_lich('2026-10-20', '2026-10-25') l where l.can_id = t.can('1509')
$$;
create or replace function pg_temp.chi_tiet() returns text language sql as $$
  select string_agg((x ->> 'o') || '|' || coalesce(x ->> 'ten_sale', '-'), ' ' order by x ->> 'ngay')
  from jsonb_array_elements(public.fn_sale_chi_tiet_can(t.can('1509'), '2026-10-20', '2026-10-21') -> 'lich') x
  where x ->> 'ngay' between '2026-10-20' and '2026-10-24'
$$;
create temp table ten on commit drop as
  select coalesce(ten_hien_thi, ten) as ten, id from public.profiles where id in (t.id('hung'), t.id('lan'));
grant select on ten to authenticated;

select t.ok(not has_function_privilege('authenticated', 'public.ten_sale_dem(uuid, uuid, date)', 'execute')
            and not has_function_privilege('anon', 'public.ten_sale_dem(uuid, uuid, date)', 'execute'),
            'YC7.1-NT9 danh mục: app không gọi được ten_sale_dem (không thì dò được sale nào đặt)');

select t.dang_nhap(t.id('hung'));
select t.bang(pg_temp.lich(), (select format('kin|%s kin|%s kin|- kin|- trong|-', ten, ten) from ten where id = t.id('hung')),
              'YC7.1-NT9 Sale Hùng: hai đêm mình đặt có tên Hùng; đêm của Lan, đêm khách lẻ chỉ kín');
select t.bang(pg_temp.chi_tiet(), (select format('kin|%s kin|%s kin|- kin|- trong|-', ten, ten) from ten where id = t.id('hung')),
              'YC7.4-NT8 Sale Hùng mở 1509: hai đêm mình đặt có tên Hùng; đêm của Lan, đêm khách lẻ chỉ kín');
select t.thoat();
select t.dang_nhap(t.id('lan'));
select t.bang(pg_temp.lich(), (select format('kin|- kin|- kin|%s kin|- trong|-', ten) from ten where id = t.id('lan')),
              'YC7.1-NT9 Sale Lan: đêm của Hùng chỉ kín, không có tên Hùng');
select t.bang(pg_temp.chi_tiet(), (select format('kin|- kin|- kin|%s kin|- trong|-', ten) from ten where id = t.id('lan')),
              'YC7.4-NT8 Sale Lan mở 1509: đêm của Hùng chỉ kín, không có tên Hùng');
select t.thoat();

-- Chủ nhà mở lịch bằng vai sale: căn của mình không có tên sale nào ở cột này.
select t.dang_nhap(t.id('hoa'));
select t.bang(pg_temp.lich(), 'kin|- kin|- kin|- kin|- trong|-', 'YC7.1-NT9 căn của chính người gọi: vẫn ghi kín');
select t.thoat();

-- Đặt phòng đã hủy thì đêm trống lại, không còn tên.
update public.booking b set huy_xin_boi = b.sale_id, huy_xin_luc = now(), huy_tra_loi = 'dong_y', huy_tra_loi_boi = t.id('hoa'),
       huy_tra_loi_luc = now(), trang_thai = 'da_huy' where b.id = t.b('HUNG');
select t.dang_nhap(t.id('hung'));
select t.bang(pg_temp.lich(), 'trong|- trong|- kin|- kin|- trong|-', 'YC7.1-NT9 QT2.1 đặt phòng của Hùng đã hủy: đêm trống, không còn tên');
select t.thoat();
