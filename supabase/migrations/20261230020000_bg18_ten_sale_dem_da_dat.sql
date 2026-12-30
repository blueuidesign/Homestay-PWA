-- BG18 · Đêm sale đã đặt hiện tên chính sale đó, sale khác vẫn chỉ thấy kín (YC7.1-NT9, YC7.4-NT8, Tùng 30/12/2026).
-- Ô vẫn là 'kin' (o_lich không đổi); thêm ten_sale, app bản cũ đọc vẫn đúng. Chỉ thêm, không sửa migration cũ.

-- YC7.1-NT9, YC7.4-NT8, QT2.1, PQ7.SALE, QD11, KT-DB.3.5: tên của sale p_sale khi đêm đó thuộc đặt phòng chưa hủy đứng tên
-- chính sale ở căn của chủ nhà; đêm của người khác, đêm trống thì null. Hàm nội bộ, app không gọi.
create function public.ten_sale_dem(p_sale uuid, p_can_id uuid, p_dem date) returns text
language sql stable security definer set search_path = ''
as $$
  select coalesce(p.ten_hien_thi, p.ten)
  from public.booking b
  join public.can c on c.id = b.can_id and c.loai = 'co_lich' and c.nguoi_giu <> p_sale
  join public.profiles p on p.id = b.sale_id
  where b.can_id = p_can_id and b.sale_id = p_sale and b.trang_thai <> 'da_huy' and b.dem @> p_dem
  limit 1
$$;
revoke execute on function public.ten_sale_dem(uuid, uuid, date) from public, anon, authenticated;

-- YC7.1, YC7.1-NT3, NT4, NT9, QT2.1, QT5.4, QT6.4, PQ3.SALE, PQ4.SALE, PQ11, PQ13, PQ14.SALE, QD7, QD11, KT-DB.3.5: như US43,
-- thêm cột ten_sale. Đổi kiểu trả về nên phải bỏ hàm cũ rồi tạo lại, cấp quyền lại.
drop function public.fn_sale_lich(date, date);
create function public.fn_sale_lich(p_tu date, p_den date)
returns table (
  can_id uuid, nhom text, ma_can text, ten_toa text, ten_chu text, so_phong_ngu smallint, loai_view text,
  lich_doi_luc timestamptz, so_ban integer, dem date, o text, gia_ban bigint, ten_sale text
)
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_nay date := public.local_today();
begin
  if p_tu is null or p_den is null then
    raise exception 'Chưa chọn khoảng ngày' using errcode = 'P0001';
  end if;
  if p_den <= p_tu or p_den - p_tu > 31 then
    raise exception 'Khoảng ngày không hợp lệ' using errcode = 'P0001';
  end if;
  return query
  with ds as (
    select c.id, c.nguoi_giu, c.ma_can, c.so_phong_ngu, c.loai_view, c.lich_doi_luc, c.chu_can_ten, c.toa_nha_id,
           case when c.nguoi_giu = v_nguoi and c.loai = 'co_lich' then 'cua_toi'
                when c.nguoi_giu = v_nguoi then 'tu_nhap'
                else 'nguon' end as nhom
    from public.can c
    where c.an_luc is null
      and (c.nguoi_giu = v_nguoi or c.id in (select public.my_shared_can_ids()))
  )
  select ds.id, ds.nhom, ds.ma_can, tn.ten,
         case ds.nhom when 'nguon' then chu.ten_hien_thi when 'tu_nhap' then ds.chu_can_ten end,
         ds.so_phong_ngu, ds.loai_view,
         case when ds.nhom = 'nguon' then ds.lich_doi_luc end,
         (select count(*)::integer from public.booking b
          where b.can_id = ds.id and b.trang_thai <> 'da_huy'
            and (b.sale_id = v_nguoi or ds.nguoi_giu = v_nguoi)
            and b.ngay_nhan > v_nay - 90 and b.ngay_nhan <= v_nay),
         d.dem,
         public.o_lich(ds.id, d.dem),
         case ds.nhom
           when 'cua_toi' then public.gia_chu_dem(ds.id, d.dem)
           when 'nguon' then public.gia_ban_dem(v_nguoi, ds.id, d.dem)
         end,
         case when ds.nhom = 'nguon' then public.ten_sale_dem(v_nguoi, ds.id, d.dem) end
  from ds
  join public.profiles chu on chu.id = ds.nguoi_giu
  left join public.toa_nha tn on tn.id = ds.toa_nha_id
  cross join lateral (select g::date as dem from generate_series(p_tu, p_den - 1, interval '1 day') g) d
  order by case ds.nhom when 'cua_toi' then 0 when 'nguon' then 1 else 2 end, ds.ma_can, ds.id, d.dem;
end $$;

revoke execute on function public.fn_sale_lich(date, date) from public, anon, authenticated;
grant execute on function public.fn_sale_lich(date, date) to authenticated;

