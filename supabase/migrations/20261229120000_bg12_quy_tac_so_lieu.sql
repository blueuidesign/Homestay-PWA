-- BG12 · Bốn quy tắc số liệu Tùng chốt 29/12/2026. Chỉ thêm, không sửa migration cũ.
-- YC11-H2 r2: tiền chênh chia đều theo đêm. YC9-H11: yêu cầu tối đa 365 đêm. YC11-H11: công suất tính từ đêm có khách đầu
-- tiên nếu sớm hơn ngày thêm căn. YC10-H10: xóa căn tự nhập giữ đặt phòng đã nhận phòng, chỉ ẩn căn.

create or replace function public.fn_thong_ke_sale(p_thang date, p_so_thang int default 2)
returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_dau date;
  v_sau date;
  v_tu date;
  v_kq jsonb;
begin
  if p_thang is null or p_so_thang is null or p_so_thang < 1 or p_so_thang > 12 then
    raise exception 'Tháng không hợp lệ' using errcode = '22023';
  end if;
  v_dau := date_trunc('month', p_thang)::date;
  v_sau := (v_dau + interval '1 month')::date;
  -- Cửa sổ đọc: p_so_thang tháng tới tháng đang xem, và luôn có tháng trước để so sánh.
  v_tu := (v_dau - make_interval(months => greatest(p_so_thang - 1, 1)))::date;

  with
  -- YC11 "Đặt phòng của sale", YC11-H1, QD5, QD12: đặt phòng chưa hủy của người gọi, có đêm hay ngày nhận trong cửa sổ.
  bk as (
    select b.id, b.can_id, b.ngay_nhan, b.tien_phong,
           c.loai, c.nguoi_giu, c.chu_can_ten,
           coalesce(r.tien_thu_khach, b.tien_phong) as gia_ban
    from public.booking b
    join public.can c on c.id = b.can_id
    left join public.booking_rieng r on r.booking_id = b.id and r.nguoi_id = v_nguoi
    where b.trang_thai <> 'da_huy'
      and b.ngay_tra > v_tu and b.ngay_nhan < v_sau
      and ((b.sale_id = v_nguoi and c.nguoi_giu <> v_nguoi)
           or (b.nguon = 'sale_tu_ghi' and b.tao_boi = v_nguoi and c.loai = 'tu_nhap' and c.nguoi_giu = v_nguoi))
  ),
  -- YC11-H2 r2 (Tùng chốt 29/12/2026), QT3.2: tiền chênh chia đều theo đêm, lẻ dồn đêm cuối; giá bán của đêm = giá chủ
  -- đêm đó cộng phần chênh.
  dem_tho as (
    select bk.id as booking_id, bd.dem, bd.tien,
           bk.gia_ban - sum(bd.tien) over (partition by bk.id) as chenh,
           count(*) over (partition by bk.id) as so,
           row_number() over (partition by bk.id order by bd.dem desc) = 1 as cuoi
    from bk
    join public.booking_dem bd on bd.booking_id = bk.id
  ),
  dem as (
    select d.booking_id, d.dem, d.tien,
           (d.tien + floor(d.chenh::numeric / d.so)
            + case when d.cuoi then d.chenh - floor(d.chenh::numeric / d.so) * d.so else 0 end)::bigint as ban
    from dem_tho d
  ),
  cac_thang as (
    select g::date as thang,
           (select count(*) from bk where bk.ngay_nhan >= g::date and bk.ngay_nhan < (g + interval '1 month')::date)::int
             as so_dat_phong,
           coalesce((select sum(d.ban) from dem d
                     where d.dem >= g::date and d.dem < (g + interval '1 month')::date), 0)::bigint as doanh_so,
           coalesce((select sum(d.ban - d.tien) from dem d
                     where d.dem >= g::date and d.dem < (g + interval '1 month')::date), 0)::bigint as tien_chenh
    from generate_series(v_tu, v_dau, interval '1 month') g
  ),
  -- YC11.2 bước 4: theo chủ nhà; căn tự nhập theo chủ căn ghi ở căn (US56), mỗi căn tự nhập một dòng.
  theo_chu as (
    select case when bk.loai = 'tu_nhap' then null else bk.nguoi_giu end as chu_id,
           (bk.loai = 'tu_nhap') as tu_nhap,
           case when bk.loai = 'tu_nhap' then bk.can_id end as can_tu_nhap,
           case when bk.loai = 'tu_nhap' then bk.chu_can_ten
                else (select coalesce(p.ten_hien_thi, p.ten) from public.profiles p where p.id = bk.nguoi_giu) end as ten,
           sum(d.ban)::bigint as doanh_so,
           sum(d.ban - d.tien)::bigint as tien_chenh
    from dem d
    join bk on bk.id = d.booking_id
    where d.dem >= v_dau and d.dem < v_sau
    group by 1, 2, 3, 4
  ),
  -- YC11.2 bước 5, QT3.1, PQ10.SALE: yêu cầu của người gọi đang chờ, chưa quá hạn; không theo tháng (giả định GD26).
  cho as (
    select y.id, y.can_id, c.ma_can, tn.ten as ten_toa, y.ngay_nhan, y.ngay_tra, y.gui_luc,
           coalesce(chu.ten_hien_thi, chu.ten) as ten_chu
    from public.yeu_cau_dat_phong y
    join public.can c on c.id = y.can_id
    join public.profiles chu on chu.id = c.nguoi_giu
    left join public.toa_nha tn on tn.id = c.toa_nha_id
    where y.sale_id = v_nguoi and y.trang_thai = 'cho' and not public.yeu_cau_qua_han(y)
  )
  select jsonb_build_object(
    'thang', v_dau,
    'so_dat_phong', (select so_dat_phong from cac_thang where thang = v_dau),
    'doanh_so', (select doanh_so from cac_thang where thang = v_dau),
    'tien_chenh', (select tien_chenh from cac_thang where thang = v_dau),
    'so_dat_phong_thang_truoc', (select so_dat_phong from cac_thang where thang = (v_dau - interval '1 month')::date),
    'doanh_so_thang_truoc', (select doanh_so from cac_thang where thang = (v_dau - interval '1 month')::date),
    'tien_chenh_thang_truoc', (select tien_chenh from cac_thang where thang = (v_dau - interval '1 month')::date),
    'cac_thang', (select jsonb_agg(jsonb_build_object('thang', thang, 'so_dat_phong', so_dat_phong, 'doanh_so', doanh_so,
                                                      'tien_chenh', tien_chenh) order by thang)
                  from cac_thang
                  where thang >= (v_dau - make_interval(months => p_so_thang - 1))::date),
    'theo_chu', coalesce((select jsonb_agg(jsonb_build_object('chu_id', chu_id, 'tu_nhap', tu_nhap, 'ten', ten,
                                                              'doanh_so', doanh_so, 'tien_chenh', tien_chenh)
                                           order by doanh_so desc, ten, chu_id, can_tu_nhap)
                          from theo_chu), '[]'::jsonb),
    'cho_chu', coalesce((select jsonb_agg(jsonb_build_object('yeu_cau_id', id, 'can_id', can_id, 'ma_can', ma_can,
                                                             'ten_toa', ten_toa, 'ngay_nhan', ngay_nhan, 'ngay_tra', ngay_tra,
                                                             'gui_luc', gui_luc, 'ten_chu', ten_chu)
                                          order by gui_luc desc, id)
                         from cho), '[]'::jsonb),
    'so_cho_chu', (select count(*) from cho)::int
  ) into v_kq;
  return v_kq;
