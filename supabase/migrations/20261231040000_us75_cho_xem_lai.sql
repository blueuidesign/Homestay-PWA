-- US75 · Cho sale đã ngừng xem lại (YC6.2 bước 8, QD31). Chỉ chủ nhà mở lại được kết nối mình đã ngừng.
-- Trước đây sale bị ngừng bấm "Bỏ khỏi danh sách" thì kết nối sang 'sale_bo', mất dấu chủ đã ngừng: mở link mời cũ là nối lại
-- được, vào nhóm là thấy lại căn. Từ nay kết nối giữ 'chu_ngung', chỉ ẩn dòng ở phía sale (sale_an). Chỉ thêm, không sửa migration cũ.

-- YC10.2-NT6, PQ17.SALE: sale đã bỏ dòng của chủ đã ngừng khỏi danh sách của mình. Chỉ có nghĩa khi trang_thai = 'chu_ngung'.
alter table public.ket_noi add column sale_an boolean not null default false;

-- Dòng cũ: bỏ nguồn thì ngung_luc và sua_luc ghi cùng lúc; ngừng rồi mới bỏ dòng thì ngung_luc là lúc chủ ngừng, sớm hơn sua_luc.
update public.ket_noi set trang_thai = 'chu_ngung', sale_an = true
where trang_thai = 'sale_bo' and ngung_luc < sua_luc;

-- YC10.1 bước 10, YC10.2-NT6, YC6.2-NT11, YC10-H1, PQ17.SALE, PQ23.SALE, QD13, QD31: sale bỏ dòng chủ đã xóa tài khoản (kết nối
-- sang 'sale_bo') hay chủ đã ngừng cho xem (giữ 'chu_ngung', chỉ ẩn dòng). Thay hàm của US55.
create or replace function public.fn_sale_bo_dong_chu(p_ket_noi_id uuid) returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_k public.ket_noi%rowtype;
begin
  select * into v_k from public.ket_noi where id = p_ket_noi_id and sale_id = v_nguoi for update;
  if not found then
    raise exception 'Không tìm thấy chủ nhà' using errcode = '42501';
  end if;
  if v_k.trang_thai not in ('da_ket_noi', 'chu_ngung') or v_k.sale_an then
    raise exception 'Chủ nhà này không còn ở nguồn phòng' using errcode = 'P0001';
  end if;
  if v_k.trang_thai = 'chu_ngung' then
    update public.ket_noi set sale_an = true, sua_luc = now() where id = v_k.id;
    return;
  end if;
  if not exists (select 1 from public.profiles p where p.id = v_k.chu_id and p.da_xoa_luc is not null) then
    raise exception 'Chỉ bỏ được dòng của chủ nhà đã xóa tài khoản' using errcode = 'P0001';
  end if;
  update public.ket_noi set trang_thai = 'sale_bo', ngung_luc = coalesce(ngung_luc, now()), sua_luc = now()
  where id = v_k.id;
end $$;

-- YC6.2 bước 8, YC6.2-NT10, NT11, NT12, QD31, PQ17.CHU, PQ19: chủ mở lại kết nối mình đã ngừng. Phạm vi căn và "Tình trạng cọc"
-- giữ như trước lúc ngừng; sale nhận thông báo như khi chủ đồng ý (YC6.8). Bấm lần hai không báo lần hai.
-- Nguồn của nhóm (YC14) không tự bật lại theo.
create or replace function public.fn_cho_xem_lai(p_ket_noi_id uuid) returns text
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_k public.ket_noi%rowtype;
begin
  select * into v_k from public.ket_noi where id = p_ket_noi_id and chu_id = v_nguoi for update;
  if not found then
    raise exception 'Không tìm thấy sale' using errcode = '42501';
  end if;
  if v_k.trang_thai = 'da_ket_noi' then
    return 'da_ket_noi';
  end if;
  if v_k.trang_thai <> 'chu_ngung' then
    raise exception 'Sale này đã tự bỏ lịch của bạn. Gửi link mời để kết nối lại.' using errcode = 'P0001';
  end if;
  if exists (select 1 from public.profiles p where p.id = v_k.sale_id and p.da_xoa_luc is not null) then
    raise exception 'Sale này đã xóa tài khoản' using errcode = 'P0001';
  end if;
  update public.ket_noi set trang_thai = 'da_ket_noi', ngung_luc = null, sale_an = false, sua_luc = now() where id = v_k.id;
  perform public.ghi_thong_bao_dong_y(v_nguoi, v_k.sale_id, v_k.id);
  return 'da_ket_noi';