-- YC7.4 bước 5, YC7.4-NT6, NT8, PQ2.SALE, PQ3.SALE, PQ11.SALE, QD7, KT-DB.3.5: như US46, mỗi ngày trong lịch thêm ten_sale.
create or replace function public.fn_sale_chi_tiet_can(p_can_id uuid, p_tu date, p_den date) returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_can public.can%rowtype;
  v_chu public.profiles%rowtype;
  v_toa public.toa_nha%rowtype;
  v_rieng bigint;
  v_mac_dinh bigint;
  v_tron boolean;
  v_dem jsonb;
  v_tong_chu bigint;
  v_tong_ban bigint;
  v_lich jsonb;
  v_dau date;
begin
  if p_tu is null or p_den is null then
    raise exception 'Chưa chọn ngày' using errcode = 'P0001';
  end if;
  if p_den <= p_tu or p_den - p_tu > 31 then
    raise exception 'Khoảng ngày không hợp lệ' using errcode = 'P0001';
  end if;
  if p_can_id is null or p_can_id not in (select public.my_shared_can_ids()) then
    return jsonb_build_object('khong_con_quyen', true, 'ly_do', public.ly_do_mat_quyen_can(v_nguoi, p_can_id));
  end if;

  select * into v_can from public.can where id = p_can_id;
  select * into v_chu from public.profiles where id = v_can.nguoi_giu;
  select * into v_toa from public.toa_nha where id = v_can.toa_nha_id;
  select m.muc into v_rieng from public.muc_cong m where m.sale_id = v_nguoi and m.can_id = p_can_id;
  select coalesce(cd.muc_cong_mac_dinh, 0), coalesce(cd.lam_tron_50k, false) into v_mac_dinh, v_tron
  from (select 1) x left join public.cai_dat_rieng cd on cd.nguoi_id = v_nguoi;

  -- QT2.1, QT5.4: mỗi đêm từ p_tu tới trước p_den; tổng chỉ có khi mọi đêm có giá.
  select jsonb_agg(jsonb_build_object('ngay', d.dem, 'gia_chu', d.chu, 'gia_ban', d.ban) order by d.dem),
         case when count(d.chu) = p_den - p_tu then sum(d.chu)::bigint end,
         case when count(d.ban) = p_den - p_tu then sum(d.ban)::bigint end
    into v_dem, v_tong_chu, v_tong_ban
  from (select g::date as dem, public.gia_chu_dem(p_can_id, g::date) as chu, public.gia_ban_dem(v_nguoi, p_can_id, g::date) as ban
        from generate_series(p_tu, p_den - 1, interval '1 day') g) d;

  -- YC7.4 bước 5: 14 ngày từ thứ Hai của tuần có p_tu; ô chỉ 'kin' hay 'trong' (o_lich); tên sale chỉ ở đêm của chính người gọi.
  v_dau := p_tu - (extract(isodow from p_tu)::integer - 1);
  select jsonb_agg(jsonb_build_object('ngay', g::date, 'o', public.o_lich(p_can_id, g::date),
                                      'ten_sale', public.ten_sale_dem(v_nguoi, p_can_id, g::date)) order by g)
    into v_lich
  from generate_series(v_dau, v_dau + 13, interval '1 day') g;

  return jsonb_build_object(
    'khong_con_quyen', false,
    'can_id', v_can.id, 'ma_can', v_can.ma_can, 'ten_toa', v_toa.ten, 'khu_vuc', v_toa.khu_vuc,
    'so_phong_ngu', v_can.so_phong_ngu, 'so_giuong', v_can.so_giuong, 'loai_view', v_can.loai_view,
    'lich_doi_luc', v_can.lich_doi_luc,
    'anh', coalesce((select jsonb_agg(a.duong_dan order by a.thu_tu nulls last, a.tao_luc, a.id)
                     from public.anh_can a where a.can_id = p_can_id), '[]'::jsonb),
    'chu', jsonb_build_object(
      'ten', coalesce(v_chu.ten_hien_thi, v_chu.ten),
      'so_dien_thoai', nullif(btrim(coalesce(v_chu.so_dien_thoai, '')), ''),
      'so_can', (select count(*) from public.can c
                 where c.nguoi_giu = v_can.nguoi_giu and c.id in (select public.my_shared_can_ids()))),
    'gio_nhan', to_char(coalesce(v_chu.gio_nhan, '14:00'::time), 'HH24:MI'),
    'gio_tra', to_char(coalesce(v_chu.gio_tra, '12:00'::time), 'HH24:MI'),
    'tu', p_tu, 'den', p_den,
    'dem', coalesce(v_dem, '[]'::jsonb), 'tong_gia_chu', v_tong_chu, 'tong_gia_ban', v_tong_ban,
    'muc_cong', coalesce(v_rieng, v_mac_dinh), 'muc_cong_rieng', v_rieng, 'muc_cong_mac_dinh', v_mac_dinh,
    'lam_tron_50k', v_tron,
    'lich', coalesce(v_lich, '[]'::jsonb));
end $$;