end $$;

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

create or replace function public.fn_thong_ke_chu(p_thang date, p_so_thang integer DEFAULT 6)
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
           -- Ghi bù đơn trước ngày thêm căn: căn có mặt từ đêm có khách đầu tiên.
           least((c.tao_luc at time zone 'Asia/Ho_Chi_Minh')::date,
                 (select min(bd.dem) from public.booking b join public.booking_dem bd on bd.booking_id = b.id
                  where b.can_id = c.id and b.trang_thai <> 'da_huy')) as tao_ngay,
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

create or replace function public.fn_xoa_can_tu_nhap(p_can_id uuid) returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
begin
  perform 1 from public.can where id = p_can_id and nguoi_giu = v_nguoi and loai = 'tu_nhap' and an_luc is null for update;
  if not found then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;
  -- YC10-H10: đặt phòng đã tới ngày nhận được giữ để số các tháng cũ không đổi; đặt phòng chưa tới thì xóa.
  -- booking_dem, booking_rieng xóa theo khóa ngoại; nhật ký xóa booking ghi qua trigger booking_nhat_ky (QD2).
  delete from public.booking where can_id = p_can_id and (ngay_nhan > public.local_today() or trang_thai = 'da_huy');
  delete from public.muc_cong where can_id = p_can_id;
  delete from public.lan_gui_khach where can_id = p_can_id;
  delete from public.gia_dip where can_id = p_can_id;
  delete from public.gia_thang where can_id = p_can_id;
  delete from public.anh_can where can_id = p_can_id;
  if exists (select 1 from public.booking where can_id = p_can_id) then
    -- QD13: không giữ số điện thoại chủ căn của căn đã xóa.
    update public.can set an_luc = now(), chu_can_sdt = null where id = p_can_id;
  else
    delete from public.can where id = p_can_id;
  end if;
