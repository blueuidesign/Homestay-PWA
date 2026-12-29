-- BG9 (Tùng giao 29/12/2026): hai máy cùng sửa một đặt phòng tự ghi. YC10.4-NT8, QT5.6, PQ14.SALE.
select t.fixture();
select t.tao_booking('T1', t.can('villa'), '2026-11-10', '2026-11-12', 2800000);
update public.booking set nguon = 'sale_tu_ghi', sale_id = null, tao_boi = t.id('hung'), sua_luc = '2026-10-01 00:00+07' where id = t.b('T1');

create or replace function pg_temp.sua(p_thu bigint, p_luc text) returns text language sql as $$
  select format('select public.fn_sua_dat_phong_tu_ghi(%L, ''2026-11-10'', ''2026-11-12'', 2800000, %s, %L)', t.b('T1'), p_thu, p_luc)
$$;
create or replace function pg_temp.thu() returns text language sql as $$
  select t.gt(format('select (j -> ''dat_phong'' -> 0 ->> ''thu_khach'') from public.fn_can_tu_nhap(%L) j', t.can('villa')))
$$;

select t.dang_nhap(t.id('hung'));
select t.bang(t.gt(format('select ((j -> ''dat_phong'' -> 0 ->> ''sua_luc'')::timestamptz = ''2026-10-01 00:00+07'')::text from public.fn_can_tu_nhap(%L) j', t.can('villa'))),
              'true', 'BG9 danh sách đặt phòng tự ghi có lúc sửa cuối');
select t.khong_loi(pg_temp.sua(3200000, '2026-10-01 00:00+07'), 'BG9 máy A lưu thu khách 3.200.000đ');
select t.loi(pg_temp.sua(3500000, '2026-10-01 00:00+07'), 'P0001', 'BG9 máy B còn giữ bản cũ lưu 3.500.000đ thì bị báo');
select t.bang(pg_temp.thu(), '3200000', 'BG9 số của máy A còn nguyên');
select t.khong_loi(pg_temp.sua(3200000, '2026-10-01 00:00+07'), 'BG9 QT5.6 máy A gửi lại đúng lệnh vừa lưu thì không báo lỗi');
select t.thoat();