end $$;
revoke execute on function public.fn_cho_xem_lai(uuid) from public, anon;
grant execute on function public.fn_cho_xem_lai(uuid) to authenticated;

-- YC10.2-NT6, YC10.2-NT7: sale đã bỏ dòng chủ ngừng thì không mở lại chi tiết chủ đó được.
CREATE OR REPLACE FUNCTION public.fn_chi_tiet_chu_nha(p_ket_noi_id uuid, p_ngay date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_ngay date := coalesce(p_ngay, public.local_today());
  v_k public.ket_noi%rowtype;
  v_chu public.profiles%rowtype;
begin
  select * into v_k from public.ket_noi
  where id = p_ket_noi_id and sale_id = v_nguoi and trang_thai in ('da_ket_noi', 'chu_ngung') and not sale_an;
  if not found then
    raise exception 'Không tìm thấy chủ nhà' using errcode = '42501';
  end if;
  select * into v_chu from public.profiles where id = v_k.chu_id;
  if v_k.trang_thai = 'chu_ngung' or v_chu.da_xoa_luc is not null then
    return jsonb_build_object(
      'trang_thai', 'khong_con_quyen',
      'ly_do', case when v_k.trang_thai = 'chu_ngung' then 'chu_ngung' else 'chu_xoa_tai_khoan' end,
      'ket_noi_id', v_k.id, 'chu_id', v_k.chu_id, 'ten_chu', coalesce(v_chu.ten_hien_thi, v_chu.ten));
  end if;
  return (
    with can_xem as (
      select c.* from public.can c
      where c.nguoi_giu = v_k.chu_id and c.id in (select s from public.my_shared_can_ids() s)
    ),
    ban as (
      select count(*)::int as so,
             coalesce(sum(coalesce(r.tien_thu_khach, b.tien_phong) - b.tien_phong), 0)::bigint as chenh
      from public.booking b
      join public.can c on c.id = b.can_id
      left join public.booking_rieng r on r.booking_id = b.id and r.nguoi_id = v_nguoi
      where c.nguoi_giu = v_k.chu_id and b.sale_id = v_nguoi and b.trang_thai <> 'da_huy'
    )
    select jsonb_build_object(
      'trang_thai', 'da_ket_noi', 'ket_noi_id', v_k.id, 'chu_id', v_k.chu_id,
      'ten_chu', coalesce(v_chu.ten_hien_thi, v_chu.ten), 'so_dien_thoai', v_chu.so_dien_thoai,
      'ket_noi_tu', (v_k.tao_luc at time zone 'Asia/Ho_Chi_Minh')::date,
      'cap_nhat_luc', (select max(cx.lich_doi_luc) from can_xem cx),
      'xem_coc', v_k.xem_coc,
      'can', coalesce((select jsonb_agg(jsonb_build_object(
                         'can_id', cx.id, 'ma_can', cx.ma_can, 'ten_toa', tn.ten, 'so_phong_ngu', cx.so_phong_ngu,
                         'so_giuong', cx.so_giuong, 'nguoi_lon', cx.nguoi_lon, 'tre_em', cx.tre_em, 'loai_view', cx.loai_view,
                         'gia_dem', public.gia_chu_dem(cx.id, v_ngay)) order by cx.ma_can)
                       from can_xem cx left join public.toa_nha tn on tn.id = cx.toa_nha_id), '[]'::jsonb),
      'so_dat_phong', ban.so, 'tien_chenh', ban.chenh)
    from ban
  );
end $function$;

-- YC10.1, YC10.2-NT6: dòng chủ đã ngừng mà sale đã bỏ thì không hiện nữa.
CREATE OR REPLACE FUNCTION public.fn_tab_can_sale()
 RETURNS TABLE(nhom text, can_id uuid, ma_can text, ten_toa text, so_phong_ngu smallint, so_giuong smallint, loai_view text, khach_den date, ket_noi_id uuid, chu_id uuid, ten_chu text, chu_da_xoa_tai_khoan boolean, cap_nhat_luc timestamp with time zone, chu_can_ten text, chu_ngung boolean, nguoi_lon smallint, tre_em smallint)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_nay date := public.local_today();
begin
  return query
  with nguon as (
    select c.id, c.nguoi_giu, c.ma_can, c.toa_nha_id, c.so_phong_ngu, c.so_giuong, c.loai_view, c.nguoi_lon, c.tre_em,
           max(c.lich_doi_luc) over (partition by c.nguoi_giu) as cap_nhat
    from public.can c
    where c.id in (select s from public.my_shared_can_ids() s)
  )
  select case when c.loai = 'co_lich' then 'cua_toi' else 'tu_nhap' end, c.id, c.ma_can, tn.ten,
         c.so_phong_ngu, c.so_giuong, c.loai_view,
         case when c.loai = 'co_lich' then
           (select max(b.ngay_tra) from public.booking b
             where b.can_id = c.id and b.trang_thai <> 'da_huy' and b.dem @> v_nay) end,
         null::uuid, null::uuid, null::text, null::boolean, null::timestamptz,
         case when c.loai = 'tu_nhap' then c.chu_can_ten end, false, c.nguoi_lon, c.tre_em
  from public.can c
  left join public.toa_nha tn on tn.id = c.toa_nha_id
  where c.nguoi_giu = v_nguoi and c.an_luc is null
  union all
  select 'nguon', n.id, n.ma_can, tn.ten, n.so_phong_ngu, n.so_giuong, n.loai_view, null::date,
         k.id, n.nguoi_giu, chu.ten_hien_thi, false, n.cap_nhat, null::text, false, n.nguoi_lon, n.tre_em
  from nguon n
  left join public.ket_noi k on k.chu_id = n.nguoi_giu and k.sale_id = v_nguoi and k.trang_thai = 'da_ket_noi'
  join public.profiles chu on chu.id = n.nguoi_giu
  left join public.toa_nha tn on tn.id = n.toa_nha_id
  union all
  -- Chủ đã xóa tài khoản (QD13) hay đã ngừng cho xem (YC10-H1): tên và cờ, không gì khác.
  select 'nguon', null::uuid, null::text, null::text, null::smallint, null::smallint, null::text, null::date,
         k.id, k.chu_id, chu.ten_hien_thi, (chu.da_xoa_luc is not null), null::timestamptz, null::text,
         (k.trang_thai = 'chu_ngung'), null::smallint, null::smallint
  from public.ket_noi k
  join public.profiles chu on chu.id = k.chu_id
  where k.sale_id = v_nguoi
    and ((k.trang_thai = 'chu_ngung' and not k.sale_an) or (k.trang_thai = 'da_ket_noi' and chu.da_xoa_luc is not null));
end $function$;

-- YC6.2 bước 1, 8, YC6-H16, PQ17.CHU, PQ23.CHU: thêm cột cho_xem_lai (chủ mở lại được dòng này: do chính chủ ngừng, sale còn tài khoản).
-- Đổi kiểu trả về nên xóa rồi tạo lại.
drop function public.fn_ds_sale_cua_toi();
CREATE OR REPLACE FUNCTION public.fn_ds_sale_cua_toi()
 RETURNS TABLE(id uuid, loai text, sale_id uuid, ten text, so_dien_thoai text, nhom text, da_xoa_tai_khoan boolean, xem_coc boolean, so_dat_phong integer, tong_tien_phong bigint, ket_noi_luc timestamp with time zone, ngung_luc timestamp with time zone, cho_xem_lai boolean)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_nguoi uuid := public.can_dang_nhap();
begin
  return query
  with tien as (
    select b.sale_id, count(*)::int as so, coalesce(sum(b.tien_phong), 0)::bigint as tong
    from public.booking b
    join public.can c on c.id = b.can_id
    where c.nguoi_giu = v_nguoi and b.sale_id is not null and b.trang_thai <> 'da_huy'
    group by b.sale_id
  )
  select k.id, 'ket_noi'::text, k.sale_id, coalesce(p.ten_hien_thi, p.ten),
         case when p.da_xoa_luc is null and k.trang_thai <> 'sale_bo' and not k.sale_an then p.so_dien_thoai end,
         case k.trang_thai when 'da_ket_noi' then 'da_ket_noi' when 'chua_ket_noi' then 'chua_ket_noi' else 'da_ngung' end,
         (p.da_xoa_luc is not null),
         case when k.trang_thai = 'da_ket_noi' then k.xem_coc end,
         coalesce(t.so, 0), coalesce(t.tong, 0::bigint), k.tao_luc, k.ngung_luc,
         (k.trang_thai = 'chu_ngung' and p.da_xoa_luc is null)
  from public.ket_noi k
  join public.profiles p on p.id = k.sale_id
  left join tien t on t.sale_id = k.sale_id
  where k.chu_id = v_nguoi
  union all
  select s.id, 'them_tay'::text, null::uuid, s.ten, s.so_dien_thoai, 'chua_ket_noi'::text, false, null::boolean,
         0, 0::bigint, null::timestamptz, null::timestamptz, false
  from public.sale_them_tay s
  where s.chu_id = v_nguoi;
end $function$;
revoke execute on function public.fn_ds_sale_cua_toi() from public, anon;
grant execute on function public.fn_ds_sale_cua_toi() to authenticated;