end $$;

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
  where c.id = p_can_id and c.nguoi_giu = v_nguoi and c.loai = 'tu_nhap' and c.an_luc is null;
  if v_kq is null then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;
  return v_kq;
end $$;

create or replace function public.fn_sua_can_tu_nhap(p_can_id uuid, p_sua jsonb) returns void
language plpgsql volatile security definer set search_path = ''
as $$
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
             where e.key in ('so_phong_ngu', 'so_giuong', 'gia_chu_thuong', 'gia_chu_cuoi_tuan')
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
        loai_view = v_can.loai_view, gia_chu_thuong = v_can.gia_chu_thuong, gia_chu_cuoi_tuan = v_can.gia_chu_cuoi_tuan
    where id = v_can.id;
  exception when unique_violation then
    raise exception 'Đã có căn tự nhập % ở tòa này. Kiểm tra lại mã căn.', v_can.ma_can using errcode = 'P0001';
  end;

  if v_anh is not null then
    perform public.gan_anh_can(v_can.id, v_nguoi, v_anh);
  end if;
end $$;

create or replace function public.kiem_can_tu_nhap(
  p_nguoi uuid, p_can_id uuid, p_ten text, p_sdt text, p_ma text, p_so_pn int, p_toa uuid, p_view text,
  p_so_giuong int, p_gia_thuong bigint, p_gia_cuoi_tuan bigint, p_bat_buoc text[]
) returns void
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_thieu text[] := '{}';
begin
  -- p_bat_buoc: các ô bắt buộc cần kiểm. Tạo căn: cả bốn. Sửa: chỉ ô có gửi; số điện thoại xóa được (QD11, YC10.3 bước 12).
  if 'chu_can_ten' = any (p_bat_buoc) and coalesce(btrim(p_ten), '') = '' then
    v_thieu := array_append(v_thieu, 'tên chủ nhà');
  end if;
  if 'chu_can_sdt' = any (p_bat_buoc) and coalesce(btrim(p_sdt), '') = '' then
    v_thieu := array_append(v_thieu, 'số điện thoại');
  end if;
  if 'ma_can' = any (p_bat_buoc) and coalesce(btrim(p_ma), '') = '' then
    v_thieu := array_append(v_thieu, 'mã căn');
  end if;
  if 'so_phong_ngu' = any (p_bat_buoc) and p_so_pn is null then
    v_thieu := array_append(v_thieu, 'số phòng ngủ');
  end if;
  if cardinality(v_thieu) > 0 then
    raise exception 'Còn thiếu: %', array_to_string(v_thieu, ', ') using errcode = 'P0001';
  end if;

  if p_ten is not null and char_length(btrim(p_ten)) > 100 then
    raise exception 'Tên chủ nhà dài tối đa 100 ký tự' using errcode = 'P0001';
  end if;
  if p_sdt is not null and char_length(btrim(p_sdt)) > 20 then
    raise exception 'Số điện thoại dài tối đa 20 ký tự' using errcode = 'P0001';
  end if;
  if p_ma is not null and char_length(btrim(p_ma)) > 50 then
    raise exception 'Mã căn dài quá 50 ký tự' using errcode = 'P0001';
  end if;
  if p_so_pn not between 0 and 4 then
    raise exception 'Số phòng ngủ không hợp lệ' using errcode = 'P0001';
  end if;
  if p_so_giuong is not null and p_so_giuong not between 1 and 50 then
    raise exception 'Số giường từ 1 đến 50' using errcode = 'P0001';
  end if;
  if p_view is not null and p_view not in ('bien', 'thanh_pho', 'nui') then
    raise exception 'Loại view không hợp lệ' using errcode = 'P0001';
  end if;
  if p_toa is not null and not exists (select 1 from public.toa_nha where id = p_toa) then
    raise exception 'Không tìm thấy tòa nhà' using errcode = 'P0001';
  end if;
  -- QT1.1 tiền là số nguyên đồng; giá chủ không bắt buộc, có thì lớn hơn 0.
  if (p_gia_thuong is not null and p_gia_thuong not between 1 and 1000000000)
     or (p_gia_cuoi_tuan is not null and p_gia_cuoi_tuan not between 1 and 1000000000) then
    raise exception 'Giá chủ phải lớn hơn 0đ' using errcode = 'P0001';
  end if;
  if exists (select 1 from public.can c
             where c.nguoi_giu = p_nguoi and c.loai = 'tu_nhap' and c.an_luc is null and c.id is distinct from p_can_id
               and c.toa_nha_id is not distinct from p_toa and lower(btrim(c.ma_can)) = lower(btrim(p_ma))) then
    raise exception 'Đã có căn tự nhập % ở tòa này. Kiểm tra lại mã căn.', btrim(p_ma) using errcode = 'P0001';
  end if;
