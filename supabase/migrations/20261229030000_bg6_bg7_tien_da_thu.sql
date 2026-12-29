-- BG6, BG7 và hai quy tắc Tùng chốt 29/12/2026 (YC5-H20, YC11-H10). Chỉ thêm, không sửa migration cũ.
-- BG6: sửa đặt phòng đã thu đủ thì không mất tiền cọc. BG7: gửi lại cùng mã với nội dung khác thì báo, không trả lời là đã lưu.
-- YC5-H20: nhớ số đã thu lúc bấm "Đã thu đủ"; chủ nhà tự sửa tiền của chính đặt phòng thì còn thu hay trả thừa tính từ số đó.
-- YC11-H10: "Chưa thu tiền" gồm phần còn thu của đặt phòng đã cọc. Không điền lại dữ liệu cũ: da_thu null là đã thu bằng tiền phòng.
alter table public.booking add column da_thu bigint check (da_thu >= 0);
comment on column public.booking.da_thu is 'YC5-H20: số khách đã trả lúc ghi đã thanh toán; null với đặt phòng chưa thu đủ hoặc ghi trước 29/12/2026 (coi như bằng tiền phòng).';

-- QT6.1, YC5-H20: còn lại, tính lúc đọc, không lưu. Âm là khách trả thừa. Bảng giá đổi không ảnh hưởng (tiền phòng ghi lúc đặt).
create function public.tien_con_lai(p_trang_thai_tien text, p_tien_phong bigint, p_tien_coc bigint, p_da_thu bigint)
returns bigint language sql immutable set search_path = '' as $$
  select case p_trang_thai_tien
           when 'da_thanh_toan' then p_tien_phong - coalesce(p_da_thu, p_tien_phong)
           when 'da_coc' then p_tien_phong - coalesce(p_tien_coc, 0)
           else p_tien_phong end
$$;
revoke execute on function public.tien_con_lai(text, bigint, bigint, bigint) from public, anon, authenticated;

-- BG7, QT5.6: lần gửi lại cùng mã. Nội dung giống đặt phòng đã ghi thì trả mã đặt phòng; khác thì báo lần trước đã lưu gì.
create function public.kiem_gui_lai_booking(p_id uuid, p_can_id uuid, p_ngay_nhan date, p_ngay_tra date, p_tien_phong bigint,
  p_sale_id uuid, p_trang_thai_tien text, p_tien_coc bigint, p_ten_khach text, p_sdt_khach text, p_so_khach integer,
  p_ghi_chu text, p_thu_khach bigint)
returns uuid language plpgsql stable set search_path = '' as $$
declare
  v_b public.booking%rowtype;
  v_r public.booking_rieng%rowtype;
begin
  select * into v_b from public.booking where id = p_id;
  select * into v_r from public.booking_rieng where booking_id = p_id and nguoi_id = v_b.tao_boi;
  if (v_b.can_id, v_b.ngay_nhan, v_b.ngay_tra, v_b.tien_phong, v_b.sale_id, v_b.trang_thai_tien, v_b.tien_coc, v_b.ghi_chu,
      v_r.ten_khach, v_r.sdt_khach, v_r.so_khach, v_r.tien_thu_khach)
     is not distinct from
     (p_can_id, p_ngay_nhan, p_ngay_tra, p_tien_phong, p_sale_id,
      case p_trang_thai_tien when 'da_coc_con_thu' then 'da_coc' else p_trang_thai_tien end,
      case when p_trang_thai_tien = 'da_coc_con_thu' then p_tien_coc end, nullif(btrim(coalesce(p_ghi_chu, '')), ''),
      case when p_sale_id is null then nullif(btrim(coalesce(p_ten_khach, '')), '') end,
      case when p_sale_id is null then nullif(regexp_replace(coalesce(p_sdt_khach, ''), '[[:space:].-]', '', 'g'), '') end,
      p_so_khach, p_thu_khach) then
    return p_id;
  end if;
  raise exception 'Lần bấm trước đã lưu rồi: %, % → %, %đ. Phần vừa sửa chưa được lưu, hãy mở đặt phòng đó để sửa.',
    (select btrim(c.ma_can) from public.can c where c.id = v_b.can_id), to_char(v_b.ngay_nhan, 'DD/MM'), to_char(v_b.ngay_tra, 'DD/MM'),
    replace(to_char(case when p_thu_khach is null then v_b.tien_phong else v_r.tien_thu_khach end, 'FM999,999,999,999,999'), ',', '.')
    using errcode = 'P0001';
