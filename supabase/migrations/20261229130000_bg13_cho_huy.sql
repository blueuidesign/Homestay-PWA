-- BG13 · Đơn đang chờ hủy (Tùng chốt 29/12/2026, YC5-H18): khóa sửa và thu tiền tới khi có trả lời; quá 7 ngày không trả
-- lời thì lời xin hết hạn; bên kia đã xóa tài khoản thì bên còn lại được hủy. Chỉ thêm, không sửa migration cũ.

create or replace function public.dang_cho_huy(b public.booking) returns boolean
language sql stable set search_path = ''
as $$
  select b.trang_thai <> 'da_huy' and b.huy_xin_boi is not null and b.huy_tra_loi is null
         and b.huy_xin_luc > now() - interval '7 days'
$$;
revoke execute on function public.dang_cho_huy(public.booking) from public, anon, authenticated;

create or replace function public.fn_tinh_trang_huy(p_booking_id uuid) returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v record;
  v_hai_ben boolean;
  v_tinh_trang text;
begin
  select * into v from public.khoa_booking_hai_ben(p_booking_id, false);
  v_hai_ben := (v.b).sale_id is not null and v.loai_can = 'co_lich' and v.chu_id <> (v.b).sale_id;
  v_tinh_trang := case
    when (v.b).trang_thai = 'da_huy' then 'da_huy'
    when (v.b).huy_tra_loi = 'tu_choi' then 'bi_tu_choi'
    when public.dang_cho_huy(v.b) then 'cho_dong_y'
    else 'hieu_luc' end;
  return jsonb_build_object(
    'huy_thang', v_hai_ben and v_tinh_trang <> 'da_huy' and exists (
                   select 1 from public.profiles p where p.da_xoa_luc is not null
                     and p.id = case when v_nguoi = v.chu_id then (v.b).sale_id else v.chu_id end),
    'tinh_trang', v_tinh_trang,
    'xin_huy_duoc', v_hai_ben and v_tinh_trang = 'hieu_luc',
    'toi_xin', (v.b).huy_xin_boi is not distinct from v_nguoi,
    'tra_loi_duoc', v_hai_ben and v_tinh_trang = 'cho_dong_y' and (v.b).huy_xin_boi <> v_nguoi,
    'ten_nguoi_xin', (select coalesce(p.ten_hien_thi, p.ten) from public.profiles p where p.id = (v.b).huy_xin_boi));
end $$;

create or replace function public.fn_xin_huy(p_booking_id uuid) returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v record;
begin
  select * into v from public.khoa_booking_hai_ben(p_booking_id, true);
  -- YC5.8-NT6: khách lẻ chủ nhà xóa thẳng (YC5.7); căn tự nhập không có bên kia.
  if (v.b).sale_id is null or v.loai_can <> 'co_lich' or v.chu_id = (v.b).sale_id then
    raise exception 'Đặt phòng này không cần xin hủy' using errcode = 'P0001';
  end if;
  if (v.b).trang_thai = 'da_huy' then
    raise exception 'Đặt phòng đã hủy' using errcode = 'P0001';
  end if;
  -- Bên kia đã xóa tài khoản thì không ai trả lời được: hủy luôn, ghi bên kia là người trả lời.
  if exists (select 1 from public.profiles p where p.da_xoa_luc is not null
             and p.id = case when v_nguoi = v.chu_id then (v.b).sale_id else v.chu_id end) then
    update public.booking
       set huy_xin_boi = v_nguoi, huy_xin_luc = now(), huy_tra_loi = 'dong_y', huy_tra_loi_luc = now(),
           huy_tra_loi_boi = case when v_nguoi = v.chu_id then (v.b).sale_id else v.chu_id end, trang_thai = 'da_huy'
     where id = p_booking_id;
    update public.can set lich_doi_luc = now() where id = (v.b).can_id;
    return;
  end if;
  if (v.b).huy_tra_loi = 'tu_choi' then
    raise exception 'Lời xin hủy đã bị từ chối, không xin hủy lại được.' using errcode = 'P0001';
  end if;
  if public.dang_cho_huy(v.b) then
    raise exception 'Đã có lời xin hủy đang chờ bên kia trả lời' using errcode = 'P0001';
  end if;

  update public.booking set huy_xin_boi = v_nguoi, huy_xin_luc = now() where id = p_booking_id;

  insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
  select case when v_nguoi = v.chu_id then (v.b).sale_id else v.chu_id end, 'xin_huy',
         jsonb_build_object('ten_nguoi_xin', coalesce(p.ten_hien_thi, p.ten), 'ten_toa', v.ten_toa, 'ma_can', v.ma_can,
                            'ngay_nhan', (v.b).ngay_nhan, 'ngay_tra', (v.b).ngay_tra),
         'booking', p_booking_id
  from public.profiles p where p.id = v_nguoi;
