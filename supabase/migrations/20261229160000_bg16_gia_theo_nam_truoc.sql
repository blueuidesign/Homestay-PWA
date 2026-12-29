-- BG16 · Tháng chưa đặt giá thì lấy giá cùng tháng của năm trước (QT5.3, YC4.2; Tùng 29/12/2026).
-- Tính lúc đọc, không chép dòng nào vào gia_thang: sửa giá 2026 thì tháng 2027 chưa đặt riêng đổi theo. Không đụng booking.

-- QT5.3 bước 3, PQ5: giá tháng áp dụng cho tháng chứa ngày p_ngay: giá đặt cho đúng tháng đó, không có thì cùng tháng của
-- năm gần nhất trước đó có giá. Chưa năm nào có thì không trả dòng nào. Hàm nội bộ, app không gọi.
create function public.gia_thang_ap_dung(p_can_id uuid, p_ngay date)
returns table (gia_thuong bigint, gia_cuoi_tuan bigint)
language sql stable security definer set search_path = ''
as $$
  select g.gia_thuong, g.gia_cuoi_tuan
  from public.gia_thang g
  where g.can_id = p_can_id and g.thang <= p_ngay
    and extract(month from g.thang) = extract(month from p_ngay)
  order by g.thang desc
  limit 1
$$;
revoke execute on function public.gia_thang_ap_dung(uuid, date) from public, anon, authenticated;

-- YC4.2 bước 6, QT5.3, PQ5.CHU: như US21, giá tháng lấy từ gia_thang_ap_dung.
create or replace function public.fn_lich_gia_thang(p_can_id uuid, p_thang date)
returns table (dem date, gia bigint, loai text, co_khach boolean)
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_can public.can%rowtype;
  v_cuoi_tuan smallint[];
  v_dau date := date_trunc('month', p_thang)::date;
begin
  select * into v_can from public.can c where c.id = p_can_id and c.nguoi_giu = v_nguoi and c.an_luc is null;
  if not found or p_thang is null then
    raise exception 'Không tìm thấy căn' using errcode = 'P0001';
  end if;
  select coalesce(p.dem_cuoi_tuan, '{5,6}') into v_cuoi_tuan from public.profiles p where p.id = v_can.nguoi_giu;
  v_cuoi_tuan := coalesce(v_cuoi_tuan, '{5,6}');

  return query
  with ngay as (
    select d::date as d, extract(isodow from d)::smallint = any (v_cuoi_tuan) as la_cuoi_tuan
    from generate_series(v_dau, (v_dau + interval '1 month' - interval '1 day')::date, interval '1 day') d
  )
  select n.d,
         case
           when dp.gia is not null then dp.gia
           when v_can.loai = 'tu_nhap' then case when n.la_cuoi_tuan then v_can.gia_chu_cuoi_tuan else v_can.gia_chu_thuong end
           else case when n.la_cuoi_tuan then gt.gia_cuoi_tuan else gt.gia_thuong end
         end,
         case
           when dp.gia is not null then case when dp.la_ngay_le then 'ngay_le' else 'dip' end
           when n.la_cuoi_tuan then 'cuoi_tuan'
           else 'thuong'
         end,
         exists (select 1 from public.booking b
                 where b.can_id = p_can_id and b.trang_thai <> 'da_huy' and b.dem @> n.d)
  from ngay n
  left join lateral (
    select g.gia, g.la_ngay_le from public.gia_dip g
    where g.can_id = p_can_id and n.d between g.tu_ngay and g.den_ngay
    limit 1
  ) dp on true
  left join public.gia_thang_ap_dung(p_can_id, v_dau) gt on true
  order by n.d;
end $$;

-- YC7.1, YC10.4-NT10, QT5.3, PQ5: như US57, giá tháng lấy từ gia_thang_ap_dung. Hàm nội bộ, app không gọi.
create or replace function public.gia_chu_dem(p_can_id uuid, p_dem date) returns bigint
language sql stable security definer set search_path = ''
as $$
  select coalesce(
    (select g.gia from public.gia_dip g where g.can_id = c.id and p_dem between g.tu_ngay and g.den_ngay limit 1),
    case
      when c.loai = 'tu_nhap' then
        case when extract(isodow from p_dem)::smallint = any (coalesce(p.dem_cuoi_tuan, '{5,6}'))
             then coalesce(c.gia_chu_cuoi_tuan, c.gia_chu_thuong) else c.gia_chu_thuong end
      else
        (select case when extract(isodow from p_dem)::smallint = any (coalesce(p.dem_cuoi_tuan, '{5,6}'))
                     then gt.gia_cuoi_tuan else gt.gia_thuong end
         from public.gia_thang_ap_dung(c.id, p_dem) gt)
    end)
  from public.can c
  join public.profiles p on p.id = c.nguoi_giu
  where c.id = p_can_id
$$;

-- YC4.5 bước 5, QT5.5, PQ5.CHU: như US24, giá tháng của nguồn và đích lấy từ gia_thang_ap_dung.
create or replace function public.fn_sao_chep_gia(p_tu_can uuid, p_den_can uuid[], p_thang boolean, p_ngay_le boolean, p_dip boolean, p_nam integer)
returns jsonb
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_nam_nay integer := extract(year from public.local_today())::integer;
  v_ds uuid[];
  v_hop_le integer;
  v_dich uuid;
  v_dau date;
  v_cuoi date;
  v_kq jsonb := '[]'::jsonb;
  v_thang_giu jsonb;
  v_dip_giu jsonb;
  v_dip_bo jsonb;
  v_ma text;
  r record;