end $$;
revoke execute on function public.kiem_gui_lai_booking(uuid, uuid, date, date, bigint, uuid, text, bigint, text, text, integer, text, bigint)
  from public, anon, authenticated;

-- YC5.3, QT5.6, QT6.1, PQ7.CHU: BG7 so nội dung khi gửi lại; YC5-H20 ghi số đã thu.
CREATE OR REPLACE FUNCTION public.fn_tao_booking(p_can_id uuid, p_ngay_nhan date, p_ngay_tra date, p_tien_phong bigint DEFAULT NULL::bigint, p_client_id uuid DEFAULT NULL::uuid, p_sale_id uuid DEFAULT NULL::uuid, p_ten_khach text DEFAULT NULL::text, p_sdt_khach text DEFAULT NULL::text, p_trang_thai_tien text DEFAULT 'chua_coc'::text, p_tien_coc bigint DEFAULT NULL::bigint, p_so_khach integer DEFAULT NULL::integer, p_gio_nhan time without time zone DEFAULT NULL::time without time zone, p_gio_tra time without time zone DEFAULT NULL::time without time zone, p_ghi_chu text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_id uuid := gen_random_uuid();
  v_dem int;
  v_k record;
  v_ten text;
  v_sdt text;
  v_gio_nhan time;
  v_gio_tra time;
  v_tien_dem bigint[];
  v_kn public.ket_noi%rowtype;
begin
  -- QT5.6: gửi lại cùng mã lần gửi thì trả đặt phòng đã có, không ghi lần hai.
  if p_client_id is not null then
    select id into v_id from public.booking where tao_boi = v_nguoi and client_id = p_client_id;
    if v_id is not null then
      return public.kiem_gui_lai_booking(v_id, p_can_id, p_ngay_nhan, p_ngay_tra, p_tien_phong, p_sale_id,
        p_trang_thai_tien, p_tien_coc, p_ten_khach, p_sdt_khach, p_so_khach, p_ghi_chu, null);
    end if;
    v_id := gen_random_uuid();
  end if;

  -- PQ7.CHU, Luật kiểm "Căn": căn có lịch, của chính người gọi, chưa ẩn.
  if not exists (select 1 from public.can c
                 where c.id = p_can_id and c.nguoi_giu = v_nguoi and c.loai = 'co_lich' and c.an_luc is null) then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;

  -- YC5.1-NT6, Luật kiểm "Ngày nhận, ngày trả" (kiểm trước người đặt như US27).
  if p_ngay_nhan is null or p_ngay_tra is null or p_ngay_tra <= p_ngay_nhan then
    raise exception 'Ngày trả phải sau ngày nhận' using errcode = 'P0001';
  end if;
  v_dem := p_ngay_tra - p_ngay_nhan;
  if v_dem > 365 then
    raise exception 'Một đặt phòng dài tối đa 365 đêm' using errcode = 'P0001';
  end if;

  -- YC5.2 bước 6c, Luật kiểm "Người đặt", PQ17.CHU: sale đang kết nối với người gọi và được xem căn này.
  if p_sale_id is not null then
    select * into v_kn from public.ket_noi k
    where k.chu_id = v_nguoi and k.sale_id = p_sale_id and k.trang_thai = 'da_ket_noi';
    if not found then
      raise exception 'Sale này không đang kết nối với bạn' using errcode = 'P0001';
    end if;
    if v_kn.pham_vi <> 'tat_ca'
       and not exists (select 1 from public.ket_noi_can kc where kc.ket_noi_id = v_kn.id and kc.can_id = p_can_id) then
      raise exception 'Sale này không được xem căn này' using errcode = 'P0001';
    end if;
  end if;

  -- YC5 Dữ liệu: kiểm dữ liệu dùng chung cho ghi và sửa.
  -- QD11, YC5-H12: khách của đặt phòng có sale do sale giữ; tên, số gửi kèm không ghi, không kiểm.
  select * into v_k from public.kiem_du_lieu_booking(p_ngay_nhan, p_ngay_tra, p_tien_phong, p_trang_thai_tien, p_tien_coc,
                                                     case when p_sale_id is null then p_ten_khach end,
                                                     case when p_sale_id is null then p_sdt_khach end, p_so_khach, p_ghi_chu);
  v_ten := v_k.o_ten_khach;
  v_sdt := v_k.o_sdt_khach;

  -- YC5.2-NT11: không gửi giờ thì lấy cài đặt của chủ nhà lúc lưu (mặc định 14:00, 12:00).
  select coalesce(p_gio_nhan, p.gio_nhan, '14:00'), coalesce(p_gio_tra, p.gio_tra, '12:00')
    into v_gio_nhan, v_gio_tra
  from public.profiles p where p.id = v_nguoi;
  v_gio_nhan := coalesce(v_gio_nhan, p_gio_nhan, '14:00');
  v_gio_tra := coalesce(v_gio_tra, p_gio_tra, '12:00');

  -- QT4.2: tiền từng đêm theo bảng giá lúc ghi.
  v_tien_dem := public.tien_cac_dem(p_can_id, p_ngay_nhan, p_ngay_tra, p_tien_phong);

  begin
    -- QD6: ràng buộc booking_khong_trung chặn trùng đêm. KT-DB.3.10: tiền từng đêm ghi cùng câu lệnh với đặt phòng.
    with b as (
      insert into public.booking (id, can_id, ngay_nhan, ngay_tra, nguon, sale_id, tao_boi, tien_phong,
                                  trang_thai_tien, tien_coc, da_thu, client_id, ghi_chu, gio_nhan, gio_tra)
      values (v_id, p_can_id, p_ngay_nhan, p_ngay_tra, 'chu_ghi', p_sale_id, v_nguoi, p_tien_phong,
              v_k.o_trang_thai_tien, v_k.o_tien_coc,
              case when v_k.o_trang_thai_tien = 'da_thanh_toan' then p_tien_phong end, p_client_id, v_k.o_ghi_chu, v_gio_nhan, v_gio_tra)
      returning id
    )
    insert into public.booking_dem (booking_id, dem, tien)
    select b.id, p_ngay_nhan + (i - 1), v_tien_dem[i]
    from b, generate_series(1, v_dem) i;
  exception
    when exclusion_violation then
      raise exception 'Căn đã có đặt phòng trong những đêm này' using errcode = 'P0001';
    when unique_violation then
      select id into v_id from public.booking where tao_boi = v_nguoi and client_id = p_client_id;
      if v_id is not null then
      return public.kiem_gui_lai_booking(v_id, p_can_id, p_ngay_nhan, p_ngay_tra, p_tien_phong, p_sale_id,
        p_trang_thai_tien, p_tien_coc, p_ten_khach, p_sdt_khach, p_so_khach, p_ghi_chu, null);
    end if;
      raise;
  end;

  -- QD11, PQ9.CHU: tên, số điện thoại, số khách chủ nhà nhập nằm ở phần riêng của chủ nhà.
  if v_ten is not null or v_sdt is not null or p_so_khach is not null then
    insert into public.booking_rieng (booking_id, nguoi_id, ten_khach, sdt_khach, so_khach)
    values (v_id, v_nguoi, v_ten, v_sdt, p_so_khach);
  end if;

  -- YC5.4 bước 14, YC5.4-NT1, QT5.4, GD13, YC5-H13 (Claude tự chốt US29), QD11, PQ11: đặt phòng có sale đứng tên thì phần
  -- riêng của sale có giá bán điền sẵn, cộng từng đêm: tiền đêm + mức cộng của sale cho căn (không có thì mức mặc định),
  -- sale bật làm tròn thì làm tròn lên 50.000đ từng đêm.
  if p_sale_id is not null then
    insert into public.booking_rieng (booking_id, nguoi_id, tien_thu_khach)
    select v_id, p_sale_id, public.gia_ban_tu_tien_dem(p_sale_id, p_can_id, v_tien_dem);
  end if;

  return v_id;
end $function$;

-- YC10.4, QT5.6, PQ14.SALE: BG7 so nội dung khi gửi lại.
CREATE OR REPLACE FUNCTION public.fn_ghi_dat_phong_tu_ghi(p_can_id uuid, p_ngay_nhan date, p_ngay_tra date, p_tra_chu bigint, p_thu_khach bigint, p_client_id uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_id uuid;
  v_tien bigint[];
begin
  -- PQ14.SALE: khóa dòng căn để hai lệnh ghi cùng căn xếp hàng, kiểm trùng trước khi ghi mới đúng.
  perform 1 from public.can c where c.id = p_can_id and c.nguoi_giu = v_nguoi and c.loai = 'tu_nhap' for no key update;
  if not found then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;
  if p_client_id is not null then
    select b.id into v_id from public.booking b where b.tao_boi = v_nguoi and b.client_id = p_client_id;
    if v_id is not null then
      return public.kiem_gui_lai_booking(v_id, p_can_id, p_ngay_nhan, p_ngay_tra, p_tra_chu, null, null, null, null, null, null, null, p_thu_khach);
    end if;
  end if;

  perform public.kiem_dat_phong_tu_ghi(p_can_id, null, p_ngay_nhan, p_ngay_tra, p_tra_chu, p_thu_khach);
  v_tien := public.tien_dem_tu_ghi(p_can_id, p_ngay_nhan, p_ngay_tra, p_tra_chu);

  begin
    insert into public.booking (can_id, ngay_nhan, ngay_tra, nguon, sale_id, tao_boi, tien_phong, trang_thai_tien, tien_coc, client_id)
    values (p_can_id, p_ngay_nhan, p_ngay_tra, 'sale_tu_ghi', null, v_nguoi, p_tra_chu, null, null, p_client_id)
    returning id into v_id;
  exception
    when exclusion_violation then
      raise exception 'Bạn đã ghi đặt phòng cho căn này đêm %', to_char(p_ngay_nhan, 'DD/MM') using errcode = 'P0001';
    when unique_violation then
      select b.id into v_id from public.booking b where b.tao_boi = v_nguoi and b.client_id = p_client_id;
      if v_id is not null then
      return public.kiem_gui_lai_booking(v_id, p_can_id, p_ngay_nhan, p_ngay_tra, p_tra_chu, null, null, null, null, null, null, null, p_thu_khach);
    end if;
      raise;
  end;

  insert into public.booking_dem (booking_id, dem, tien)
  select v_id, p_ngay_nhan + (i - 1), v_tien[i] from generate_series(1, p_ngay_tra - p_ngay_nhan) i;
  insert into public.booking_rieng (booking_id, nguoi_id, tien_thu_khach) values (v_id, v_nguoi, p_thu_khach);
  return v_id;
end $function$;

-- YC9.1, QT5.6, PQ10.SALE: BG7 so nội dung khi gửi lại.
CREATE OR REPLACE FUNCTION public.fn_gui_yeu_cau(p_can_id uuid, p_ngay_nhan date, p_ngay_tra date, p_loi_nhan text, p_client_id uuid)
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
  if p_ngay_tra <= p_ngay_nhan or p_ngay_tra - p_ngay_nhan > 366 then
    raise exception 'Ngày trả phải sau ngày nhận' using errcode = 'P0001';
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
  where exists (select 1 from public.booking b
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

-- YC5.5 bước 20, QT6.1, YC5-H20, PQ7.CHU.
CREATE OR REPLACE FUNCTION public.fn_da_thu_du(p_booking_id uuid)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_b public.booking%rowtype := public.khoa_booking_cua_chu(p_booking_id);
begin
  if v_b.trang_thai_tien = 'da_thanh_toan' then
    -- YC5-H20: đã thu nốt phần còn thu, hoặc đã trả lại phần khách trả thừa.
    if coalesce(v_b.da_thu, v_b.tien_phong) <> v_b.tien_phong then
      update public.booking set da_thu = v_b.tien_phong, sua_luc = now() where id = v_b.id;
    end if;
    return v_b.trang_thai_tien;
  end if;
  update public.booking
     set trang_thai_tien_truoc = v_b.trang_thai_tien, trang_thai_tien = 'da_thanh_toan', da_thu = v_b.tien_phong, sua_luc = now()
   where id = v_b.id;
  return 'da_thanh_toan';
end $function$;

-- YC5.5 bước 21, QT6.1, YC5-H20, PQ7.CHU.
CREATE OR REPLACE FUNCTION public.fn_hoan_tac_thu_du(p_booking_id uuid)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_b public.booking%rowtype := public.khoa_booking_cua_chu(p_booking_id);
begin
  if v_b.trang_thai_tien <> 'da_thanh_toan' then
    return v_b.trang_thai_tien;
  end if;
  if v_b.trang_thai_tien_truoc is null then
    raise exception 'Đặt phòng này không hoàn tác được' using errcode = 'P0001';
  end if;
  -- YC5-H20: tiền phòng đã sửa xuống thấp hơn tiền cọc thì không quay về đã cọc, để còn lại không âm.
  if v_b.trang_thai_tien_truoc = 'da_coc' and coalesce(v_b.tien_coc, 0) > v_b.tien_phong then
    raise exception 'Tiền cọc đang lớn hơn tiền phòng. Sửa tiền phòng hoặc tiền cọc trước khi hoàn tác.' using errcode = 'P0001';
  end if;
  update public.booking
     set trang_thai_tien = v_b.trang_thai_tien_truoc, trang_thai_tien_truoc = null, da_thu = null, sua_luc = now()
   where id = v_b.id;
  return v_b.trang_thai_tien_truoc;
end $function$;

-- YC5.6, QT1.2, QT4.2, QT6.1, YC5-H20, PQ7.CHU: BG6 giữ tiền cọc.
CREATE OR REPLACE FUNCTION public.fn_sua_booking(p_booking_id uuid, p_sua_luc timestamp with time zone, p_can_id uuid, p_ngay_nhan date, p_ngay_tra date, p_tien_phong bigint DEFAULT NULL::bigint, p_trang_thai_tien text DEFAULT NULL::text, p_tien_coc bigint DEFAULT NULL::bigint, p_ten_khach text DEFAULT NULL::text, p_sdt_khach text DEFAULT NULL::text, p_so_khach integer DEFAULT NULL::integer, p_gio_nhan time without time zone DEFAULT NULL::time without time zone, p_gio_tra time without time zone DEFAULT NULL::time without time zone, p_ghi_chu text DEFAULT NULL::text)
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

-- YC5.5 bước 16, 19, YC5-H20, PQ7.CHU, PQ9.CHU: thêm số đã thu. Đổi kiểu trả về nên phải tạo lại.
drop function public.fn_chi_tiet_dat_phong(uuid);
CREATE OR REPLACE FUNCTION public.fn_chi_tiet_dat_phong(p_booking_id uuid)
 RETURNS TABLE(id uuid, can_id uuid, ma_can text, ngay_nhan date, ngay_tra date, gio_nhan time without time zone, gio_tra time without time zone, tien_phong bigint, tien_coc bigint, trang_thai_tien text, co_hoan_tac boolean, trang_thai text, nguon text, ghi_chu text, sale_id uuid, ten_sale text, sdt_sale text, sale_da_xoa boolean, ten_khach text, sdt_khach text, so_khach integer, sua_luc timestamp with time zone, da_thu bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select b.id, b.can_id, c.ma_can, b.ngay_nhan, b.ngay_tra, b.gio_nhan, b.gio_tra,
         b.tien_phong, b.tien_coc, b.trang_thai_tien,
         (b.trang_thai_tien = 'da_thanh_toan' and b.trang_thai_tien_truoc is not null),
         b.trang_thai, b.nguon, b.ghi_chu, b.sale_id,
         ps.ten_hien_thi,
         case when ps.da_xoa_luc is null and exists (
                select 1 from public.ket_noi k
                where k.chu_id = c.nguoi_giu and k.sale_id = b.sale_id and k.trang_thai = 'da_ket_noi')
              then ps.so_dien_thoai end,
         coalesce(ps.da_xoa_luc is not null, false),
         r.ten_khach, r.sdt_khach, r.so_khach, b.sua_luc,
         case when b.trang_thai_tien = 'da_thanh_toan' then coalesce(b.da_thu, b.tien_phong) end
  from public.booking b
  join public.can c on c.id = b.can_id
  left join public.profiles ps on ps.id = b.sale_id
  left join public.booking_rieng r on r.booking_id = b.id and r.nguoi_id = c.nguoi_giu
  where b.id = p_booking_id and c.nguoi_giu = public.can_dang_nhap()
$function$;
revoke execute on function public.fn_chi_tiet_dat_phong(uuid) from public, anon;
grant execute on function public.fn_chi_tiet_dat_phong(uuid) to authenticated;

-- YC1.6, QT6.1, YC5-H20, PQ20.CHU.
CREATE OR REPLACE FUNCTION public.fn_xuat_csv(p_tu date, p_den date, p_can_ids uuid[] DEFAULT NULL::uuid[])
 RETURNS TABLE(ma_can text, ngay_nhan date, ngay_tra date, so_dem integer, ten_khach text, sdt_khach text, ten_sale text, sale_da_xoa boolean, tong_tien bigint, da_coc bigint, con_lai bigint, ghi_chu text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_can uuid[];
begin
  -- PQ20.SALE: chỉ chủ nhà xuất file.
  if not exists (select 1 from public.profiles p where p.id = v_nguoi and p.vai_chon = 'chu_nha' and p.da_xoa_luc is null) then
    raise exception 'Không tìm thấy' using errcode = '42501';
  end if;
  -- Luật kiểm: đến ngày không trước từ ngày, tối đa 366 ngày.
  if p_tu is null or p_den is null or p_den < p_tu or p_den - p_tu > 365 then
    raise exception 'Chọn tối đa 1 năm' using errcode = '22023';
  end if;
  if p_can_ids is null then
    select coalesce(array_agg(c.id), '{}') into v_can from public.can c where c.nguoi_giu = v_nguoi and c.loai = 'co_lich';
  else
    v_can := array(select distinct u from unnest(p_can_ids) u);
    -- Luật kiểm: tối đa 50 căn, đều là căn có lịch của người gọi (YC1.6-NT5).
    if cardinality(p_can_ids) > 50 or cardinality(v_can) = 0 or exists (
         select 1 from unnest(v_can) u
         where not exists (select 1 from public.can c where c.id = u and c.nguoi_giu = v_nguoi and c.loai = 'co_lich')) then
      raise exception 'Không tìm thấy' using errcode = '42501';
    end if;
  end if;

  return query
  select c.ma_can, b.ngay_nhan, b.ngay_tra, (b.ngay_tra - b.ngay_nhan)::integer,
         r.ten_khach, r.sdt_khach,
         coalesce(s.ten_hien_thi, s.ten), (s.da_xoa_luc is not null),
         b.tien_phong,
         -- QT6.1: còn lại = tiền phòng − tiền cọc; đã thanh toán thì còn 0.
         case when b.trang_thai_tien in ('da_coc', 'da_thanh_toan') then coalesce(b.tien_coc, 0) else 0 end,
         -- YC5-H20: chủ nhà tăng tiền phòng sau khi thu đủ thì còn phần chưa thu.
         greatest(public.tien_con_lai(b.trang_thai_tien, b.tien_phong, b.tien_coc, b.da_thu), 0),
         b.ghi_chu
  from public.booking b
  join public.can c on c.id = b.can_id
  left join public.booking_rieng r on r.booking_id = b.id and r.nguoi_id = v_nguoi
  left join public.profiles s on s.id = b.sale_id
  where b.can_id = any (v_can)
    and b.trang_thai = 'hieu_luc'
    and b.ngay_nhan between p_tu and p_den
  order by b.ngay_nhan, c.ma_can, b.tao_luc;
end $function$;

-- YC11.1, QT2.2, QT6.1, YC11-H10, PQ16.CHU.
CREATE OR REPLACE FUNCTION public.fn_thong_ke_chu(p_thang date, p_so_thang integer DEFAULT 6)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_dau date;
  v_sau date;
  v_hom_nay date := public.local_today();
  v_kq jsonb;
begin
  if p_thang is null or p_so_thang is null or p_so_thang < 1 or p_so_thang > 12 then
    raise exception 'Tháng không hợp lệ' using errcode = '22023';
  end if;
  v_dau := date_trunc('month', p_thang)::date;
  v_sau := (v_dau + interval '1 month')::date;

  with
  can_chu as (
    select c.id, c.ma_can, (c.an_luc is not null) as da_an,
           (c.tao_luc at time zone 'Asia/Ho_Chi_Minh')::date as tao_ngay,
           (c.an_luc at time zone 'Asia/Ho_Chi_Minh')::date as an_ngay
    from public.can c
    where c.nguoi_giu = v_nguoi and c.loai = 'co_lich'
  ),
  -- QT2.1, QT2.2, QD10, QD12: mỗi đêm chưa hủy của căn người gọi, trong cửa sổ p_so_thang tháng.
  dem as (
    select bd.dem, bd.tien, b.can_id, b.sale_id
    from public.booking_dem bd
    join public.booking b on b.id = bd.booking_id
    join can_chu c on c.id = b.can_id
    where b.trang_thai <> 'da_huy'
      and bd.dem >= (v_dau - make_interval(months => p_so_thang - 1))::date and bd.dem < v_sau
  ),
  dem_thang as (select * from dem where dem >= v_dau),
  -- YC11-H7: đêm của tháng mà căn đã có (từ ngày tạo) và chưa ẩn (tới trước ngày ẩn), giờ Việt Nam.
  theo_can as (
    select c.id, c.ma_can, c.da_an,
           greatest(0, least(v_sau, coalesce(c.an_ngay, v_sau)) - greatest(v_dau, c.tao_ngay)) as dem_co,
           coalesce((select sum(d.tien) from dem_thang d where d.can_id = c.id), 0)::bigint as doanh_thu,
           (select count(*) from dem_thang d where d.can_id = c.id)::int as so_dem
    from can_chu c
  ),
  can_hien as (
    select * from theo_can where dem_co > 0 or so_dem > 0
  ),
  -- YC11 "Khách lẻ", YC5.4: đặt phòng không có sale đứng tên vào dòng khách lẻ.
  nguoi_ban as (
    select d.sale_id, sum(d.tien)::bigint as doanh_thu,
           case when d.sale_id is not null then (select coalesce(p.ten_hien_thi, p.ten) from public.profiles p
                                                 where p.id = d.sale_id) end as ten
    from dem_thang d
    group by d.sale_id
  ),
  cac_thang as (
    select g::date as thang,
           coalesce((select sum(d.tien) from dem d
                     where d.dem >= g::date and d.dem < (g + interval '1 month')::date), 0)::bigint as doanh_thu
    from generate_series((v_dau - make_interval(months => p_so_thang - 1))::date, v_dau, interval '1 month') g
  ),
  -- YC11 "Chưa thu tiền", QT6.1, YC11-H10: mọi đặt phòng còn tiền phải thu, số tiền là phần còn thu, theo tháng của ngày nhận.
  chua_thu as (
    select b.id as booking_id, b.can_id, c.ma_can, b.sale_id, b.ngay_nhan, b.ngay_tra, b.trang_thai_tien,
           public.tien_con_lai(b.trang_thai_tien, b.tien_phong, b.tien_coc, b.da_thu) as so_tien,
           (b.ngay_nhan - v_hom_nay) as con_ngay,
           case when b.sale_id is not null then (select coalesce(p.ten_hien_thi, p.ten) from public.profiles p
                                                 where p.id = b.sale_id) end as ten
    from public.booking b
    join can_chu c on c.id = b.can_id
    where b.trang_thai <> 'da_huy' and b.ngay_nhan >= v_dau and b.ngay_nhan < v_sau
      and public.tien_con_lai(b.trang_thai_tien, b.tien_phong, b.tien_coc, b.da_thu) > 0
  )
  select jsonb_build_object(
    'thang', v_dau,
    'hom_nay', v_hom_nay,
    'doanh_thu', coalesce((select sum(tien) from dem_thang), 0)::bigint,
    'doanh_thu_thang_truoc', coalesce((select sum(d.tien) from dem d
                                        where d.dem >= (v_dau - interval '1 month')::date and d.dem < v_dau), 0)::bigint,
    'so_dem', (select count(*) from dem_thang)::int,
    'mau_so', coalesce((select sum(dem_co) from theo_can), 0)::int,
    'cong_suat', coalesce((select round((select count(*) from dem_thang) * 100.0 / nullif(sum(dem_co), 0), 1)
                           from theo_can), 0.0),
    'can', coalesce((select jsonb_agg(jsonb_build_object('can_id', id, 'ma_can', ma_can, 'doanh_thu', doanh_thu,
                                                         'so_dem', so_dem, 'da_an', da_an) order by ma_can, id)
                     from can_hien), '[]'::jsonb),
    'cac_thang', (select jsonb_agg(jsonb_build_object('thang', thang, 'doanh_thu', doanh_thu) order by thang)
                  from cac_thang),
    'nguoi_ban', coalesce((select jsonb_agg(jsonb_build_object('sale_id', sale_id, 'ten', ten,
                                                               'khach_le', sale_id is null, 'doanh_thu', doanh_thu)
                                            order by doanh_thu desc, (sale_id is null), ten, sale_id)
                           from nguoi_ban), '[]'::jsonb),
    'chua_thu', coalesce((select jsonb_agg(jsonb_build_object('booking_id', booking_id, 'can_id', can_id, 'ma_can', ma_can,
                                                              'sale_id', sale_id, 'ten', ten, 'khach_le', sale_id is null,
                                                              'ngay_nhan', ngay_nhan, 'ngay_tra', ngay_tra,
                                                              'trang_thai_tien', trang_thai_tien, 'so_tien', so_tien,
                                                              'con_ngay', con_ngay)
                                           order by ngay_nhan, ma_can, booking_id)
                          from chua_thu), '[]'::jsonb),
    'tong_chua_thu', coalesce((select sum(so_tien) from chua_thu), 0)::bigint
  ) into v_kq;
  return v_kq;
end $function$;

-- BG9 (Tùng giao 29/12/2026): hai máy cùng sửa một đặt phòng tự ghi thì máy lưu sau bị báo, không ghi đè (như đặt phòng của
-- chủ nhà, YC5.6 bước 29). fn_can_tu_nhap trả thêm sua_luc. p_sua_luc mặc định null để app bản cũ còn trong máy vẫn lưu được.
create or replace function public.fn_can_tu_nhap(p_can_id uuid) returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_kq jsonb;
begin
  select jsonb_build_object(
           'can_id', c.id, 'ma_can', c.ma_can, 'toa_nha_id', c.toa_nha_id, 'ten_toa', tn.ten,
           'so_phong_ngu', c.so_phong_ngu, 'so_giuong', c.so_giuong, 'loai_view', c.loai_view,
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
  where c.id = p_can_id and c.nguoi_giu = v_nguoi and c.loai = 'tu_nhap';
  if v_kq is null then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;
  return v_kq;
end $$;

drop function public.fn_sua_dat_phong_tu_ghi(uuid, date, date, bigint, bigint);
create function public.fn_sua_dat_phong_tu_ghi(
  p_booking_id uuid, p_ngay_nhan date, p_ngay_tra date, p_tra_chu bigint, p_thu_khach bigint,
  p_sua_luc timestamptz default null
) returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_b public.booking%rowtype;
  v_thu bigint;
  v_tien bigint[];
begin
  select b.* into v_b from public.booking b join public.can c on c.id = b.can_id
  where b.id = p_booking_id and c.nguoi_giu = v_nguoi and c.loai = 'tu_nhap' and b.nguon = 'sale_tu_ghi'
  for update of b;
  if not found then
    raise exception 'Không tìm thấy đặt phòng' using errcode = '42501';
  end if;
  perform 1 from public.can where id = v_b.can_id for no key update;
  select r.tien_thu_khach into v_thu from public.booking_rieng r where r.booking_id = v_b.id and r.nguoi_id = v_nguoi;

  if p_sua_luc is not null and p_sua_luc is distinct from v_b.sua_luc then
    -- QT5.6: gửi lại đúng lệnh đã lưu (mạng rớt, còn giữ lúc sửa cũ) thì xong, không báo lỗi, không ghi lần hai.
    if (v_b.ngay_nhan, v_b.ngay_tra, v_b.tien_phong, v_thu)
       is not distinct from (p_ngay_nhan, p_ngay_tra, p_tra_chu, p_thu_khach) then
      return;
    end if;
    raise exception 'Đặt phòng vừa được sửa ở máy khác. Mở lại để xem bản mới.' using errcode = 'P0001';
  end if;

  perform public.kiem_dat_phong_tu_ghi(v_b.can_id, v_b.id, p_ngay_nhan, p_ngay_tra, p_tra_chu, p_thu_khach);

  if (v_b.ngay_nhan, v_b.ngay_tra, v_b.tien_phong) is distinct from (p_ngay_nhan, p_ngay_tra, p_tra_chu) then
    v_tien := public.tien_dem_tu_ghi(v_b.can_id, p_ngay_nhan, p_ngay_tra, p_tra_chu);
  end if;
  begin
    -- sua_luc đổi cả khi chỉ đổi tiền thu khách, để máy kia biết bản đang giữ đã cũ.
    update public.booking set ngay_nhan = p_ngay_nhan, ngay_tra = p_ngay_tra, tien_phong = p_tra_chu, sua_luc = clock_timestamp()
     where id = v_b.id;
  exception when exclusion_violation then
    raise exception 'Bạn đã ghi đặt phòng cho căn này đêm %', to_char(p_ngay_nhan, 'DD/MM') using errcode = 'P0001';
  end;
  if v_tien is not null then
    delete from public.booking_dem where booking_id = v_b.id;
    insert into public.booking_dem (booking_id, dem, tien)
    select v_b.id, p_ngay_nhan + (i - 1), v_tien[i] from generate_series(1, p_ngay_tra - p_ngay_nhan) i;
  end if;

  insert into public.booking_rieng (booking_id, nguoi_id, tien_thu_khach) values (v_b.id, v_nguoi, p_thu_khach)
  on conflict (booking_id, nguoi_id) do update set tien_thu_khach = excluded.tien_thu_khach;
end $$;
revoke execute on function public.fn_sua_dat_phong_tu_ghi(uuid, date, date, bigint, bigint, timestamptz)
  from public, anon, authenticated;
grant execute on function public.fn_sua_dat_phong_tu_ghi(uuid, date, date, bigint, bigint, timestamptz) to authenticated;
