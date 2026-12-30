-- US70 · Số khách tối đa thay cho số giường (YC3.1, YC3.4, YC3.5, glossary "Số khách tối đa"; Tùng 30/12/2026).
-- Thêm hai cột vào can, các hàm đọc và ghi căn thêm hai trường. Cột so_giuong và các trường cũ giữ nguyên để không mất dữ liệu
-- đã nhập và để app bản cũ còn trong máy người dùng vẫn chạy. Lệnh tạo căn chỉ thêm tham số có mặc định ở cuối.

alter table public.can
  add column nguoi_lon smallint,
  add column tre_em smallint,
  add constraint can_nguoi_lon_check check (nguoi_lon between 1 and 50),
  add constraint can_tre_em_check check (tre_em between 0 and 50);

-- YC3.2 Luật kiểm, QT5.5: câu từ chối khi số khách sai. Hàm nội bộ, app không gọi.
create function public.kiem_so_khach(p_nguoi_lon integer, p_tre_em integer) returns void
language plpgsql immutable set search_path = ''
as $$
begin
  if p_nguoi_lon is not null and p_nguoi_lon not between 1 and 50 then
    raise exception 'Số người lớn từ 1 đến 50' using errcode = 'P0001';
  end if;
  if p_tre_em is not null and p_tre_em not between 0 and 50 then
    raise exception 'Số trẻ em từ 0 đến 50' using errcode = 'P0001';
  end if;
end $$;
revoke execute on function public.kiem_so_khach(integer, integer) from public, anon, authenticated;

-- YC3.1 bước 10, YC8.2: "4 người lớn, 2 trẻ em"; phần chưa nhập hay bằng 0 thì bỏ, bỏ hết thì null. Hàm nội bộ.
create function public.chu_so_khach(p_nguoi_lon smallint, p_tre_em smallint) returns text
language sql immutable set search_path = ''
as $$
  select nullif(concat_ws(', ', case when p_nguoi_lon > 0 then p_nguoi_lon || ' người lớn' end,
                                case when p_tre_em > 0 then p_tre_em || ' trẻ em' end), '')
$$;
revoke execute on function public.chu_so_khach(smallint, smallint) from public, anon, authenticated;

-- YC3.1, PQ3.CHU, HV5: như US14, thêm hai cột ở cuối.
create or replace view public.v_can_cua_toi with (security_invoker = true) as
  select c.id, c.ma_can, c.so_phong_ngu, c.so_giuong, c.loai_view, tn.ten as ten_toa, c.tao_luc,
         (c.tao_luc > now() - interval '24 hours') as moi_them,
         (select count(*)::int from public.anh_can a where a.can_id = c.id) as so_anh,
         (select a.duong_dan from public.anh_can a where a.can_id = c.id
           order by a.thu_tu nulls last, a.tao_luc limit 1) as anh_dai_dien,
         (select max(b.ngay_tra) from public.booking b
           where b.can_id = c.id and b.trang_thai <> 'da_huy'
             and b.dem @> public.local_today()) as khach_den,
       c.nguoi_lon, c.tre_em
  from public.can c
  left join public.toa_nha tn on tn.id = c.toa_nha_id
  where c.nguoi_giu = (select auth.uid())
    and c.loai = 'co_lich'
    and c.an_luc is null;

-- YC3.2, YC3.4, PQ3.CHU: như US16, thêm số khách tối đa.
drop function public.fn_tao_can(text, integer, uuid, integer, text, uuid, text, uuid[]);
create function public.fn_tao_can(p_ma_can text, p_so_phong_ngu integer, p_client_id uuid, p_so_giuong integer DEFAULT NULL::integer, p_loai_view text DEFAULT NULL::text, p_toa_nha_id uuid DEFAULT NULL::uuid, p_mo_ta text DEFAULT NULL::text, p_anh uuid[] DEFAULT NULL::uuid[], p_nguoi_lon integer DEFAULT NULL::integer, p_tre_em integer DEFAULT NULL::integer)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_ma text := btrim(coalesce(p_ma_can, ''));
  v_view text := nullif(btrim(coalesce(p_loai_view, '')), '');
  v_mo_ta text := nullif(btrim(coalesce(p_mo_ta, '')), '');
  v_id uuid;
