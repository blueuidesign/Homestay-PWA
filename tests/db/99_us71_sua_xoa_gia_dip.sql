-- US71 · Sửa, xóa giá ngày lễ hay dịp đặc biệt đã lưu (YC4.3-NT11, NT12; YC4-H2, Tùng 30/12/2026).
-- Bộ mẫu: 3402 có dải "Dịp đặc biệt" 24/10 – 25/10/2026, 1.300.000đ. Ngày thường 800.000đ, cuối tuần 1.100.000đ.
select t.fixture();
-- Chạy câu lệnh, mong bị từ chối với đúng mã lỗi và đúng câu (QT5.5: câu tiếng Việt, không phải lỗi chung).
create or replace function t.loi_cau(cau text, ma_mong text, cau_mong text, ten text) returns void
language plpgsql as $$
declare ma text; cau_loi text;
begin
  begin
    execute cau;
  exception when others then
    get stacked diagnostics ma = returned_sqlstate, cau_loi = message_text;
    if ma = ma_mong and cau_loi = cau_mong then
      raise notice 'ok - %', ten;
    else
      raise notice 'not ok - % (ra: % "%", mong: % "%")', ten, ma, cau_loi, ma_mong, cau_mong;
    end if;
    return;
  end;
  raise notice 'not ok - % (không bị từ chối)', ten;
end $$;
grant execute on function t.loi_cau(text, text, text, text) to anon, authenticated;

create or replace function public.local_today() returns date
language sql stable security definer set search_path = ''
as $$ select date '2026-10-07' $$;
create or replace function pg_temp.dai() returns uuid language sql stable security definer as $$
  select id from public.gia_dip where can_id = t.can('3402') order by tu_ngay limit 1 $$;
create or replace function pg_temp.cac_dai() returns text language sql stable security definer as $$
  select coalesce(string_agg(tu_ngay || '|' || den_ngay || '|' || ten || '|' || gia, ', ' order by tu_ngay), '-') from public.gia_dip where can_id = t.can('3402') $$;

-- Quyền: khách, sale được chia sẻ, chủ nhà khác không sửa, xóa được (PQ5.CHU).
select t.khach();
select t.loi($$select public.fn_xoa_gia_dip(pg_temp.dai())$$, '42501', 'YC4.3-NT12 PQ5 khách chưa đăng nhập không xóa được giá dịp');
select t.dang_nhap(t.id('hung'));
select t.loi_cau($$select public.fn_xoa_gia_dip(pg_temp.dai())$$, 'P0001', 'Không tìm thấy giá dịp này', 'YC4.3-NT12 PQ5.SALE sale Hùng không xóa được');
select t.loi_cau($$select public.fn_sua_gia_dip(pg_temp.dai(), '2026-10-24', '2026-10-25', 'Hùng sửa', 1000, false)$$, 'P0001',
                 'Không tìm thấy giá dịp này', 'YC4.3-NT11 PQ5.SALE sale Hùng không sửa được');
select t.dang_nhap(t.id('tuan'));
select t.loi_cau($$select public.fn_sua_gia_dip(pg_temp.dai(), '2026-10-24', '2026-10-25', 'Tuấn sửa', 1000, false)$$, 'P0001',
                 'Không tìm thấy giá dịp này', 'YC4.3-NT11 PQ5.CHU Anh Tuấn không sửa được giá dịp căn Chị Hoa');
select t.thoat();
select t.bang(pg_temp.cac_dai(), '2026-10-24|2026-10-25|Dịp đặc biệt|1300000', 'YC4.3-NT11 sau các lệnh bị từ chối dải không đổi');

select t.dang_nhap(t.id('hoa'));
-- Dải mới chồng lên chính dải cũ vẫn lưu được.
select t.khong_loi($$select public.fn_sua_gia_dip(pg_temp.dai(), '2026-10-23', '2026-10-25', 'Carnaval', 1500000, false)$$,
                   'YC4.3-NT11 Chị Hoa kéo dải thêm một ngày, đổi tên và giá thì qua');
select t.bang(pg_temp.cac_dai(), '2026-10-23|2026-10-25|Carnaval|1500000', 'YC4.3-NT11 vẫn một dải, đúng ngày, tên, giá mới');
-- Sửa cho chồng dải khác, hay sai luật: từ chối, cả hai dải còn nguyên.
select public.fn_luu_gia_dip(t.can('3402'), '2026-10-28', '2026-10-30', 'Hội', 1400000, false);
select t.loi($$select public.fn_sua_gia_dip(pg_temp.dai(), '2026-10-23', '2026-10-29', 'Carnaval', 1500000, false)$$, 'Trùng ngày với Hội%',
             'YC4.3-NT11 YC4.3-NT3 sửa cho chồng dải khác thì bị từ chối');
select t.loi($$select public.fn_sua_gia_dip(pg_temp.dai(), '2026-10-23', '2026-10-25', 'Carnaval', 0, false)$$, 'Giá phải lớn hơn 0',
             'YC4.3-NT11 sửa giá thành 0 thì bị từ chối');
select t.bang(pg_temp.cac_dai(), '2026-10-23|2026-10-25|Carnaval|1500000, 2026-10-28|2026-10-30|Hội|1400000',
              'YC4.3-NT11 bị từ chối thì dải cũ còn nguyên');

-- Xóa: đêm về giá tháng, đặt phòng đã ghi giữ nguyên tiền.
select t.thoat();
select t.tao_booking('dip', t.can('3402'), '2026-10-24', '2026-10-25', 1500000);
select t.dang_nhap(t.id('hoa'));
select t.khong_loi($$select public.fn_xoa_gia_dip(pg_temp.dai())$$, 'YC4.3-NT12 Chị Hoa xóa dải Carnaval thì qua');
select t.bang(pg_temp.cac_dai(), '2026-10-28|2026-10-30|Hội|1400000', 'YC4.3-NT12 chỉ dải đó bị xóa');
select t.bang((select gia::text from public.fn_lich_gia_thang(t.can('3402'), '2026-10-01') where dem = '2026-10-24'), '1100000',
              'YC4.3-NT12 đêm T7 24/10 về giá đêm cuối tuần của tháng');
select t.thoat();
select t.bang((select tien_phong::bigint from public.booking where id = t.b('dip')), 1500000::bigint, 'YC4.3-NT12 đặt phòng đã ghi giữ nguyên tiền');