begin
  if not (coalesce(p_thang, false) or coalesce(p_ngay_le, false) or coalesce(p_dip, false)) then
    raise exception 'Chưa chọn sao chép gì' using errcode = 'P0001';
  end if;
  select array_agg(x order by ord) into v_ds
  from (select x, min(o) as ord from unnest(coalesce(p_den_can, '{}')) with ordinality as u(x, o) where x is not null group by x) d;
  if v_ds is null or cardinality(v_ds) = 0 then
    raise exception 'Chưa chọn căn nào' using errcode = 'P0001';
  end if;
  if p_nam is null or p_nam not in (v_nam_nay, v_nam_nay + 1) then
    raise exception 'Chỉ sao chép được giá năm nay hoặc năm sau' using errcode = 'P0001';
  end if;

  -- Khóa nguồn và đích theo thứ tự id; đếm đủ mới chạy tiếp.
  select count(*) into v_hop_le from (
    select c.id from public.can c
    where c.id = any (v_ds || p_tu_can) and c.nguoi_giu = v_nguoi and c.an_luc is null
    order by c.id
    for update
  ) k;
  if p_tu_can is null or p_tu_can = any (v_ds) or v_hop_le <> cardinality(v_ds) + 1 then
    raise exception 'Không tìm thấy căn' using errcode = 'P0001';
  end if;

  v_dau := make_date(p_nam, 1, 1);
  v_cuoi := make_date(p_nam, 12, 31);

  foreach v_dich in array v_ds loop
    v_thang_giu := '[]'::jsonb;
    v_dip_giu := '[]'::jsonb;
    v_dip_bo := '[]'::jsonb;

    if coalesce(p_thang, false) then
      -- Tháng nguồn có giá (đặt riêng hay lấy theo năm trước): thay giá đích. Nguồn chưa có mà đích có: giữ, liệt kê.
      insert into public.gia_thang (can_id, thang, gia_thuong, gia_cuoi_tuan, sua_luc)
      select v_dich, m::date, g.gia_thuong, g.gia_cuoi_tuan, now()
      from generate_series(v_dau, v_cuoi, interval '1 month') m
      cross join lateral public.gia_thang_ap_dung(p_tu_can, m::date) g
      on conflict (can_id, thang) do update
        set gia_thuong = excluded.gia_thuong, gia_cuoi_tuan = excluded.gia_cuoi_tuan, sua_luc = excluded.sua_luc;
      select coalesce(jsonb_agg(extract(month from m)::integer order by m), '[]'::jsonb) into v_thang_giu
      from generate_series(v_dau, v_cuoi, interval '1 month') m
      where exists (select 1 from public.gia_thang_ap_dung(v_dich, m::date))
        and not exists (select 1 from public.gia_thang_ap_dung(p_tu_can, m::date));
    end if;

    if coalesce(p_ngay_le, false) or coalesce(p_dip, false) then
      -- Dải của đích thuộc phần đã chọn mà nguồn không có dải trùng ngày: giữ nguyên, liệt kê.
      select coalesce(jsonb_agg(jsonb_build_object('ten', d.ten, 'tu_ngay', d.tu_ngay, 'den_ngay', d.den_ngay, 'la_ngay_le', d.la_ngay_le)
                                order by d.tu_ngay), '[]'::jsonb) into v_dip_giu
      from public.gia_dip d
      where d.can_id = v_dich and d.tu_ngay <= v_cuoi and d.den_ngay >= v_dau
        and ((d.la_ngay_le and coalesce(p_ngay_le, false)) or (not d.la_ngay_le and coalesce(p_dip, false)))
        and not exists (select 1 from public.gia_dip s where s.can_id = p_tu_can and s.tu_ngay <= v_cuoi and s.den_ngay >= v_dau
                          and ((s.la_ngay_le and coalesce(p_ngay_le, false)) or (not s.la_ngay_le and coalesce(p_dip, false)))
                          and daterange(s.tu_ngay, s.den_ngay, '[]') && daterange(d.tu_ngay, d.den_ngay, '[]'));

      for r in
        select s.* from public.gia_dip s
        where s.can_id = p_tu_can and s.tu_ngay <= v_cuoi and s.den_ngay >= v_dau
          and ((s.la_ngay_le and coalesce(p_ngay_le, false)) or (not s.la_ngay_le and coalesce(p_dip, false)))
        order by s.tu_ngay
      loop
        if exists (select 1 from public.gia_dip d where d.can_id = v_dich
                   and daterange(d.tu_ngay, d.den_ngay, '[]') && daterange(r.tu_ngay, r.den_ngay, '[]')) then
          -- Chồng ngày lên dải khác của đích: giữ dải đích, bỏ dải nguồn ở căn này.
          v_dip_bo := v_dip_bo || jsonb_build_object('ten', r.ten, 'tu_ngay', r.tu_ngay, 'den_ngay', r.den_ngay, 'la_ngay_le', r.la_ngay_le);
        else
          insert into public.gia_dip (can_id, tu_ngay, den_ngay, ten, gia, la_ngay_le, sua_luc)
          values (v_dich, r.tu_ngay, r.den_ngay, r.ten, r.gia, r.la_ngay_le, now());
        end if;
      end loop;
    end if;

    -- YC4 "Dữ liệu": mọi lệnh đổi giá cập nhật lúc lịch đổi của căn.
    update public.can set lich_doi_luc = now() where id = v_dich returning ma_can into v_ma;
    v_kq := v_kq || jsonb_build_object('can_id', v_dich, 'ma_can', v_ma, 'thang_giu', v_thang_giu, 'dip_giu', v_dip_giu, 'dip_bo', v_dip_bo);
  end loop;
  return v_kq;
end $$;