begin
  -- QT5.6: gửi lại cùng mã lần gửi thì trả căn đã có, không kiểm lại, không ghi lần hai.
  if p_client_id is not null then
    select id into v_id from public.can where nguoi_giu = v_nguoi and client_id = p_client_id;
    if v_id is not null then return v_id; end if;
  end if;

  if v_ma = '' then
    raise exception 'Mã căn không được trống' using errcode = 'P0001';
  end if;
  if char_length(v_ma) > 50 then
    raise exception 'Mã căn dài quá 50 ký tự' using errcode = 'P0001';
  end if;
  if p_so_phong_ngu is null then
    raise exception 'Cần chọn số phòng ngủ' using errcode = 'P0001';
  end if;
  if p_so_phong_ngu not between 0 and 4 then
    raise exception 'Số phòng ngủ không hợp lệ' using errcode = 'P0001';
  end if;
  if p_so_giuong is not null and p_so_giuong not between 1 and 50 then
    raise exception 'Số giường từ 1 đến 50' using errcode = 'P0001';
  end if;
  perform public.kiem_so_khach(p_nguoi_lon, p_tre_em);
  if v_view is not null and v_view not in ('bien', 'thanh_pho', 'nui') then
    raise exception 'Loại view không hợp lệ' using errcode = 'P0001';
  end if;
  if p_toa_nha_id is not null and not exists (select 1 from public.toa_nha where id = p_toa_nha_id) then
    raise exception 'Không tìm thấy tòa nhà' using errcode = 'P0001';
  end if;
  if v_mo_ta is not null and char_length(v_mo_ta) > 2000 then
    raise exception 'Mô tả dài tối đa 2.000 ký tự' using errcode = 'P0001';
  end if;
  if exists (select 1 from public.can
             where nguoi_giu = v_nguoi and an_luc is null and lower(btrim(ma_can)) = lower(v_ma)) then
    raise exception 'Đã có căn %. Kiểm tra lại mã căn.', v_ma using errcode = 'P0001';
  end if;
  -- YC3.3 Luật kiểm: kiểm ảnh trước khi ghi căn (căn mới chưa có ảnh nào: chỉ nhận ảnh tạm của người gọi).
  perform public.gan_anh_can(null, v_nguoi, p_anh, true);

  begin
    insert into public.can (nguoi_giu, loai, ma_can, so_phong_ngu, so_giuong, nguoi_lon, tre_em, loai_view, toa_nha_id, mo_ta, client_id)
    values (v_nguoi, 'co_lich', v_ma, p_so_phong_ngu, p_so_giuong, p_nguoi_lon, p_tre_em, v_view, p_toa_nha_id, v_mo_ta, p_client_id)
    returning id into v_id;
  exception when unique_violation then
    -- Hai lệnh cùng lúc: cùng mã lần gửi thì trả căn của lệnh trước; trùng mã căn thì câu của Luật kiểm.
    if p_client_id is not null then
      select id into v_id from public.can where nguoi_giu = v_nguoi and client_id = p_client_id;
      if v_id is not null then return v_id; end if;
    end if;
    raise exception 'Đã có căn %. Kiểm tra lại mã căn.', v_ma using errcode = 'P0001';
  end;

  perform public.gan_anh_can(v_id, v_nguoi, p_anh);
  return v_id;
end $$;
revoke execute on function public.fn_tao_can(text, integer, uuid, integer, text, uuid, text, uuid[], integer, integer) from public, anon, authenticated;
grant execute on function public.fn_tao_can(text, integer, uuid, integer, text, uuid, text, uuid[], integer, integer) to authenticated;

