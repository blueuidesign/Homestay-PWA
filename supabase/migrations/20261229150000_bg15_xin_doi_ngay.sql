-- BG15 · Chủ nhà đổi ngày đặt phòng có sale phải được sale đồng ý (Tùng chốt 29/12/2026, YC5-H23). Lời xin giữ tạm các đêm
-- mới, hết hạn sau 7 ngày; đặt phòng cũ giữ nguyên tới khi sale đồng ý và nhập giá bán mới. Chỉ thêm.
create table public.doi_ngay (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.booking(id) on delete cascade,
  can_id uuid not null references public.can(id) on delete cascade,
  ngay_nhan date not null,
  ngay_tra date not null,
  tien_phong bigint not null check (tien_phong >= 0),
  tien_dem bigint[] not null,
  trang_thai text not null default 'cho' check (trang_thai in ('cho', 'dong_y', 'tu_choi', 'rut', 'het_han')),
  gui_luc timestamptz not null default clock_timestamp(),
  han_luc timestamptz not null default now() + interval '7 days',
  tra_loi_luc timestamptz,
  check (ngay_tra > ngay_nhan)
);
create unique index doi_ngay_mot_loi_cho on public.doi_ngay (booking_id) where trang_thai = 'cho';
create index doi_ngay_can on public.doi_ngay (can_id) where trang_thai = 'cho';
alter table public.doi_ngay enable row level security;
revoke all on public.doi_ngay from anon, authenticated;

-- Lời xin còn hiệu lực: đang chờ, chưa quá hạn, đặt phòng chưa hủy.
create function public.dang_cho_doi_ngay(p_booking_id uuid) returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.doi_ngay d join public.booking b on b.id = d.booking_id
                 where d.booking_id = p_booking_id and d.trang_thai = 'cho' and d.han_luc > now() and b.trang_thai <> 'da_huy')
$$;
create function public.dem_dang_giu(p_can_id uuid, p_dem date) returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.doi_ngay d join public.booking b on b.id = d.booking_id
                 where d.can_id = p_can_id and d.trang_thai = 'cho' and d.han_luc > now() and b.trang_thai <> 'da_huy'
                   and daterange(d.ngay_nhan, d.ngay_tra) @> p_dem)
$$;
revoke execute on function public.dang_cho_doi_ngay(uuid), public.dem_dang_giu(uuid, date) from public, anon, authenticated;

-- QD6: đêm đang giữ cho một lời xin thì đặt phòng khác không ghi vào được, kể cả chủ nhà.
create function public.tg_booking_dem_dang_giu() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  perform 1 from public.can where id = new.can_id for no key update;
  if exists (select 1 from public.doi_ngay d join public.booking b on b.id = d.booking_id
             where d.can_id = new.can_id and d.booking_id <> new.id and d.trang_thai = 'cho' and d.han_luc > now()
               and b.trang_thai <> 'da_huy' and daterange(d.ngay_nhan, d.ngay_tra) && daterange(new.ngay_nhan, new.ngay_tra)) then
    raise exception 'Đêm này đang giữ cho một lời xin đổi ngày' using errcode = 'exclusion_violation';
  end if;
  return new;
end $$;
revoke execute on function public.tg_booking_dem_dang_giu() from public, anon, authenticated;
create trigger booking_dem_dang_giu
  before insert or update of can_id, ngay_nhan, ngay_tra on public.booking
  for each row when (new.trang_thai <> 'da_huy')
  execute function public.tg_booking_dem_dang_giu();

create or replace function public.o_lich(p_can_id uuid, p_dem date) returns text
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := auth.uid();
  v_can public.can%rowtype;
  v_kin boolean;
begin
  select * into v_can from public.can where id = p_can_id;
  if not found or v_nguoi is null then
    return null;
  end if;
  select exists (
    select 1 from public.booking b
    where b.can_id = p_can_id and b.trang_thai <> 'da_huy' and b.dem @> p_dem
  ) or public.dem_dang_giu(p_can_id, p_dem) into v_kin;
  if v_can.loai = 'tu_nhap' then
    if v_can.nguoi_giu <> v_nguoi then
      return null;
    end if;
    return case when v_kin then 'ban' else 'chua_biet' end;
  end if;
  if v_can.nguoi_giu = v_nguoi or p_can_id in (select public.my_shared_can_ids()) then
    return case when v_kin then 'kin' else 'trong' end;
  end if;
  return null;