end $$;

create or replace function public.fn_gia_dien_san_tu_ghi(p_can_id uuid, p_ngay_nhan date, p_ngay_tra date) returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_dem jsonb;
  v_thieu boolean;
  v_chu bigint;
  v_ban bigint;
begin
  if not exists (select 1 from public.can c where c.id = p_can_id and c.nguoi_giu = v_nguoi and c.loai = 'tu_nhap' and c.an_luc is null) then
    raise exception 'Không tìm thấy căn' using errcode = '42501';
  end if;
  if p_ngay_nhan is null or p_ngay_tra is null or p_ngay_tra <= p_ngay_nhan then
    raise exception 'Ngày trả phải sau ngày nhận' using errcode = 'P0001';
  end if;
  if p_ngay_tra - p_ngay_nhan > 365 then
    raise exception 'Một đặt phòng dài tối đa 365 đêm' using errcode = 'P0001';
  end if;
  select jsonb_agg(jsonb_build_object('dem', d.dem, 'tra_chu', d.chu, 'thu_khach', d.ban) order by d.dem),
         bool_or(d.chu is null or d.ban is null), sum(d.chu), sum(d.ban)
    into v_dem, v_thieu, v_chu, v_ban
  from (select g::date as dem, public.gia_chu_dem(p_can_id, g::date) as chu,
               public.gia_ban_dem(v_nguoi, p_can_id, g::date) as ban
        from generate_series(p_ngay_nhan, p_ngay_tra - 1, interval '1 day') g) d;
  return jsonb_build_object('tra_chu', case when v_thieu then null else v_chu end,
                            'thu_khach', case when v_thieu then null else v_ban end,
                            'dem', coalesce(v_dem, '[]'::jsonb));
end $$;

create or replace function public.fn_ghi_dat_phong_tu_ghi(p_can_id uuid, p_ngay_nhan date, p_ngay_tra date, p_tra_chu bigint, p_thu_khach bigint, p_client_id uuid)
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
  perform 1 from public.can c where c.id = p_can_id and c.nguoi_giu = v_nguoi and c.loai = 'tu_nhap' and c.an_luc is null for no key update;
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

create or replace function public.fn_sua_dat_phong_tu_ghi(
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
  where b.id = p_booking_id and c.nguoi_giu = v_nguoi and c.loai = 'tu_nhap' and c.an_luc is null and b.nguon = 'sale_tu_ghi'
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

create or replace function public.fn_xoa_dat_phong_tu_ghi(p_booking_id uuid) returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_id uuid;
begin
  select b.id into v_id from public.booking b join public.can c on c.id = b.can_id
  where b.id = p_booking_id and c.nguoi_giu = v_nguoi and c.loai = 'tu_nhap' and c.an_luc is null and b.nguon = 'sale_tu_ghi'
  for update of b;
  if v_id is null then
    raise exception 'Không tìm thấy đặt phòng' using errcode = '42501';
  end if;
  delete from public.booking where id = v_id;
end $$;

-- Mã căn của căn tự nhập đã xóa (đang ẩn) được dùng lại.
drop index public.can_tu_nhap_ma_khong_trung;
create unique index can_tu_nhap_ma_khong_trung on public.can
  (nguoi_giu, coalesce(toa_nha_id, '00000000-0000-0000-0000-000000000000'::uuid), lower(btrim(ma_can)))
  where loai = 'tu_nhap' and an_luc is null;