-- YC3.5, PQ3.CHU: như US18, thêm số khách tối đa.
create or replace function public.fn_sua_can(p_can_id uuid, p_sua jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_sua jsonb := coalesce(p_sua, '{}'::jsonb);
  v_can public.can%rowtype;
  v_ma text;
  v_so_pn int;
  v_so_giuong int;
  v_nguoi_lon int;
  v_tre_em int;
  v_view text;
  v_toa uuid;
  v_mo_ta text;
  v_anh uuid[];
begin
  if jsonb_typeof(v_sua) <> 'object' then
    raise exception 'Dữ liệu sửa căn không hợp lệ' using errcode = 'P0001';
  end if;

  -- Khóa căn trước khi kiểm (YC3 Dữ liệu): lệnh ẩn căn chạy cùng lúc phải chờ.
  select * into v_can from public.can
  where id = p_can_id and nguoi_giu = v_nguoi and an_luc is null
  for update;
  if not found then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;

  v_ma := v_can.ma_can;
  v_so_pn := v_can.so_phong_ngu;
  v_so_giuong := v_can.so_giuong;
  v_nguoi_lon := v_can.nguoi_lon;
  v_tre_em := v_can.tre_em;
  v_view := v_can.loai_view;
  v_toa := v_can.toa_nha_id;
  v_mo_ta := v_can.mo_ta;

  if v_sua ? 'ma_can' then
    v_ma := btrim(coalesce(v_sua ->> 'ma_can', ''));
    if v_ma = '' then
      raise exception 'Mã căn không được trống' using errcode = 'P0001';
    end if;
    if char_length(v_ma) > 50 then
      raise exception 'Mã căn dài quá 50 ký tự' using errcode = 'P0001';
    end if;
  end if;

  if v_sua ? 'so_phong_ngu' then
    if jsonb_typeof(v_sua -> 'so_phong_ngu') = 'null' then
      raise exception 'Cần chọn số phòng ngủ' using errcode = 'P0001';
    end if;
    if coalesce(v_sua ->> 'so_phong_ngu', '') !~ '^\d{1,2}$' then
      raise exception 'Số phòng ngủ không hợp lệ' using errcode = 'P0001';
    end if;
    v_so_pn := (v_sua ->> 'so_phong_ngu')::int;
    if v_so_pn not between 0 and 4 then
      raise exception 'Số phòng ngủ không hợp lệ' using errcode = 'P0001';
    end if;
  end if;

  -- YC3.5 bước 38: xóa trống ô số giường là bỏ số giường.
  if v_sua ? 'so_giuong' then
    if jsonb_typeof(v_sua -> 'so_giuong') = 'null' then
      v_so_giuong := null;
    elsif coalesce(v_sua ->> 'so_giuong', '') !~ '^\d{1,2}$' then
      raise exception 'Số giường từ 1 đến 50' using errcode = 'P0001';
    else
      v_so_giuong := (v_sua ->> 'so_giuong')::int;
      if v_so_giuong not between 1 and 50 then
        raise exception 'Số giường từ 1 đến 50' using errcode = 'P0001';
      end if;
    end if;
  end if;

  -- YC3.5 bước 38: xóa trống ô người lớn hay trẻ em là bỏ số đó.
  if v_sua ? 'nguoi_lon' then
    if coalesce(v_sua ->> 'nguoi_lon', '1') !~ '^\d{1,2}$' then
      raise exception 'Số người lớn từ 1 đến 50' using errcode = 'P0001';
    end if;
    v_nguoi_lon := (v_sua ->> 'nguoi_lon')::int;
  end if;
  if v_sua ? 'tre_em' then
    if coalesce(v_sua ->> 'tre_em', '0') !~ '^\d{1,2}$' then
      raise exception 'Số trẻ em từ 0 đến 50' using errcode = 'P0001';
    end if;
    v_tre_em := (v_sua ->> 'tre_em')::int;
  end if;
  perform public.kiem_so_khach(v_nguoi_lon, v_tre_em);

  if v_sua ? 'loai_view' then
    v_view := nullif(btrim(coalesce(v_sua ->> 'loai_view', '')), '');
    if v_view is not null and v_view not in ('bien', 'thanh_pho', 'nui') then
      raise exception 'Loại view không hợp lệ' using errcode = 'P0001';
    end if;
  end if;

  if v_sua ? 'toa_nha_id' then
    if nullif(v_sua ->> 'toa_nha_id', '') is null then
      v_toa := null;
    else
      if (v_sua ->> 'toa_nha_id') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
        raise exception 'Không tìm thấy tòa nhà' using errcode = 'P0001';
      end if;
      v_toa := (v_sua ->> 'toa_nha_id')::uuid;
      if not exists (select 1 from public.toa_nha where id = v_toa) then
        raise exception 'Không tìm thấy tòa nhà' using errcode = 'P0001';
      end if;
    end if;
  end if;

  if v_sua ? 'mo_ta' then
    v_mo_ta := nullif(btrim(coalesce(v_sua ->> 'mo_ta', '')), '');
    if v_mo_ta is not null and char_length(v_mo_ta) > 2000 then
      raise exception 'Mô tả dài tối đa 2.000 ký tự' using errcode = 'P0001';
    end if;
  end if;

  if v_sua ? 'anh' then
    if jsonb_typeof(v_sua -> 'anh') = 'null' then
      v_anh := '{}';
    elsif jsonb_typeof(v_sua -> 'anh') <> 'array'
          or exists (select 1 from jsonb_array_elements(v_sua -> 'anh') e
                     where jsonb_typeof(e) <> 'string'
                        or (e #>> '{}') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$') then
      raise exception 'Danh sách ảnh không hợp lệ' using errcode = 'P0001';
    else
      select coalesce(array_agg((e #>> '{}')::uuid order by i), '{}') into v_anh
      from jsonb_array_elements(v_sua -> 'anh') with ordinality as x (e, i);
    end if;
  end if;

  -- YC3 Quy tắc "Mã căn không trùng": trùng căn chưa ẩn khác của mình thì từ chối.
  if v_sua ? 'ma_can' and exists (
       select 1 from public.can
       where nguoi_giu = v_nguoi and an_luc is null and id <> v_can.id and lower(btrim(ma_can)) = lower(v_ma)) then
    raise exception 'Đã có căn %. Kiểm tra lại mã căn.', v_ma using errcode = 'P0001';
  end if;
  -- YC3.3 Luật kiểm: kiểm ảnh trước khi ghi căn.
  if v_anh is not null then
    perform public.gan_anh_can(v_can.id, v_nguoi, v_anh, true);
  end if;

  begin
    update public.can
    set ma_can = v_ma, so_phong_ngu = v_so_pn, so_giuong = v_so_giuong, nguoi_lon = v_nguoi_lon, tre_em = v_tre_em, loai_view = v_view,
        toa_nha_id = v_toa, mo_ta = v_mo_ta
    where id = v_can.id;
  exception when unique_violation then
    raise exception 'Đã có căn %. Kiểm tra lại mã căn.', v_ma using errcode = 'P0001';
  end;

  if v_anh is not null then
    perform public.gan_anh_can(v_can.id, v_nguoi, v_anh);
  end if;
end $$;

-- YC10.3, QT6.4: như US56, thêm số khách tối đa.
drop function public.fn_tao_can_tu_nhap(text, text, text, integer, uuid, uuid, text, integer, bigint, bigint, uuid[]);
create function public.fn_tao_can_tu_nhap(p_chu_can_ten text, p_chu_can_sdt text, p_ma_can text, p_so_phong_ngu integer, p_client_id uuid, p_toa_nha_id uuid DEFAULT NULL::uuid, p_loai_view text DEFAULT NULL::text, p_so_giuong integer DEFAULT NULL::integer, p_gia_chu_thuong bigint DEFAULT NULL::bigint, p_gia_chu_cuoi_tuan bigint DEFAULT NULL::bigint, p_anh uuid[] DEFAULT NULL::uuid[], p_nguoi_lon integer DEFAULT NULL::integer, p_tre_em integer DEFAULT NULL::integer)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_view text := nullif(btrim(coalesce(p_loai_view, '')), '');
  v_id uuid;
begin
  if not exists (select 1 from public.profiles p where p.id = v_nguoi and p.vai_chon = 'sale' and p.da_xoa_luc is null) then
    raise exception 'Chỉ sale thêm được căn tự nhập' using errcode = '42501';
  end if;
  if p_client_id is not null then
    select id into v_id from public.can where nguoi_giu = v_nguoi and client_id = p_client_id;
    if v_id is not null then return v_id; end if;
  end if;

  perform public.kiem_can_tu_nhap(v_nguoi, null, p_chu_can_ten, p_chu_can_sdt, p_ma_can, p_so_phong_ngu, p_toa_nha_id,
                                  v_view, p_so_giuong, p_gia_chu_thuong, p_gia_chu_cuoi_tuan,
                                  array['chu_can_ten', 'chu_can_sdt', 'ma_can', 'so_phong_ngu']);
  perform public.kiem_so_khach(p_nguoi_lon, p_tre_em);
  perform public.gan_anh_can(null, v_nguoi, p_anh, true);

  begin
    insert into public.can (nguoi_giu, loai, ma_can, so_phong_ngu, so_giuong, nguoi_lon, tre_em, loai_view, toa_nha_id, chu_can_ten, chu_can_sdt,
                            gia_chu_thuong, gia_chu_cuoi_tuan, client_id)
    values (v_nguoi, 'tu_nhap', btrim(p_ma_can), p_so_phong_ngu, p_so_giuong, p_nguoi_lon, p_tre_em, v_view, p_toa_nha_id, btrim(p_chu_can_ten),
            btrim(p_chu_can_sdt), p_gia_chu_thuong, p_gia_chu_cuoi_tuan, p_client_id)
    returning id into v_id;
  exception when unique_violation then
    if p_client_id is not null then
      select id into v_id from public.can where nguoi_giu = v_nguoi and client_id = p_client_id;
      if v_id is not null then return v_id; end if;
    end if;
    raise exception 'Đã có căn tự nhập % ở tòa này. Kiểm tra lại mã căn.', btrim(p_ma_can) using errcode = 'P0001';
  end;

  perform public.gan_anh_can(v_id, v_nguoi, p_anh);
  return v_id;
end $$;
revoke execute on function public.fn_tao_can_tu_nhap(text, text, text, integer, uuid, uuid, text, integer, bigint, bigint, uuid[], integer, integer) from public, anon, authenticated;
grant execute on function public.fn_tao_can_tu_nhap(text, text, text, integer, uuid, uuid, text, integer, bigint, bigint, uuid[], integer, integer) to authenticated;

-- YC10.3 bước 12: như BG12, thêm số khách tối đa.
create or replace function public.fn_sua_can_tu_nhap(p_can_id uuid, p_sua jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_sua jsonb := coalesce(p_sua, '{}'::jsonb);
  v_can public.can%rowtype;
  v_anh uuid[];
  v_so text;
begin
  if jsonb_typeof(v_sua) <> 'object' then
    raise exception 'Dữ liệu sửa căn không hợp lệ' using errcode = 'P0001';
  end if;
  select * into v_can from public.can
  where id = p_can_id and nguoi_giu = v_nguoi and loai = 'tu_nhap' and an_luc is null
  for update;
  if not found then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;

  -- Số nguyên trong jsonb: sai dạng thì P0001.
  if exists (select 1 from jsonb_each(v_sua) e
             where e.key in ('so_phong_ngu', 'so_giuong', 'nguoi_lon', 'tre_em', 'gia_chu_thuong', 'gia_chu_cuoi_tuan')
               and jsonb_typeof(e.value) <> 'null' and (e.value #>> '{}') !~ '^\d{1,10}$') then
    raise exception 'Số không hợp lệ' using errcode = 'P0001';
  end if;
  if v_sua ? 'toa_nha_id' and nullif(v_sua ->> 'toa_nha_id', '') is not null
     and (v_sua ->> 'toa_nha_id') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
    raise exception 'Không tìm thấy tòa nhà' using errcode = 'P0001';
  end if;

  if v_sua ? 'chu_can_ten' then v_can.chu_can_ten := btrim(coalesce(v_sua ->> 'chu_can_ten', '')); end if;
  if v_sua ? 'chu_can_sdt' then v_can.chu_can_sdt := nullif(btrim(coalesce(v_sua ->> 'chu_can_sdt', '')), ''); end if;
  if v_sua ? 'ma_can' then v_can.ma_can := btrim(coalesce(v_sua ->> 'ma_can', '')); end if;
  if v_sua ? 'toa_nha_id' then v_can.toa_nha_id := nullif(v_sua ->> 'toa_nha_id', '')::uuid; end if;
  if v_sua ? 'so_phong_ngu' then v_can.so_phong_ngu := (v_sua ->> 'so_phong_ngu')::int; end if;
  if v_sua ? 'so_giuong' then v_can.so_giuong := (v_sua ->> 'so_giuong')::int; end if;
  if v_sua ? 'nguoi_lon' then v_can.nguoi_lon := (v_sua ->> 'nguoi_lon')::int; end if;
  if v_sua ? 'tre_em' then v_can.tre_em := (v_sua ->> 'tre_em')::int; end if;
  perform public.kiem_so_khach(v_can.nguoi_lon, v_can.tre_em);
  if v_sua ? 'loai_view' then v_can.loai_view := nullif(btrim(coalesce(v_sua ->> 'loai_view', '')), ''); end if;
  if v_sua ? 'gia_chu_thuong' then v_can.gia_chu_thuong := (v_sua ->> 'gia_chu_thuong')::bigint; end if;
  if v_sua ? 'gia_chu_cuoi_tuan' then v_can.gia_chu_cuoi_tuan := (v_sua ->> 'gia_chu_cuoi_tuan')::bigint; end if;
  if v_sua ? 'anh' then
    if jsonb_typeof(v_sua -> 'anh') = 'null' then
      v_anh := '{}';
    elsif jsonb_typeof(v_sua -> 'anh') <> 'array'
          or exists (select 1 from jsonb_array_elements(v_sua -> 'anh') e
                     where jsonb_typeof(e) <> 'string'
                        or (e #>> '{}') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$') then
      raise exception 'Danh sách ảnh không hợp lệ' using errcode = 'P0001';
    else
      select coalesce(array_agg((e #>> '{}')::uuid order by i), '{}') into v_anh
      from jsonb_array_elements(v_sua -> 'anh') with ordinality as x (e, i);
    end if;
  end if;

  perform public.kiem_can_tu_nhap(v_nguoi, v_can.id, v_can.chu_can_ten, v_can.chu_can_sdt, v_can.ma_can, v_can.so_phong_ngu,
                                  v_can.toa_nha_id, v_can.loai_view, v_can.so_giuong, v_can.gia_chu_thuong,
                                  v_can.gia_chu_cuoi_tuan,
                                  array(select k from jsonb_object_keys(v_sua) k where k in ('chu_can_ten', 'ma_can', 'so_phong_ngu')));
  if v_anh is not null then
    perform public.gan_anh_can(v_can.id, v_nguoi, v_anh, true);
  end if;

  begin
    update public.can
    set chu_can_ten = v_can.chu_can_ten, chu_can_sdt = v_can.chu_can_sdt, ma_can = v_can.ma_can,
        toa_nha_id = v_can.toa_nha_id, so_phong_ngu = v_can.so_phong_ngu, so_giuong = v_can.so_giuong,
        nguoi_lon = v_can.nguoi_lon, tre_em = v_can.tre_em,
        loai_view = v_can.loai_view, gia_chu_thuong = v_can.gia_chu_thuong, gia_chu_cuoi_tuan = v_can.gia_chu_cuoi_tuan
    where id = v_can.id;
  exception when unique_violation then
    raise exception 'Đã có căn tự nhập % ở tòa này. Kiểm tra lại mã căn.', v_can.ma_can using errcode = 'P0001';
  end;

  if v_anh is not null then
    perform public.gan_anh_can(v_can.id, v_nguoi, v_anh);
  end if;
end $$;

-- YC10.4, PQ14.SALE: như BG12, thêm số khách tối đa.
create or replace function public.fn_can_tu_nhap(p_can_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_kq jsonb;
begin
  select jsonb_build_object(
           'can_id', c.id, 'ma_can', c.ma_can, 'toa_nha_id', c.toa_nha_id, 'ten_toa', tn.ten,
           'so_phong_ngu', c.so_phong_ngu, 'so_giuong', c.so_giuong, 'nguoi_lon', c.nguoi_lon, 'tre_em', c.tre_em, 'loai_view', c.loai_view,
           'chu_can_ten', c.chu_can_ten, 'chu_can_sdt', c.chu_can_sdt,
           'gia_chu_thuong', c.gia_chu_thuong, 'gia_chu_cuoi_tuan', c.gia_chu_cuoi_tuan,
           'anh', coalesce((select jsonb_agg(jsonb_build_object('id', a.id, 'duong_dan', a.duong_dan) order by a.thu_tu, a.id)
                            from public.anh_can a where a.can_id = c.id), '[]'::jsonb),
           'dat_phong', coalesce((select jsonb_agg(jsonb_build_object(
                                     'id', b.id, 'ngay_nhan', b.ngay_nhan, 'ngay_tra', b.ngay_tra,
                                     'tra_chu', b.tien_phong, 'thu_khach', r.tien_thu_khach, 'sua_luc', b.sua_luc)
                                     order by b.ngay_nhan, b.id)
                                  from public.booking b
                                  left join public.booking_rieng r on r.booking_id = b.id and r.nguoi_id = v_nguoi
                                  where b.can_id = c.id and b.trang_thai <> 'da_huy'), '[]'::jsonb))
    into v_kq
  from public.can c
  left join public.toa_nha tn on tn.id = c.toa_nha_id
  where c.id = p_can_id and c.nguoi_giu = v_nguoi and c.loai = 'tu_nhap' and c.an_luc is null;
  if v_kq is null then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;
  return v_kq;
end $$;

-- YC10.2: như US54, thêm số khách tối đa.
create or replace function public.fn_chi_tiet_can_cua_toi(p_can_id uuid, p_tu date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_can public.can%rowtype;
  v_toa text;
begin
  select * into v_can from public.can
  where id = p_can_id and nguoi_giu = v_nguoi and loai = 'co_lich' and an_luc is null;
  if not found then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;
  if p_tu is null then
    raise exception 'Chưa chọn ngày' using errcode = 'P0001';
  end if;
  select tn.ten into v_toa from public.toa_nha tn where tn.id = v_can.toa_nha_id;
  return jsonb_build_object(
    'can_id', v_can.id, 'ma_can', v_can.ma_can, 'ten_toa', v_toa, 'so_phong_ngu', v_can.so_phong_ngu,
    'so_giuong', v_can.so_giuong, 'nguoi_lon', v_can.nguoi_lon, 'tre_em', v_can.tre_em, 'loai_view', v_can.loai_view,
    'anh', coalesce((select jsonb_agg(a.duong_dan order by a.thu_tu nulls last, a.tao_luc)
                     from public.anh_can a where a.can_id = v_can.id), '[]'::jsonb),
    'dem', (select jsonb_agg(jsonb_build_object('ngay', d.dem, 'o', public.o_lich(v_can.id, d.dem),
                                                'gia', public.gia_chu_dem(v_can.id, d.dem)) order by d.dem)
            from (select g::date as dem from generate_series(p_tu, p_tu + 6, interval '1 day') g) d)
  );
end $$;

-- YC10.2, PQ3.SALE: như US55, thêm số khách tối đa.
create or replace function public.fn_chi_tiet_chu_nha(p_ket_noi_id uuid, p_ngay date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_ngay date := coalesce(p_ngay, public.local_today());
  v_k public.ket_noi%rowtype;
  v_chu public.profiles%rowtype;
begin
  select * into v_k from public.ket_noi
  where id = p_ket_noi_id and sale_id = v_nguoi and trang_thai in ('da_ket_noi', 'chu_ngung');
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
end $$;

-- YC7.4, PQ2.SALE, PQ3.SALE: như BG18, thêm số khách tối đa.
create or replace function public.fn_sale_chi_tiet_can(p_can_id uuid, p_tu date, p_den date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $$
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
    'so_phong_ngu', v_can.so_phong_ngu, 'so_giuong', v_can.so_giuong, 'nguoi_lon', v_can.nguoi_lon, 'tre_em', v_can.tre_em, 'loai_view', v_can.loai_view,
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

-- YC6.3, QD8 (không giá): như US40, thêm số khách tối đa.
create or replace function public.fn_xem_link_moi(p_ma text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $$
declare
  v_nguoi uuid := auth.uid();
  v_dia_chi text;
  v_phut timestamptz := date_trunc('minute', now());
  v_so integer;
  v_link public.link_moi;
  v_tt text;
  v_vai text;
  v_can uuid[];
  v_kq jsonb;
begin
  begin
    v_dia_chi := nullif(btrim(split_part(current_setting('request.headers', true)::jsonb ->> 'x-forwarded-for', ',', 1)), '');
  exception when others then
    v_dia_chi := null;
  end;
  v_dia_chi := coalesce(v_dia_chi, 'khong-ro');
  insert into public.xem_link_dem as d (dia_chi, phut, so) values (v_dia_chi, v_phut, 1)
  on conflict (dia_chi, phut) do update set so = d.so + 1
  returning d.so into v_so;
  if v_so > 30 then
    raise exception 'Mở link quá nhiều lần. Thử lại sau một phút.' using errcode = 'P0001';
  end if;
  delete from public.xem_link_dem where dia_chi = v_dia_chi and phut < v_phut - interval '10 minutes';

  select l.* into v_link from public.link_moi l where l.ma = coalesce(p_ma, '');
  v_tt := public.trang_thai_link_moi(v_link);
  if v_tt <> 'hop_le' then
    return jsonb_build_object('trang_thai', v_tt);
  end if;

  v_can := array(select public.can_cua_link(v_link));
  select p.vai_chon into v_vai from public.profiles p where p.id = v_nguoi;
  select jsonb_build_object(
           'trang_thai', 'hop_le',
           'loai', v_link.loai,
           'ten_chu', coalesce(chu.ten_hien_thi, chu.ten),
           'so_can', cardinality(v_can),
           'can', coalesce((
             select jsonb_agg(jsonb_build_object(
                      'ma_can', c.ma_can, 'so_phong_ngu', c.so_phong_ngu, 'so_giuong', c.so_giuong, 'nguoi_lon', c.nguoi_lon, 'tre_em', c.tre_em, 'loai_view', c.loai_view,
                      'ten_toa', tn.ten,
                      'anh', (select a.duong_dan from public.anh_can a where a.can_id = c.id order by a.thu_tu nulls last, a.tao_luc limit 1))
                    order by coalesce(tn.ten, ''), c.ma_can)
             from public.can c left join public.toa_nha tn on tn.id = c.toa_nha_id
             where c.id = any (v_can)), '[]'::jsonb),
           'da_them', v_nguoi is not null and exists (
             select 1 from public.ket_noi k
             where k.chu_id = v_link.chu_id and k.sale_id = v_nguoi and k.trang_thai = 'da_ket_noi'
               and (k.pham_vi = 'tat_ca'
                    or not exists (select 1 from unnest(v_can) x
                                   where not exists (select 1 from public.ket_noi_can kc
                                                     where kc.ket_noi_id = k.id and kc.can_id = x)))),
           'cua_minh', v_nguoi is not null and v_nguoi = v_link.chu_id,
           'sai_vai', v_nguoi is not null and v_nguoi <> v_link.chu_id and v_vai is not distinct from 'chu_nha')
  into v_kq
  from public.profiles chu where chu.id = v_link.chu_id;
  return v_kq;
end $$;

-- YC8.2, PQ17, QT5.4: như US48, tin ghi số khách tối đa thay số giường.
create or replace function public.fn_soan_tin_gui_khach(p_can_ids uuid[], p_tu date, p_den date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_so_dem integer;
  v_khoang text;
  v_ds jsonb;
begin
  perform public.kiem_lenh_gui_khach(v_nguoi, p_can_ids, p_tu, p_den);
  v_so_dem := p_den - p_tu;
  v_khoang := to_char(p_tu, 'DD/MM') || ' → ' || to_char(p_den, 'DD/MM') || ' (' || v_so_dem || ' đêm)';

  with ds as (
    select x.id, x.thu_tu, c.ma_can, tn.ten as ten_toa, tn.khu_vuc, c.so_phong_ngu, c.so_giuong, c.nguoi_lon, c.tre_em, c.loai_view,
           (select case when count(g.gia) = v_so_dem then sum(g.gia)::bigint end
            from (select public.gia_gui_khach_dem(v_nguoi, x.id, d::date) as gia
                  from generate_series(p_tu, p_den - 1, interval '1 day') d) g) as tong
    from unnest(p_can_ids) with ordinality x(id, thu_tu)
    join public.can c on c.id = x.id
    left join public.toa_nha tn on tn.id = c.toa_nha_id
  ), chu as (
    select ds.*,
           concat_ws(' · ',
             concat_ws(' ', nullif(btrim(ds.ten_toa), ''), ds.ma_can),
             case when ds.so_phong_ngu = 0 then 'Studio' when ds.so_phong_ngu is not null then ds.so_phong_ngu || 'PN' end,
             public.chu_so_khach(ds.nguoi_lon, ds.tre_em))
           || coalesce(', ' || nullif(concat_ws(' ',
                case when nullif(btrim(ds.loai_view), '') is not null then 'view ' ||
                  case btrim(ds.loai_view) when 'bien' then 'biển' when 'thanh_pho' then 'thành phố' when 'nui' then 'núi'
                    else lower(btrim(ds.loai_view)) end end,
                nullif(btrim(ds.khu_vuc), '')), ''), '')
           || chr(10) || v_khoang
           || case when ds.tong is null then '. Giá: hỏi lại'
                   else ': ' || replace(to_char(ds.tong, 'FM999,999,999,999'), ',', '.') || 'đ' end as chu
    from ds
  )
  select jsonb_agg(jsonb_build_object(
           'can_id', chu.id, 'ma_can', chu.ma_can, 'ten_toa', chu.ten_toa,
           'so_phong_ngu', chu.so_phong_ngu, 'so_giuong', chu.so_giuong, 'nguoi_lon', chu.nguoi_lon, 'tre_em', chu.tre_em,
           'chu', chu.chu,
           'so_anh', (select count(*) from public.anh_can a where a.can_id = chu.id),
           'anh', coalesce((select jsonb_agg(a.duong_dan order by a.thu_tu nulls last, a.tao_luc, a.id)
                            from (select * from public.anh_can a where a.can_id = chu.id
                                  order by a.thu_tu nulls last, a.tao_luc, a.id limit 10) a), '[]'::jsonb),
           'tong_gia_ban', chu.tong) order by chu.thu_tu)
    into v_ds
  from chu;

  return jsonb_build_object(
    'tu', p_tu, 'den', p_den, 'so_dem', v_so_dem,
    'mau_tin', coalesce(
      (select nullif(btrim(cd.mau_tin), '') from public.cai_dat_rieng cd where cd.nguoi_id = v_nguoi),
      'Em gửi anh chị [Số căn] căn còn trống [Ngày] ([Số đêm]):' || chr(10) || '[Danh sách căn]' || chr(10)
      || 'Anh chị ưng căn nào báo em giữ phòng nhé.'),
    'ten_sale', (select coalesce(p.ten_hien_thi, p.ten) from public.profiles p where p.id = v_nguoi),
    'can', coalesce(v_ds, '[]'::jsonb));
end $$;

-- YC10.1, PQ2.SALE, PQ3.SALE: như US55, thêm số khách tối đa. Đổi kiểu trả về nên bỏ rồi tạo lại.
drop function public.fn_tab_can_sale();
create function public.fn_tab_can_sale()
 RETURNS TABLE(nhom text, can_id uuid, ma_can text, ten_toa text, so_phong_ngu smallint, so_giuong smallint, loai_view text, khach_den date, ket_noi_id uuid, chu_id uuid, ten_chu text, chu_da_xoa_tai_khoan boolean, cap_nhat_luc timestamp with time zone, chu_can_ten text, chu_ngung boolean, nguoi_lon smallint, tre_em smallint)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $$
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
         k.id, k.chu_id, chu.ten_hien_thi, false, n.cap_nhat, null::text, false, n.nguoi_lon, n.tre_em
  from nguon n
  join public.ket_noi k on k.chu_id = n.nguoi_giu and k.sale_id = v_nguoi and k.trang_thai = 'da_ket_noi'
  join public.profiles chu on chu.id = k.chu_id
  left join public.toa_nha tn on tn.id = n.toa_nha_id
  union all
  -- Chủ đã xóa tài khoản (QD13) hay đã ngừng cho xem (YC10-H1): tên và cờ, không gì khác.
  select 'nguon', null::uuid, null::text, null::text, null::smallint, null::smallint, null::text, null::date,
         k.id, k.chu_id, chu.ten_hien_thi, (chu.da_xoa_luc is not null), null::timestamptz, null::text,
         (k.trang_thai = 'chu_ngung'), null::smallint, null::smallint
  from public.ket_noi k
  join public.profiles chu on chu.id = k.chu_id
  where k.sale_id = v_nguoi
    and (k.trang_thai = 'chu_ngung' or (k.trang_thai = 'da_ket_noi' and chu.da_xoa_luc is not null));
end $$;
revoke execute on function public.fn_tab_can_sale() from public, anon, authenticated;
grant execute on function public.fn_tab_can_sale() to authenticated;

-- YC7.1, PQ4.SALE, PQ11.SALE, QD11: như BG18, thêm số khách tối đa cho bộ lọc. Đổi kiểu trả về nên bỏ rồi tạo lại.
drop function public.fn_sale_lich(date, date);
create function public.fn_sale_lich(p_tu date, p_den date)
 RETURNS TABLE(can_id uuid, nhom text, ma_can text, ten_toa text, ten_chu text, so_phong_ngu smallint, loai_view text, lich_doi_luc timestamp with time zone, so_ban integer, dem date, o text, gia_ban bigint, ten_sale text, nguoi_lon smallint, tre_em smallint)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $$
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
    select c.id, c.nguoi_giu, c.ma_can, c.so_phong_ngu, c.loai_view, c.lich_doi_luc, c.chu_can_ten, c.toa_nha_id, c.nguoi_lon, c.tre_em,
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
         case when ds.nhom = 'nguon' then public.ten_sale_dem(v_nguoi, ds.id, d.dem) end,
         ds.nguoi_lon, ds.tre_em
  from ds
  join public.profiles chu on chu.id = ds.nguoi_giu
  left join public.toa_nha tn on tn.id = ds.toa_nha_id
  cross join lateral (select g::date as dem from generate_series(p_tu, p_den - 1, interval '1 day') g) d
  order by case ds.nhom when 'cua_toi' then 0 when 'nguon' then 1 else 2 end, ds.ma_can, ds.id, d.dem;
end $$
;
revoke execute on function public.fn_sale_lich(date, date) from public, anon, authenticated;
grant execute on function public.fn_sale_lich(date, date) to authenticated;