end $$;

create or replace function public.fn_tra_loi_huy(p_booking_id uuid, p_dong_y boolean) returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v record;
begin
  select * into v from public.khoa_booking_hai_ben(p_booking_id, true);
  if p_dong_y is null then
    raise exception 'Chọn đồng ý hay không đồng ý' using errcode = 'P0001';
  end if;
  if (v.b).trang_thai = 'da_huy' or (v.b).huy_xin_boi is null or (v.b).huy_tra_loi is not null then
    raise exception 'Không có lời xin hủy đang chờ trả lời' using errcode = 'P0001';
  end if;
  if not public.dang_cho_huy(v.b) then
    raise exception 'Lời xin hủy đã hết hạn sau 7 ngày' using errcode = 'P0001';
  end if;
  -- YC5.8-NT4
  if (v.b).huy_xin_boi = v_nguoi then
    raise exception 'Người xin hủy không tự đồng ý được. Bên kia phải trả lời.' using errcode = 'P0001';
  end if;

  update public.booking
     set huy_tra_loi = case when p_dong_y then 'dong_y' else 'tu_choi' end,
         huy_tra_loi_boi = v_nguoi, huy_tra_loi_luc = now(),
         trang_thai = case when p_dong_y then 'da_huy' else trang_thai end
   where id = p_booking_id;
  if p_dong_y then
    update public.can set lich_doi_luc = now() where id = (v.b).can_id;
  end if;

  insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
  select (v.b).huy_xin_boi, 'tra_loi_huy',
         jsonb_build_object('ten_nguoi_tra_loi', coalesce(p.ten_hien_thi, p.ten), 'dong_y', p_dong_y, 'ten_toa', v.ten_toa,
                            'ma_can', v.ma_can, 'ngay_nhan', (v.b).ngay_nhan, 'ngay_tra', (v.b).ngay_tra),
         'booking', p_booking_id
  from public.profiles p where p.id = v_nguoi;
end $$;

create or replace function public.khoa_booking_cua_chu(p_booking_id uuid)
returns public.booking
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_b public.booking%rowtype;
begin
  select b.* into v_b from public.booking b join public.can c on c.id = b.can_id
  where b.id = p_booking_id and c.nguoi_giu = public.can_dang_nhap()
  for update of b;
  if not found then
    raise exception 'Không tìm thấy đặt phòng' using errcode = '42501';
  end if;
  if v_b.trang_thai = 'da_huy' then
    raise exception 'Đặt phòng này không còn' using errcode = 'P0001';
  end if;
  if v_b.trang_thai_tien is null then
    raise exception 'Đặt phòng này không có trạng thái tiền' using errcode = 'P0001';
  end if;
  if public.dang_cho_huy(v_b) then
    raise exception 'Đặt phòng đang chờ trả lời xin hủy, chưa sửa hay thu tiền được.' using errcode = 'P0001';
  end if;
  return v_b;
end $$;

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