end $$;

create or replace function public.can_tim(p_nguoi uuid, p_tu date, p_den date, p_pn smallint[], p_toa uuid[], p_view text[])
returns table (
  can_id uuid, nhom text, ma_can text, toa_nha_id uuid, ten_toa text, ten_chu text, so_phong_ngu smallint, loai_view text,
  lich_doi_luc timestamptz, tong_gia_chu bigint, tong_gia_ban bigint
)
language sql stable security definer set search_path = ''
as $$
  with ds as (
    select c.*,
           case when c.nguoi_giu = p_nguoi and c.loai = 'co_lich' then 'cua_toi'
                when c.nguoi_giu = p_nguoi then 'tu_nhap'
                else 'nguon' end as nhom
    from public.can c
    where c.an_luc is null
      and (c.nguoi_giu = p_nguoi or c.id in (select public.my_shared_can_ids()))
      and (p_pn is null or c.so_phong_ngu = any (p_pn) or (4 = any (p_pn) and c.so_phong_ngu >= 4))
      and (p_toa is null or c.toa_nha_id = any (p_toa))
      and (p_view is null or public.ma_view(c.loai_view) = any (p_view))
      and not exists (select 1 from public.booking b
                      where b.can_id = c.id and b.trang_thai <> 'da_huy' and b.dem && daterange(p_tu, p_den))
      and not exists (select 1 from generate_series(p_tu, p_den - 1, interval '1 day') g where public.dem_dang_giu(c.id, g::date))
  ),
  gia as (
    select ds.id,
           case when count(public.gia_chu_dem(ds.id, d)) = p_den - p_tu then sum(public.gia_chu_dem(ds.id, d)) end as chu,
           case when count(public.gia_ban_dem(p_nguoi, ds.id, d)) = p_den - p_tu
                then sum(public.gia_ban_dem(p_nguoi, ds.id, d)) end as ban
    from ds
    cross join lateral (select g::date as d from generate_series(p_tu, p_den - 1, interval '1 day') g) n
    where ds.nhom <> 'tu_nhap'
    group by ds.id
  )
  select ds.id, ds.nhom, ds.ma_can, ds.toa_nha_id, tn.ten,
         case ds.nhom when 'nguon' then chu.ten_hien_thi when 'tu_nhap' then ds.chu_can_ten end,
         ds.so_phong_ngu, ds.loai_view,
         case when ds.nhom = 'nguon' then ds.lich_doi_luc end,
         gia.chu::bigint,
         case ds.nhom when 'cua_toi' then gia.chu::bigint when 'nguon' then gia.ban::bigint end
  from ds
  join public.profiles chu on chu.id = ds.nguoi_giu
  left join public.toa_nha tn on tn.id = ds.toa_nha_id
  left join gia on gia.id = ds.id
$$;

create or replace function public.fn_gui_yeu_cau(p_can_id uuid, p_ngay_nhan date, p_ngay_tra date, p_loi_nhan text, p_client_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_id uuid;
  v_ly_do text;
  v_loi_nhan text := nullif(btrim(coalesce(p_loi_nhan, '')), '');
  v_kin text;
  v_thieu date;
  v_chu bigint[];
  v_ban bigint[];
  v_can public.can%rowtype;
begin
  -- QT5.6: cùng mã lần gửi của người gọi đã có yêu cầu thì trả yêu cầu đó.
  if p_client_id is not null then
    select y.id into v_id from public.yeu_cau_dat_phong y where y.sale_id = v_nguoi and y.client_id = p_client_id;
    if v_id is not null then
      if exists (select 1 from public.yeu_cau_dat_phong y where y.id = v_id
                 and (y.can_id, y.ngay_nhan, y.ngay_tra, y.loi_nhan) is distinct from (p_can_id, p_ngay_nhan, p_ngay_tra, v_loi_nhan)) then
        raise exception 'Yêu cầu trước đã gửi cho chủ nhà rồi. Phần vừa sửa chưa được gửi.' using errcode = 'P0001';
      end if;
      return public.yeu_cau_cho_sale(v_id);
    end if;
  end if;

  -- PQ10.SALE, KT-DB.3.3, QD13: chỉ căn trong my_shared_can_ids(); bị ngừng, chủ xóa tài khoản thì kèm lý do.
  if p_can_id is null or p_can_id not in (select public.my_shared_can_ids()) then
    v_ly_do := public.ly_do_mat_quyen_can(v_nguoi, p_can_id);
    if v_ly_do = 'Chủ nhà đã xóa tài khoản' then
      raise exception 'Không gửi được yêu cầu. Chủ nhà đã xóa tài khoản trên Home247.' using errcode = '42501';
    elsif v_ly_do is not null then
      raise exception 'Không gửi được yêu cầu. Chủ nhà đã ngừng chia sẻ lịch.' using errcode = '42501';
    end if;
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;

  -- YC9.1 Luật kiểm, YC9-H1.
  if p_ngay_nhan is null or p_ngay_tra is null then
    raise exception 'Chưa chọn ngày' using errcode = 'P0001';
  end if;
  if p_ngay_nhan < public.local_today() then
    raise exception 'Ngày nhận đã qua' using errcode = 'P0001';
  end if;
  if p_ngay_tra <= p_ngay_nhan then
    raise exception 'Ngày trả phải sau ngày nhận' using errcode = 'P0001';
  end if;
  if p_ngay_tra - p_ngay_nhan > 365 then
    raise exception 'Một đặt phòng dài tối đa 365 đêm' using errcode = 'P0001';
  end if;
  if char_length(v_loi_nhan) > 500 then
    raise exception 'Lời nhắn tối đa 500 ký tự' using errcode = '22023';
  end if;

  -- QT1.4, QD6: khóa căn (cùng khóa của lệnh ghi đặt phòng) rồi mới kiểm đêm kín.
  select * into v_can from public.can where id = p_can_id and an_luc is null for no key update;
  if not found then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;
  select string_agg(g::date::text, ',' order by g) into v_kin
  from generate_series(p_ngay_nhan, p_ngay_tra - 1, interval '1 day') g
  where public.dem_dang_giu(p_can_id, g::date) or exists (select 1 from public.booking b
                where b.can_id = p_can_id and b.trang_thai <> 'da_huy' and b.dem @> g::date);
  if v_kin is not null then
    raise exception 'Căn này đã được đặt rồi' using errcode = 'P0001', detail = v_kin;
  end if;

  -- YC9 "Giá chốt lúc gửi", YC9-H2, QT2.1: database tính giá từng đêm; đêm chưa có giá thì từ chối.
  select array_agg(public.gia_chu_dem(p_can_id, g::date) order by g),
         array_agg(public.gia_ban_dem(v_nguoi, p_can_id, g::date) order by g),
         min(g::date) filter (where public.gia_chu_dem(p_can_id, g::date) is null)
    into v_chu, v_ban, v_thieu
  from generate_series(p_ngay_nhan, p_ngay_tra - 1, interval '1 day') g;
  if v_thieu is not null then
    raise exception 'Căn chưa có giá cho đêm %. Nhắn chủ nhà để hỏi giá.', to_char(v_thieu, 'DD/MM') using errcode = 'P0001';
  end if;

  insert into public.yeu_cau_dat_phong (can_id, sale_id, ngay_nhan, ngay_tra, loi_nhan, gia_chu_dem, trang_thai,
                                        gui_luc, han_luc, client_id)
  values (p_can_id, v_nguoi, p_ngay_nhan, p_ngay_tra, v_loi_nhan, v_chu, 'cho', now(), now() + interval '14 days', p_client_id)
  on conflict (sale_id, client_id) do nothing
  returning id into v_id;
  if v_id is null then
    -- QT5.6: lần gửi cùng mã chạy song song đã ghi trước.
    select y.id into v_id from public.yeu_cau_dat_phong y where y.sale_id = v_nguoi and y.client_id = p_client_id;
    if exists (select 1 from public.yeu_cau_dat_phong y where y.id = v_id
               and (y.can_id, y.ngay_nhan, y.ngay_tra, y.loi_nhan) is distinct from (p_can_id, p_ngay_nhan, p_ngay_tra, v_loi_nhan)) then
      raise exception 'Yêu cầu trước đã gửi cho chủ nhà rồi. Phần vừa sửa chưa được gửi.' using errcode = 'P0001';
    end if;
    return public.yeu_cau_cho_sale(v_id);
  end if;

  -- QD11: giá bán là phần riêng của sale.
  insert into public.yeu_cau_rieng (yeu_cau_id, sale_id, gia_ban_dem) values (v_id, v_nguoi, v_ban);

  -- YC12 "Sale gửi yêu cầu đặt phòng", PQ19: báo chủ căn; chỉ giá chủ, không giá bán.
  if public.thong_bao_bat(v_can.nguoi_giu, 'yeu_cau_moi') then
    insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
    select v_can.nguoi_giu, 'yeu_cau_moi',
           jsonb_build_object('ten_sale', coalesce(s.ten_hien_thi, s.ten), 'ten_toa', t.ten, 'ma_can', v_can.ma_can,
                              'ngay_nhan', p_ngay_nhan, 'ngay_tra', p_ngay_tra, 'so_dem', p_ngay_tra - p_ngay_nhan,
                              'tong_gia_chu', (select sum(x)::bigint from unnest(v_chu) x)),
           'yeu_cau', v_id
    from public.profiles s
    left join public.toa_nha t on t.id = v_can.toa_nha_id
    where s.id = v_nguoi;
  end if;

  return public.yeu_cau_cho_sale(v_id);
end $function$;

create or replace function public.fn_sua_booking(p_booking_id uuid, p_sua_luc timestamp with time zone, p_can_id uuid, p_ngay_nhan date, p_ngay_tra date, p_tien_phong bigint DEFAULT NULL::bigint, p_trang_thai_tien text DEFAULT NULL::text, p_tien_coc bigint DEFAULT NULL::bigint, p_ten_khach text DEFAULT NULL::text, p_sdt_khach text DEFAULT NULL::text, p_so_khach integer DEFAULT NULL::integer, p_gio_nhan time without time zone DEFAULT NULL::time without time zone, p_gio_tra time without time zone DEFAULT NULL::time without time zone, p_ghi_chu text DEFAULT NULL::text)
 RETURNS timestamp with time zone
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_b public.booking%rowtype;
  v_r public.booking_rieng%rowtype;
  v_k record;
  v_ten text;
  v_sdt text;
  v_gio_nhan time;
  v_gio_tra time;
  v_doi_tien_dem boolean;
  v_tien_dem bigint[];
  v_moi timestamptz := clock_timestamp();
begin
  -- PQ7.CHU, PQ7.SALE: khóa dòng, chỉ người giữ căn hiện tại.
  select b.* into v_b from public.booking b join public.can c on c.id = b.can_id
  where b.id = p_booking_id and c.nguoi_giu = v_nguoi
  for update of b;
  if not found then
    raise exception 'Không tìm thấy đặt phòng' using errcode = '42501';
  end if;
  if v_b.trang_thai = 'da_huy' then
    raise exception 'Đặt phòng đã hủy, không sửa được' using errcode = 'P0001';
  end if;

  -- PQ7.CHU, Luật kiểm "Căn": căn mới có lịch, của chính người gọi, chưa ẩn.
  if not exists (select 1 from public.can c
                 where c.id = p_can_id and c.nguoi_giu = v_nguoi and c.loai = 'co_lich' and c.an_luc is null) then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;

  -- YC5 Dữ liệu: kiểm như khi ghi.
  select * into v_k from public.kiem_du_lieu_booking(p_ngay_nhan, p_ngay_tra, p_tien_phong, p_trang_thai_tien, p_tien_coc,
                                                     case when v_b.sale_id is null then p_ten_khach end,
                                                     case when v_b.sale_id is null then p_sdt_khach end, p_so_khach, p_ghi_chu);

  -- BG6, QT6.1: đặt phòng đã thanh toán giữ số tiền cọc đã nhận (form không gửi ô cọc ở trạng thái này).
  if v_k.o_trang_thai_tien = 'da_thanh_toan' then
    v_k.o_tien_coc := v_b.tien_coc;
  end if;
  -- YC5-H4, PQ17.CHU, PQ4.SALE: đặt phòng có sale chỉ đổi sang căn sale đó đang được xem.
  if v_b.sale_id is not null and p_can_id <> v_b.can_id and not public.can_chia_se_cho_sale(v_b.sale_id, p_can_id) then
    raise exception 'Sale này không được xem căn này' using errcode = 'P0001';
  end if;

  -- QD11, YC5-H12: đặt phòng có sale thì tên, số khách do sale giữ; chủ nhà chỉ ghi số khách vào phần của mình.
  v_ten := v_k.o_ten_khach;
  v_sdt := v_k.o_sdt_khach;
  v_gio_nhan := coalesce(p_gio_nhan, v_b.gio_nhan, '14:00');
  v_gio_tra := coalesce(p_gio_tra, v_b.gio_tra, '12:00');
  select * into v_r from public.booking_rieng r where r.booking_id = v_b.id and r.nguoi_id = v_nguoi;

  -- QT5.6, YC5.6 bước 28: lệnh không đổi gì (gửi lại sau khi đã lưu) thì trả kết quả, không ghi lần hai.
  if (v_b.can_id, v_b.ngay_nhan, v_b.ngay_tra, v_b.tien_phong, v_b.trang_thai_tien, v_b.tien_coc, v_b.ghi_chu,
      v_b.gio_nhan, v_b.gio_tra, v_r.ten_khach, v_r.sdt_khach, v_r.so_khach)
     is not distinct from
     (p_can_id, p_ngay_nhan, p_ngay_tra, p_tien_phong, v_k.o_trang_thai_tien, v_k.o_tien_coc, v_k.o_ghi_chu,
      v_gio_nhan, v_gio_tra, v_ten, v_sdt, p_so_khach) then
    return v_b.sua_luc;
  end if;

  -- YC5.6 bước 29: đặt phòng đã bị sửa ở máy khác kể từ lúc app đọc.
  if public.dang_cho_huy(v_b) then
    raise exception 'Đặt phòng đang chờ trả lời xin hủy, chưa sửa hay thu tiền được.' using errcode = 'P0001';
  end if;
  -- YC5-H22: đã ở thì không dời ngày nhận ra sau (nếu không thì dời sang tương lai rồi hủy được).
  if public.da_nhan_phong(v_b) and p_ngay_nhan > v_b.ngay_nhan then
    raise exception 'Khách đã nhận phòng nên không dời ngày nhận ra sau được' using errcode = 'P0001';
  end if;
  -- YC5-H23: đơn của sale còn tài khoản thì đổi ngày phải xin; đang chờ thì không đổi ngày, căn, tiền phòng.
  if public.dang_cho_doi_ngay(v_b.id)
     and (p_can_id, p_ngay_nhan, p_ngay_tra, p_tien_phong) is distinct from (v_b.can_id, v_b.ngay_nhan, v_b.ngay_tra, v_b.tien_phong) then
    raise exception 'Đang chờ sale trả lời xin đổi ngày. Rút lời xin rồi mới sửa được.' using errcode = 'P0001';
  end if;
  if v_b.sale_id is not null and (p_ngay_nhan, p_ngay_tra) is distinct from (v_b.ngay_nhan, v_b.ngay_tra)
     and exists (select 1 from public.profiles p where p.id = v_b.sale_id and p.da_xoa_luc is null) then
    raise exception 'Đổi ngày đặt phòng của sale phải được sale đồng ý' using errcode = 'P0001';
  end if;
  if p_sua_luc is distinct from v_b.sua_luc then
    raise exception 'Đặt phòng vừa được sửa ở máy khác. Mở lại để xem bản mới.' using errcode = 'P0001';
  end if;

  -- QT4.2, YC5-H8: không đổi căn, ngày, tiền phòng thì giữ tiền từng đêm cũ; có đổi thì tính lại theo bảng giá các đêm mới.
  v_doi_tien_dem := (p_can_id, p_ngay_nhan, p_ngay_tra, p_tien_phong)
                    is distinct from (v_b.can_id, v_b.ngay_nhan, v_b.ngay_tra, v_b.tien_phong);
  if v_doi_tien_dem then
    v_tien_dem := public.tien_cac_dem(p_can_id, p_ngay_nhan, p_ngay_tra, p_tien_phong);
  end if;

  begin
    -- QD6, QT1.2: ràng buộc booking_khong_trung so dòng mới với các đặt phòng khác, không với chính nó.
    -- YC5-H6: đổi trạng thái tiền thì bỏ trạng thái nhớ để hoàn tác.
    update public.booking
       set can_id = p_can_id, ngay_nhan = p_ngay_nhan, ngay_tra = p_ngay_tra, tien_phong = p_tien_phong,
           trang_thai_tien = v_k.o_trang_thai_tien, tien_coc = v_k.o_tien_coc,
           trang_thai_tien_truoc = case when v_k.o_trang_thai_tien = v_b.trang_thai_tien then v_b.trang_thai_tien_truoc end,
           -- YC5-H20: vẫn đã thanh toán thì giữ số đã thu; vừa chuyển sang đã thanh toán thì đã thu bằng tiền phòng.
           da_thu = case when v_k.o_trang_thai_tien <> 'da_thanh_toan' then null
                         when v_b.trang_thai_tien = 'da_thanh_toan' then coalesce(v_b.da_thu, v_b.tien_phong)
                         else p_tien_phong end,
           ghi_chu = v_k.o_ghi_chu, gio_nhan = v_gio_nhan, gio_tra = v_gio_tra, sua_luc = v_moi
     where id = v_b.id;
  exception
    when exclusion_violation then
      raise exception 'Căn đã có đặt phòng trong những đêm này' using errcode = 'P0001';
  end;

  -- KT-DB.3.10: tiền từng đêm khớp các đêm mới (kiểm lúc commit).
  if v_doi_tien_dem then
    delete from public.booking_dem where booking_id = v_b.id;
    insert into public.booking_dem (booking_id, dem, tien)
    select v_b.id, p_ngay_nhan + (i - 1), v_tien_dem[i]
    from generate_series(1, p_ngay_tra - p_ngay_nhan) i;
  end if;

  -- QD11, PQ9.CHU: phần riêng của chủ nhà; phần riêng của sale (khách, giá bán) giữ nguyên (YC5.6 bước 27).
  if v_r.booking_id is not null then
    update public.booking_rieng set ten_khach = v_ten, sdt_khach = v_sdt, so_khach = p_so_khach
     where booking_id = v_b.id and nguoi_id = v_nguoi;
  elsif v_ten is not null or v_sdt is not null or p_so_khach is not null then
    insert into public.booking_rieng (booking_id, nguoi_id, ten_khach, sdt_khach, so_khach)
    values (v_b.id, v_nguoi, v_ten, v_sdt, p_so_khach);
  end if;

  return v_moi;
end $function$;

create function public.fn_xin_doi_ngay(p_booking_id uuid, p_ngay_nhan date, p_ngay_tra date, p_tien_phong bigint) returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_b public.booking%rowtype;
begin
  select b.* into v_b from public.booking b join public.can c on c.id = b.can_id
  where b.id = p_booking_id and c.nguoi_giu = v_nguoi and c.loai = 'co_lich'
  for update of b;
  if not found then
    raise exception 'Không tìm thấy đặt phòng' using errcode = '42501';
  end if;
  perform 1 from public.can where id = v_b.can_id for no key update;
  if v_b.sale_id is null or v_b.sale_id = v_nguoi
     or not exists (select 1 from public.profiles p where p.id = v_b.sale_id and p.da_xoa_luc is null) then
    raise exception 'Đặt phòng này sửa thẳng được, không cần xin' using errcode = 'P0001';
  end if;
  if v_b.trang_thai = 'da_huy' then
    raise exception 'Đặt phòng đã hủy, không sửa được' using errcode = 'P0001';
  end if;
  if public.dang_cho_huy(v_b) then
    raise exception 'Đặt phòng đang chờ trả lời xin hủy, chưa sửa hay thu tiền được.' using errcode = 'P0001';
  end if;
  if public.dang_cho_doi_ngay(v_b.id) then
    raise exception 'Đã có lời xin đổi ngày đang chờ sale trả lời' using errcode = 'P0001';
  end if;
  if p_ngay_nhan is null or p_ngay_tra is null or p_ngay_tra <= p_ngay_nhan then
    raise exception 'Ngày trả phải sau ngày nhận' using errcode = 'P0001';
  end if;
  if p_ngay_tra - p_ngay_nhan > 365 then
    raise exception 'Một đặt phòng dài tối đa 365 đêm' using errcode = 'P0001';
  end if;
  if (p_ngay_nhan, p_ngay_tra) is not distinct from (v_b.ngay_nhan, v_b.ngay_tra) then
    raise exception 'Ngày chưa đổi' using errcode = 'P0001';
  end if;
  if p_tien_phong is null or p_tien_phong < 0 or p_tien_phong > 100000000000 then
    raise exception 'Tiền phòng không hợp lệ' using errcode = 'P0001';
  end if;
  if public.da_nhan_phong(v_b) and p_ngay_nhan > v_b.ngay_nhan then
    raise exception 'Khách đã nhận phòng nên không dời ngày nhận ra sau được' using errcode = 'P0001';
  end if;
  if exists (select 1 from public.booking b where b.can_id = v_b.can_id and b.id <> v_b.id and b.trang_thai <> 'da_huy'
             and b.dem && daterange(p_ngay_nhan, p_ngay_tra))
     or exists (select 1 from generate_series(p_ngay_nhan, p_ngay_tra - 1, interval '1 day') g
                where public.dem_dang_giu(v_b.can_id, g::date)) then
    raise exception 'Căn đã có đặt phòng trong những đêm này' using errcode = 'P0001';
  end if;

  update public.doi_ngay set trang_thai = 'het_han' where booking_id = v_b.id and trang_thai = 'cho';
  -- QT4.2: tiền từng đêm tính lúc chủ nhà gửi (sale không đọc được bảng giá gốc qua hàm này).
  insert into public.doi_ngay (booking_id, can_id, ngay_nhan, ngay_tra, tien_phong, tien_dem)
  values (v_b.id, v_b.can_id, p_ngay_nhan, p_ngay_tra, p_tien_phong,
          public.tien_cac_dem(v_b.can_id, p_ngay_nhan, p_ngay_tra, p_tien_phong));
  update public.can set lich_doi_luc = now() where id = v_b.can_id;

  insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
  select v_b.sale_id, 'chu_xin_doi_ngay',
         jsonb_build_object('ten_chu', coalesce(p.ten_hien_thi, p.ten), 'ten_toa', t.ten, 'ma_can', c.ma_can,
                            'ngay_nhan_cu', v_b.ngay_nhan, 'ngay_tra_cu', v_b.ngay_tra,
                            'ngay_nhan', p_ngay_nhan, 'ngay_tra', p_ngay_tra),
         'booking', v_b.id
  from public.can c left join public.toa_nha t on t.id = c.toa_nha_id join public.profiles p on p.id = c.nguoi_giu
  where c.id = v_b.can_id;
end $$;

create function public.fn_rut_doi_ngay(p_booking_id uuid) returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_can uuid;
begin
  select b.can_id into v_can from public.booking b join public.can c on c.id = b.can_id
  where b.id = p_booking_id and c.nguoi_giu = v_nguoi
  for update of b;
  if not found then
    raise exception 'Không tìm thấy đặt phòng' using errcode = '42501';
  end if;
  if not public.dang_cho_doi_ngay(p_booking_id) then
    raise exception 'Không có lời xin đổi ngày đang chờ' using errcode = 'P0001';
  end if;
  update public.doi_ngay set trang_thai = 'rut', tra_loi_luc = now() where booking_id = p_booking_id and trang_thai = 'cho';
  update public.can set lich_doi_luc = now() where id = v_can;
end $$;

create function public.fn_tra_loi_doi_ngay(p_booking_id uuid, p_dong_y boolean, p_gia_ban bigint default null) returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_b public.booking%rowtype;
  v_d public.doi_ngay%rowtype;
begin
  select * into v_b from public.booking where id = p_booking_id and sale_id = v_nguoi for update;
  if not found then
    raise exception 'Không tìm thấy đặt phòng' using errcode = '42501';
  end if;
  perform 1 from public.can where id = v_b.can_id for no key update;
  if p_dong_y is null then
    raise exception 'Chọn đồng ý hay không đồng ý' using errcode = 'P0001';
  end if;
  select * into v_d from public.doi_ngay where booking_id = p_booking_id and trang_thai = 'cho' for update;
  if not found or not public.dang_cho_doi_ngay(p_booking_id) then
    raise exception 'Lời xin đổi ngày không còn chờ trả lời' using errcode = 'P0001';
  end if;

  if p_dong_y then
    if p_gia_ban is null or p_gia_ban <= 0 or p_gia_ban > 100000000000 then
      raise exception 'Nhập giá bán cho khách' using errcode = 'P0001';
    end if;
    if public.dang_cho_huy(v_b) then
      raise exception 'Đặt phòng đang chờ trả lời xin hủy' using errcode = 'P0001';
    end if;
    -- YC5-H22: khách đã ở từ lúc gửi lời xin thì không dời ngày nhận ra sau.
    if public.da_nhan_phong(v_b) and v_d.ngay_nhan > v_b.ngay_nhan then
      raise exception 'Khách đã nhận phòng nên không dời ngày nhận ra sau được' using errcode = 'P0001';
    end if;
  end if;

  update public.doi_ngay set trang_thai = case when p_dong_y then 'dong_y' else 'tu_choi' end, tra_loi_luc = now()
   where id = v_d.id;

  if p_dong_y then
    begin
      -- YC5-H20: đã thu đủ thì nhớ số đã thu, phần chênh ghi "Còn thu" hay "Khách trả thừa".
      update public.booking
         set ngay_nhan = v_d.ngay_nhan, ngay_tra = v_d.ngay_tra, tien_phong = v_d.tien_phong,
             da_thu = case when trang_thai_tien = 'da_thanh_toan' then coalesce(da_thu, tien_phong) end,
             sua_luc = clock_timestamp()
       where id = v_b.id;
    exception when exclusion_violation then
      raise exception 'Căn đã có đặt phòng trong những đêm này' using errcode = 'P0001';
    end;
    delete from public.booking_dem where booking_id = v_b.id;
    insert into public.booking_dem (booking_id, dem, tien)
    select v_b.id, v_d.ngay_nhan + (i - 1), v_d.tien_dem[i] from generate_series(1, v_d.ngay_tra - v_d.ngay_nhan) i;
    insert into public.booking_rieng (booking_id, nguoi_id, tien_thu_khach) values (v_b.id, v_nguoi, p_gia_ban)
    on conflict (booking_id, nguoi_id) do update set tien_thu_khach = excluded.tien_thu_khach;
  else
    update public.can set lich_doi_luc = now() where id = v_b.can_id;
  end if;

  insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
  select c.nguoi_giu, 'sale_tra_loi_doi_ngay',
         jsonb_build_object('ten_sale', coalesce(p.ten_hien_thi, p.ten), 'dong_y', p_dong_y, 'ten_toa', t.ten, 'ma_can', c.ma_can,
                            'ngay_nhan', v_d.ngay_nhan, 'ngay_tra', v_d.ngay_tra),
         'booking', v_b.id
  from public.can c left join public.toa_nha t on t.id = c.toa_nha_id join public.profiles p on p.id = v_nguoi
  where c.id = v_b.can_id;
end $$;

-- Lời xin gần nhất cho chủ nhà giữ căn hoặc sale của đặt phòng; không có gì để hiện thì null.
create function public.fn_doi_ngay(p_booking_id uuid) returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_b public.booking%rowtype;
  v_chu uuid;
  v_d public.doi_ngay%rowtype;
  v_tt text;
begin
  select * into v_b from public.booking where id = p_booking_id;
  select nguoi_giu into v_chu from public.can where id = v_b.can_id;
  if v_b.id is null or v_nguoi not in (v_chu, coalesce(v_b.sale_id, v_chu)) then
    raise exception 'Không tìm thấy đặt phòng' using errcode = '42501';
  end if;
  select * into v_d from public.doi_ngay where booking_id = p_booking_id order by gui_luc desc, id limit 1;
  if not found or v_b.trang_thai = 'da_huy' then return null; end if;
  v_tt := case when v_d.trang_thai = 'cho' and v_d.han_luc <= now() then 'het_han' else v_d.trang_thai end;
  if v_tt not in ('cho', 'tu_choi', 'het_han') then return null; end if;
  return jsonb_build_object('tinh_trang', v_tt, 'la_sale', v_nguoi <> v_chu, 'ngay_nhan', v_d.ngay_nhan,
                            'ngay_tra', v_d.ngay_tra, 'tien_phong', v_d.tien_phong, 'han_luc', v_d.han_luc);
end $$;

revoke execute on function public.fn_xin_doi_ngay(uuid, date, date, bigint), public.fn_rut_doi_ngay(uuid),
  public.fn_tra_loi_doi_ngay(uuid, boolean, bigint), public.fn_doi_ngay(uuid) from public, anon, authenticated;
grant execute on function public.fn_xin_doi_ngay(uuid, date, date, bigint), public.fn_rut_doi_ngay(uuid),
  public.fn_tra_loi_doi_ngay(uuid, boolean, bigint), public.fn_doi_ngay(uuid) to authenticated;
