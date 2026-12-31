-- US68, US69 · Đội nhóm sale (YC14, QD30). Trưởng nhóm chọn chủ nhà để chia, chủ nhà đồng ý một lần cho cả nhóm, từ đó
-- thành viên thấy căn chung qua my_shared_can_ids() (KT-DB.3.3). Chỉ thêm, không sửa migration cũ.
-- Bốn bảng không có policy: app chỉ đọc, ghi qua hàm fn_* tự kiểm người gọi (PQ22).

create table public.nhom_sale (
  id uuid primary key default gen_random_uuid(),
  ten text not null check (char_length(btrim(ten)) between 1 and 60),
  truong_nhom uuid not null references public.profiles (id),
  tao_luc timestamptz not null default now(),
  giai_tan_luc timestamptz
);
-- YC14-H4: mỗi sale một nhóm. Khóa chính là sale nên hai lần vào nhóm cùng lúc chỉ một lần được.
create table public.nhom_thanh_vien (
  sale_id uuid primary key references public.profiles (id),
  nhom_id uuid not null references public.nhom_sale (id) on delete cascade,
  vao_luc timestamptz not null default now()
);
create index nhom_thanh_vien_nhom on public.nhom_thanh_vien (nhom_id);
-- trang_thai: cho (chờ chủ đồng ý), dong_y, tu_choi, tat (chủ tắt), go (trưởng nhóm bỏ). chu_chan: chủ từng từ chối hay tắt,
-- trưởng nhóm bỏ rồi thêm lại cũng không xin lại được, chỉ chủ bật lại. dong_y_luc giữ để thống kê cũ không mất.
create table public.nhom_nguon (
  nhom_id uuid not null references public.nhom_sale (id) on delete cascade,
  chu_id uuid not null references public.profiles (id),
  trang_thai text not null default 'cho' check (trang_thai in ('cho', 'dong_y', 'tu_choi', 'tat', 'go')),
  chu_chan boolean not null default false,
  xin_luc timestamptz not null default now(),
  dong_y_luc timestamptz,
  primary key (nhom_id, chu_id)
);
create index nhom_nguon_chu on public.nhom_nguon (chu_id);
create table public.nhom_link (
  ma text primary key,
  nhom_id uuid not null references public.nhom_sale (id) on delete cascade,
  het_han_luc timestamptz not null default now() + interval '21 days',
  thu_hoi_luc timestamptz,
  tao_luc timestamptz not null default now()
);
create index nhom_link_nhom on public.nhom_link (nhom_id);
alter table public.nhom_sale enable row level security;
alter table public.nhom_thanh_vien enable row level security;
alter table public.nhom_nguon enable row level security;
alter table public.nhom_link enable row level security;
revoke all on public.nhom_sale, public.nhom_thanh_vien, public.nhom_nguon, public.nhom_link from public, anon, authenticated;

-- KT-DB.3.3: căn một sale thấy nhờ kết nối riêng với chủ nhà (điều kiện cũ của my_shared_can_ids).
create or replace function public.can_truc_tiep(p_sale uuid) returns table (can_id uuid, chu_id uuid)
language sql stable security definer set search_path = ''
as $$
  select c.id, k.chu_id
  from public.ket_noi k
  join public.profiles chu on chu.id = k.chu_id
  join public.can c on c.nguoi_giu = k.chu_id
  where k.sale_id = p_sale and k.trang_thai = 'da_ket_noi' and chu.da_xoa_luc is null
    and c.loai = 'co_lich' and c.an_luc is null
    and (k.pham_vi = 'tat_ca'
         or exists (select 1 from public.ket_noi_can kc where kc.ket_noi_id = k.id and kc.can_id = c.id))
$$;

-- YC14 "Chia sẻ nguồn phòng cho nhóm", QD30, PQ22.SALE: căn chung của một nhóm = căn trưởng nhóm đang thấy nhờ kết nối riêng,
-- của chủ nhà đã đồng ý cho nhóm. Căn tự nhập không bao giờ vào nhóm (YC14-H3).
create or replace function public.can_cua_nhom(p_nhom uuid) returns table (can_id uuid, chu_id uuid)
language sql stable security definer set search_path = ''
as $$
  select d.can_id, d.chu_id
  from public.nhom_sale n
  join public.profiles tn on tn.id = n.truong_nhom and tn.da_xoa_luc is null
  join public.nhom_nguon ng on ng.nhom_id = n.id and ng.trang_thai = 'dong_y'
  join lateral public.can_truc_tiep(n.truong_nhom) d on d.chu_id = ng.chu_id
  where n.id = p_nhom and n.giai_tan_luc is null
$$;

-- YC14, PQ22.SALE: căn một thành viên thấy qua nhóm. Chủ đã ngừng riêng sale này thì sale đó không thấy, dù nhóm được đồng ý.
create or replace function public.can_qua_nhom(p_sale uuid) returns setof uuid
language sql stable security definer set search_path = ''
as $$
  select d.can_id
  from public.nhom_thanh_vien tv
  join lateral public.can_cua_nhom(tv.nhom_id) d on d.chu_id <> tv.sale_id
  where tv.sale_id = p_sale
    and not exists (select 1 from public.ket_noi k
                    where k.chu_id = d.chu_id and k.sale_id = p_sale and k.trang_thai = 'chu_ngung')
$$;

-- KT-DB.3.3: vẫn là chỗ duy nhất trả lời "sale này thấy căn nào": kết nối riêng, cộng căn chung của nhóm (YC14).
create or replace function public.my_shared_can_ids() returns setof uuid
language sql stable security definer set search_path = ''
as $$
  select can_id from public.can_truc_tiep(auth.uid())
  union
  select public.can_qua_nhom(auth.uid())
$$;

-- YC9.2, YC9-H4: cùng điều kiện với my_shared_can_ids cho một sale bất kỳ.
create or replace function public.can_chia_se_cho_sale(p_sale uuid, p_can uuid) returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.can_truc_tiep(p_sale) d where d.can_id = p_can)
      or exists (select 1 from public.can_qua_nhom(p_sale) q where q = p_can)
$$;

-- YC14, QD8: chủ ngừng trưởng nhóm thì nguồn của chủ đó ở nhóm tắt theo; trưởng nhóm bỏ nguồn thì nhóm bỏ theo.
-- Kết nối lại sau này không tự bật lại cho nhóm.
create or replace function public.tg_ket_noi_dong_nhom() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  update public.nhom_nguon ng
  set trang_thai = case when new.trang_thai = 'chu_ngung' then 'tat' else 'go' end,
      chu_chan = ng.chu_chan or new.trang_thai = 'chu_ngung'
  from public.nhom_sale n
  where n.id = ng.nhom_id and n.truong_nhom = new.sale_id and n.giai_tan_luc is null
    and ng.chu_id = new.chu_id and ng.trang_thai in ('cho', 'dong_y');
  return null;
end $$;
create trigger ket_noi_dong_nhom after update of trang_thai on public.ket_noi
  for each row when (old.trang_thai = 'da_ket_noi' and new.trang_thai <> 'da_ket_noi')
  execute function public.tg_ket_noi_dong_nhom();

-- Tên hiện ra của một người.
create or replace function public.ten_nguoi(p_id uuid) returns text
language sql stable security definer set search_path = ''
as $$ select coalesce(p.ten_hien_thi, p.ten) from public.profiles p where p.id = p_id $$;

-- PQ22.SALE: nhóm người gọi làm trưởng, khóa để các lệnh ghi không chen nhau. Không phải trưởng nhóm: 42501.
create or replace function public.khoa_nhom_cua_truong() returns public.nhom_sale
language plpgsql security definer set search_path = ''
as $$
declare v public.nhom_sale;
begin
  select * into v from public.nhom_sale where truong_nhom = public.can_dang_nhap() and giai_tan_luc is null for update;
  if not found then raise exception 'Chỉ trưởng nhóm làm được việc này' using errcode = '42501'; end if;
  return v;
end $$;

-- YC14.1 bước 2: chỉ sale đang dùng app tạo hay vào nhóm.
create or replace function public.kiem_la_sale(p_nguoi uuid) returns void
language plpgsql stable security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.profiles p where p.id = p_nguoi and p.vai_chon = 'sale' and p.da_xoa_luc is null) then
    raise exception 'Đội nhóm dành cho sale' using errcode = '42501';
  end if;
end $$;

create or replace function public.kiem_ten_nhom(p_ten text) returns text
language plpgsql immutable set search_path = ''
as $$
declare v text := btrim(coalesce(p_ten, ''));
begin
  if v = '' then raise exception 'Chưa nhập tên nhóm' using errcode = 'P0001'; end if;
  if char_length(v) > 60 then raise exception 'Tên nhóm tối đa 60 ký tự' using errcode = 'P0001'; end if;
  return v;
end $$;

-- YC14.1 bước 2, YC14-H2, QD30: ghi danh sách nguồn của nhóm. Nguồn mới thì xin chủ nhà và báo chủ; nguồn bỏ thì thành 'go'.
create or replace function public.ghi_nguon_nhom(p_nhom public.nhom_sale, p_chu_ids uuid[]) returns void
language plpgsql security definer set search_path = ''
as $$
declare v_chu uuid; v_moi text;
begin
  if exists (select 1 from unnest(p_chu_ids) x
             where not exists (select 1 from public.ket_noi k
                               where k.chu_id = x and k.sale_id = p_nhom.truong_nhom and k.trang_thai = 'da_ket_noi')
               and not exists (select 1 from public.nhom_nguon ng
                               where ng.nhom_id = p_nhom.id and ng.chu_id = x and ng.trang_thai <> 'go')) then
    raise exception 'Chỉ chia được căn của chủ nhà đang kết nối với bạn' using errcode = '42501';
  end if;
  update public.nhom_nguon set trang_thai = 'go'
  where nhom_id = p_nhom.id and trang_thai <> 'go' and not (chu_id = any (coalesce(p_chu_ids, '{}')));
  for v_chu in select distinct x from unnest(p_chu_ids) x where x is not null loop
    insert into public.nhom_nguon as ng (nhom_id, chu_id) values (p_nhom.id, v_chu)
    on conflict (nhom_id, chu_id) do update
      set trang_thai = case when ng.chu_chan then 'tat' else 'cho' end, xin_luc = now()
      where ng.trang_thai = 'go'
    returning trang_thai into v_moi;
    if found and v_moi = 'cho' then
      insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
      values (v_chu, 'nhom_xin_chia',
              jsonb_build_object('ten_nhom', p_nhom.ten, 'ten_truong', public.ten_nguoi(p_nhom.truong_nhom),
                                 'so_can', (select count(*) from public.can_truc_tiep(p_nhom.truong_nhom) d where d.chu_id = v_chu)),
              'nhom', p_nhom.id);
    end if;
  end loop;
end $$;

-- YC14.1 bước 2, 3, YC14.1-NT2, NT3, YC14-H4, YC14-H7: tạo nhóm (không cần có nguồn), người tạo là trưởng nhóm.
create or replace function public.fn_tao_nhom(p_ten text, p_chu_ids uuid[] default '{}') returns uuid
language plpgsql security definer set search_path = ''
as $$
declare v_nguoi uuid := public.can_dang_nhap(); v_n public.nhom_sale;
begin
  perform public.kiem_la_sale(v_nguoi);
  insert into public.nhom_sale (ten, truong_nhom) values (public.kiem_ten_nhom(p_ten), v_nguoi) returning * into v_n;
  insert into public.nhom_thanh_vien (sale_id, nhom_id) values (v_nguoi, v_n.id) on conflict (sale_id) do nothing;
  if not found then raise exception 'Bạn đang ở một nhóm rồi' using errcode = 'P0001'; end if;
  perform public.ghi_nguon_nhom(v_n, coalesce(p_chu_ids, '{}'));
  return v_n.id;
end $$;

-- YC14-H5: trưởng nhóm đổi tên, thêm bớt nguồn chung.
create or replace function public.fn_sua_nhom(p_ten text, p_chu_ids uuid[]) returns void
language plpgsql security definer set search_path = ''
as $$
declare v_n public.nhom_sale := public.khoa_nhom_cua_truong();
begin
  update public.nhom_sale set ten = public.kiem_ten_nhom(p_ten) where id = v_n.id returning * into v_n;
  perform public.ghi_nguon_nhom(v_n, coalesce(p_chu_ids, '{}'));
end $$;

-- YC14.1 bước 2, S8-01: chủ nhà trưởng nhóm chọn được, kèm trạng thái ở nhóm hiện tại (sửa nhóm).
create or replace function public.fn_nguon_de_chia()
returns table (chu_id uuid, ten_chu text, so_can int, trang_thai text)
language plpgsql stable security definer set search_path = ''
as $$
declare v_nguoi uuid := public.can_dang_nhap();
begin
  return query
  select x.chu_id, public.ten_nguoi(x.chu_id),
         (select count(*)::int from public.can_truc_tiep(v_nguoi) d where d.chu_id = x.chu_id), ng.trang_thai
  from (select k.chu_id from public.ket_noi k join public.profiles p on p.id = k.chu_id
        where k.sale_id = v_nguoi and k.trang_thai = 'da_ket_noi' and p.da_xoa_luc is null
        union
        select g.chu_id from public.nhom_nguon g join public.nhom_sale n on n.id = g.nhom_id
        where n.truong_nhom = v_nguoi and n.giai_tan_luc is null and g.trang_thai <> 'go') x
  left join (select g.* from public.nhom_nguon g join public.nhom_sale n on n.id = g.nhom_id
             where n.truong_nhom = v_nguoi and n.giai_tan_luc is null and g.trang_thai <> 'go') ng on ng.chu_id = x.chu_id
  order by 2, 1;
end $$;

-- YC14.1 bước 4, YC14 "Link mời của nhóm", YC14-H5: link đang dùng còn hạn, không có thì tạo mới (21 ngày như QD8).
create or replace function public.fn_lay_link_nhom() returns text
language plpgsql security definer set search_path = ''
as $$
declare v_n public.nhom_sale := public.khoa_nhom_cua_truong(); v_ma text;
begin
  select l.ma into v_ma from public.nhom_link l
  where l.nhom_id = v_n.id and l.thu_hoi_luc is null and l.het_han_luc > now() order by l.tao_luc desc limit 1;
  if v_ma is null then
    insert into public.nhom_link (ma, nhom_id) values (public.ma_link_chu_cai(), v_n.id) returning ma into v_ma;
  end if;
  return v_ma;
end $$;

-- YC14-H5: đổi link, link cũ hết dùng; thành viên đã vào vẫn giữ.
create or replace function public.fn_doi_link_nhom() returns text
language plpgsql security definer set search_path = ''
as $$
declare v_n public.nhom_sale := public.khoa_nhom_cua_truong();
begin
  update public.nhom_link set thu_hoi_luc = now() where nhom_id = v_n.id and thu_hoi_luc is null;
  return public.fn_lay_link_nhom();
end $$;

-- Nhóm của một mã link: chỉ khi link còn dùng được, nhóm còn, trưởng nhóm chưa xóa tài khoản.
create or replace function public.nhom_cua_link(p_ma text) returns uuid
language sql stable security definer set search_path = ''
as $$
  select n.id from public.nhom_link l
  join public.nhom_sale n on n.id = l.nhom_id and n.giai_tan_luc is null
  join public.profiles p on p.id = n.truong_nhom and p.da_xoa_luc is null
  where l.ma = coalesce(p_ma, '') and l.thu_hoi_luc is null and l.het_han_luc > now()
$$;

-- YC14.1 bước 5, S8-03, YC14.1-NT5, PQ22.LINK: xem trước, phải đăng nhập. Chỉ tên và số đếm, không mã căn, không giá.
create or replace function public.fn_xem_link_nhom(p_ma text) returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare v_nguoi uuid := public.can_dang_nhap(); v_nhom uuid := public.nhom_cua_link(p_ma);
begin
  if v_nhom is null then return jsonb_build_object('trang_thai', 'khong_dung_duoc'); end if;
  return (
    select jsonb_build_object('trang_thai', 'hop_le', 'ten', n.ten, 'ten_truong', public.ten_nguoi(n.truong_nhom),
      'so_thanh_vien', (select count(*) from public.nhom_thanh_vien tv where tv.nhom_id = n.id),
      'so_chu', (select count(distinct g.chu_id) from public.can_cua_nhom(n.id) g),
      'so_can', (select count(*) from public.can_cua_nhom(n.id)),
      'da_vao', exists (select 1 from public.nhom_thanh_vien tv where tv.sale_id = v_nguoi and tv.nhom_id = n.id),
      'nhom_khac', exists (select 1 from public.nhom_thanh_vien tv where tv.sale_id = v_nguoi and tv.nhom_id <> n.id),
      'sai_vai', exists (select 1 from public.profiles p where p.id = v_nguoi and p.vai_chon = 'chu_nha')) -- chưa chọn vai thì app đang chọn sẵn vai sale
    from public.nhom_sale n where n.id = v_nhom);
end $$;

-- YC14.1 bước 5, YC14.1-NT5, YC14-H4, YC14-H5: vào nhóm bằng link. Bấm lại không thêm lần nữa. Tối đa 20 người.
create or replace function public.fn_vao_nhom(p_ma text) returns text
language plpgsql security definer set search_path = ''
as $$
declare v_nguoi uuid := public.can_dang_nhap(); v_nhom uuid := public.nhom_cua_link(p_ma); v_n public.nhom_sale; v_cu uuid;
begin
  perform public.kiem_la_sale(v_nguoi);
  select * into v_n from public.nhom_sale where id = v_nhom and giai_tan_luc is null for update;
  if not found then raise exception 'Link mời vào nhóm không còn dùng được' using errcode = 'P0001'; end if;
  select nhom_id into v_cu from public.nhom_thanh_vien where sale_id = v_nguoi;
  if v_cu = v_n.id then return 'da_o_nhom'; end if;
  if v_cu is not null then
    raise exception 'Bạn đang ở một nhóm khác. Rời nhóm đó rồi mở lại link này.' using errcode = 'P0001';
  end if;
  if (select count(*) from public.nhom_thanh_vien where nhom_id = v_n.id) >= 20 then
    raise exception 'Nhóm đã đủ 20 người' using errcode = 'P0001';
  end if;
  insert into public.nhom_thanh_vien (sale_id, nhom_id) values (v_nguoi, v_n.id) on conflict (sale_id) do nothing;
  if not found then raise exception 'Bạn đang ở một nhóm khác. Rời nhóm đó rồi mở lại link này.' using errcode = 'P0001'; end if;
  insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
  values (v_n.truong_nhom, 'nhom_co_nguoi_vao', jsonb_build_object('ten_nhom', v_n.ten, 'ten_sale', public.ten_nguoi(v_nguoi)), 'nhom', v_n.id);
  return 'da_vao';
end $$;

-- YC14.2 bước 5, YC14.2-NT5: thành viên tự rời. Yêu cầu đang chờ ở căn không còn thấy thì hủy (như bỏ nguồn, YC10.2).
create or replace function public.fn_roi_nhom() returns void
language plpgsql security definer set search_path = ''
as $$
declare v_nguoi uuid := public.can_dang_nhap(); v_n public.nhom_sale;
begin
  select n.* into v_n from public.nhom_thanh_vien tv join public.nhom_sale n on n.id = tv.nhom_id where tv.sale_id = v_nguoi for update;
  if not found then raise exception 'Bạn không ở nhóm nào' using errcode = '42501'; end if;
  if v_n.truong_nhom = v_nguoi then
    raise exception 'Trưởng nhóm không rời nhóm được. Bạn có thể giải tán nhóm.' using errcode = 'P0001';
  end if;
  update public.yeu_cau_dat_phong y set trang_thai = 'da_huy', tra_loi_luc = now()
  where y.sale_id = v_nguoi and y.trang_thai = 'cho' and y.can_id in (select public.can_qua_nhom(v_nguoi))
    and y.can_id not in (select d.can_id from public.can_truc_tiep(v_nguoi) d);
  delete from public.nhom_thanh_vien where sale_id = v_nguoi;
  insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
  values (v_n.truong_nhom, 'nhom_co_nguoi_roi', jsonb_build_object('ten_nhom', v_n.ten, 'ten_sale', public.ten_nguoi(v_nguoi)), 'nhom', v_n.id);
end $$;

-- YC14.2 bước 3, YC14.2-NT3: trưởng nhóm xóa thành viên. Đặt phòng đã chốt giữ nguyên; yêu cầu đang chờ giữ như khi bị ngừng (PQ10.SALE).
create or replace function public.fn_xoa_thanh_vien(p_sale_id uuid) returns void
language plpgsql security definer set search_path = ''
as $$
declare v_n public.nhom_sale := public.khoa_nhom_cua_truong();
begin
  if p_sale_id = v_n.truong_nhom then raise exception 'Trưởng nhóm không tự xóa mình được' using errcode = 'P0001'; end if;
  delete from public.nhom_thanh_vien where nhom_id = v_n.id and sale_id = p_sale_id;
  if not found then raise exception 'Người này không còn trong nhóm' using errcode = '42501'; end if;
  insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
  values (p_sale_id, 'nhom_bi_xoa', jsonb_build_object('ten_nhom', v_n.ten), 'nhom', v_n.id);
end $$;

-- YC14-H5: trưởng nhóm giải tán nhóm; mọi thành viên mất nguồn chung, giữ nguồn riêng.
create or replace function public.fn_giai_tan_nhom() returns void
language plpgsql security definer set search_path = ''
as $$
declare v_n public.nhom_sale := public.khoa_nhom_cua_truong();
begin
  update public.nhom_sale set giai_tan_luc = now() where id = v_n.id;
  update public.nhom_link set thu_hoi_luc = now() where nhom_id = v_n.id and thu_hoi_luc is null;
  insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
  select tv.sale_id, 'nhom_giai_tan', jsonb_build_object('ten_nhom', v_n.ten), 'nhom', v_n.id
  from public.nhom_thanh_vien tv where tv.nhom_id = v_n.id and tv.sale_id <> v_n.truong_nhom;
  delete from public.nhom_thanh_vien where nhom_id = v_n.id;
end $$;

-- YC14 "Trưởng nhóm thấy đặt phòng và tiền chênh", QD30, PQ15.SALE: đặt phòng tính cho nhóm = đặt phòng chưa hủy, sale đứng tên,
-- của chủ nhà đã từng đồng ý cho nhóm, ghi từ lúc sale vào nhóm. Đặt phòng khác của sale không vào đây.
create or replace function public.booking_cua_nhom(p_nhom uuid, p_sale uuid) returns setof uuid
language sql stable security definer set search_path = ''
as $$
  select b.id
  from public.nhom_thanh_vien tv
  join public.booking b on b.sale_id = tv.sale_id and b.trang_thai <> 'da_huy' and b.tao_luc >= tv.vao_luc
  join public.can c on c.id = b.can_id and c.loai = 'co_lich'
  join public.nhom_nguon ng on ng.nhom_id = tv.nhom_id and ng.chu_id = c.nguoi_giu and ng.dong_y_luc is not null
  where tv.nhom_id = p_nhom and tv.sale_id = p_sale
$$;

-- YC14.2, YC11-H1, QT3.2: số đặt phòng theo ngày nhận trong tháng; tiền chênh chia đều theo đêm, lẻ dồn đêm cuối, tính các đêm
-- trong tháng (cùng cách với fn_thong_ke_sale).
create or replace function public.so_lieu_thanh_vien(p_nhom uuid, p_sale uuid, p_thang date, out so int, out chenh bigint)
language sql stable security definer set search_path = ''
as $$
  with bk as (
    select b.id, b.ngay_nhan, coalesce(r.tien_thu_khach, b.tien_phong) as ban
    from public.booking_cua_nhom(p_nhom, p_sale) x(id)
    join public.booking b on b.id = x.id
    left join public.booking_rieng r on r.booking_id = b.id and r.nguoi_id = p_sale
  ), dem as (
    select bd.dem, bk.ban - sum(bd.tien) over w as tong, count(*) over w as so,
           row_number() over (partition by bk.id order by bd.dem desc) = 1 as cuoi
    from bk join public.booking_dem bd on bd.booking_id = bk.id
    window w as (partition by bk.id)
  )
  select (select count(*)::int from bk where date_trunc('month', bk.ngay_nhan) = date_trunc('month', p_thang)),
         coalesce((select sum(floor(d.tong::numeric / d.so)
                    + case when d.cuoi then d.tong - floor(d.tong::numeric / d.so) * d.so else 0 end)
                   from dem d where date_trunc('month', d.dem) = date_trunc('month', p_thang)), 0)::bigint
$$;

-- YC14.2 bước 1, 4, YC14.2-NT1, NT2, NT4, PQ22.SALE, PQ10.SALE, PQ15.SALE: màn nhóm của người gọi. Số của người khác chỉ trưởng
-- nhóm nhận được. Yêu cầu chờ chủ ở căn chung cả nhóm thấy: tên sale, căn, ngày; không khách, không giá.
create or replace function public.fn_nhom_cua_toi(p_thang date default null) returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_thang date := date_trunc('month', coalesce(p_thang, public.local_today()))::date;
  v_n public.nhom_sale;
  v_truong boolean;
begin
  select n.* into v_n from public.nhom_thanh_vien tv join public.nhom_sale n on n.id = tv.nhom_id
  where tv.sale_id = v_nguoi and n.giai_tan_luc is null;
  if not found then return jsonb_build_object('co_nhom', false); end if;
  v_truong := v_n.truong_nhom = v_nguoi;
  return (
    with tv as (
      select t.sale_id, t.vao_luc, public.ten_nguoi(t.sale_id) as ten, s.so, s.chenh
      from public.nhom_thanh_vien t
      left join lateral public.so_lieu_thanh_vien(v_n.id, t.sale_id, v_thang) s on v_truong or t.sale_id = v_nguoi
      where t.nhom_id = v_n.id
    )
    select jsonb_build_object(
      'co_nhom', true, 'nhom_id', v_n.id, 'ten', v_n.ten, 'la_truong', v_truong, 'thang', v_thang,
      'truong', (select jsonb_build_object('ten', public.ten_nguoi(p.id), 'so_dien_thoai', p.so_dien_thoai,
                                           'da_xoa', p.da_xoa_luc is not null) from public.profiles p where p.id = v_n.truong_nhom),
      'nhom_so', case when v_truong then (select sum(so) from tv) end,
      'nhom_chenh', case when v_truong then (select sum(chenh) from tv) end,
      'toi_so', (select so from tv where sale_id = v_nguoi),
      'toi_chenh', (select chenh from tv where sale_id = v_nguoi),
      'cho_chu', coalesce((
        select jsonb_agg(jsonb_build_object('id', y.id, 'ten_sale', tv.ten, 'la_toi', y.sale_id = v_nguoi, 'ma_can', c.ma_can,
                                            'ten_toa', tn.ten, 'ngay_nhan', y.ngay_nhan, 'ngay_tra', y.ngay_tra)
                         order by y.gui_luc desc, y.id)
        from public.yeu_cau_dat_phong y
        join tv on tv.sale_id = y.sale_id
        join public.can c on c.id = y.can_id
        left join public.toa_nha tn on tn.id = c.toa_nha_id
        where y.trang_thai = 'cho' and not public.yeu_cau_qua_han(y)
          and y.can_id in (select g.can_id from public.can_cua_nhom(v_n.id) g)), '[]'::jsonb),
      'thanh_vien', (select jsonb_agg(jsonb_build_object('sale_id', tv.sale_id, 'ten', tv.ten, 'la_truong', tv.sale_id = v_n.truong_nhom,
                                                         'la_toi', tv.sale_id = v_nguoi, 'so', tv.so, 'chenh', tv.chenh)
                                      order by tv.sale_id <> v_n.truong_nhom, tv.vao_luc, tv.sale_id) from tv),
      'nguon', coalesce((
        select jsonb_agg(jsonb_build_object('chu_id', ng.chu_id, 'ten_chu', public.ten_nguoi(ng.chu_id), 'trang_thai', ng.trang_thai,
                 'so_can', (select count(*) from public.can_truc_tiep(v_n.truong_nhom) d where d.chu_id = ng.chu_id))
               order by ng.trang_thai <> 'dong_y', public.ten_nguoi(ng.chu_id), ng.chu_id)
        from public.nhom_nguon ng
        where ng.nhom_id = v_n.id and ng.trang_thai <> 'go' and (v_truong or ng.trang_thai = 'dong_y')), '[]'::jsonb)));
end $$;

-- YC14.2 bước 2, S8-04, PQ22.SALE: chi tiết một thành viên, chỉ trưởng nhóm. Không tên khách, không giá bán.
create or replace function public.fn_chi_tiet_thanh_vien(p_sale_id uuid, p_thang date default null) returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_thang date := date_trunc('month', coalesce(p_thang, public.local_today()))::date;
  v_nhom uuid;
begin
  select n.id into v_nhom from public.nhom_sale n
  join public.nhom_thanh_vien tv on tv.nhom_id = n.id and tv.sale_id = p_sale_id
  where n.truong_nhom = v_nguoi and n.giai_tan_luc is null;
  if v_nhom is null then raise exception 'Không tìm thấy thành viên' using errcode = '42501'; end if;
  return (
    select jsonb_build_object('sale_id', p_sale_id, 'ten', public.ten_nguoi(p_sale_id),
      'so_dien_thoai', p.so_dien_thoai, 'vao_ngay', (tv.vao_luc at time zone 'Asia/Ho_Chi_Minh')::date, 'thang', v_thang,
      'so', s.so, 'chenh', s.chenh,
      'dang_lam', coalesce((
        select jsonb_agg(to_jsonb(x) order by x.ngay_nhan, x.id) from (
          select y.id, 'cho'::text as loai, c.ma_can, tn.ten as ten_toa, y.ngay_nhan, y.ngay_tra
          from public.yeu_cau_dat_phong y join public.can c on c.id = y.can_id left join public.toa_nha tn on tn.id = c.toa_nha_id
          where y.sale_id = p_sale_id and y.trang_thai = 'cho' and not public.yeu_cau_qua_han(y)
            and y.can_id in (select g.can_id from public.can_cua_nhom(v_nhom) g)
          union all
          select b.id, 'da_chot', c.ma_can, tn.ten, b.ngay_nhan, b.ngay_tra
          from public.booking_cua_nhom(v_nhom, p_sale_id) bn(id) join public.booking b on b.id = bn.id
          join public.can c on c.id = b.can_id left join public.toa_nha tn on tn.id = c.toa_nha_id
          where b.ngay_tra > public.local_today()) x), '[]'::jsonb))
    from public.nhom_thanh_vien tv
    join public.profiles p on p.id = tv.sale_id
    cross join lateral public.so_lieu_thanh_vien(v_nhom, p_sale_id, v_thang) s
    where tv.sale_id = p_sale_id);
end $$;

-- YC14.3, QD30, PQ22.CHU: các nhóm đã xin dùng căn của người gọi. Chủ thấy tên nhóm, trưởng nhóm, tên thành viên (ai sẽ xem giá),
-- không thấy tiền chênh hay đặt phòng của nhóm.
create or replace function public.fn_nhom_xin_chia()
returns table (nhom_id uuid, ten text, ten_truong text, trang_thai text, so_can int, thanh_vien text[], xin_luc timestamptz)
language plpgsql stable security definer set search_path = ''
as $$
declare v_nguoi uuid := public.can_dang_nhap();
begin
  return query
  select n.id, n.ten, public.ten_nguoi(n.truong_nhom), ng.trang_thai,
         (select count(*)::int from public.can_truc_tiep(n.truong_nhom) d where d.chu_id = v_nguoi),
         array(select public.ten_nguoi(tv.sale_id) from public.nhom_thanh_vien tv
               where tv.nhom_id = n.id and tv.sale_id <> n.truong_nhom order by public.ten_nguoi(tv.sale_id), tv.sale_id),
         ng.xin_luc
  from public.nhom_nguon ng
  join public.nhom_sale n on n.id = ng.nhom_id and n.giai_tan_luc is null
  join public.profiles p on p.id = n.truong_nhom and p.da_xoa_luc is null
  where ng.chu_id = v_nguoi and ng.trang_thai <> 'go'
  order by ng.trang_thai <> 'cho', ng.xin_luc desc, n.id;
end $$;

-- YC14.3, QD30, PQ22.CHU: chủ nhà đồng ý, từ chối, tắt hay bật lại cho một nhóm. Chỉ chủ của nguồn đó; bấm lại không ghi thêm.
create or replace function public.fn_tra_loi_nhom(p_nhom_id uuid, p_cho boolean) returns text
language plpgsql security definer set search_path = ''
as $$
declare v_nguoi uuid := public.can_dang_nhap(); v_ng public.nhom_nguon; v_n public.nhom_sale; v_moi text;
begin
  if p_cho is null then raise exception 'Chưa chọn đồng ý hay không' using errcode = 'P0001'; end if;
  select * into v_ng from public.nhom_nguon where nhom_id = p_nhom_id and chu_id = v_nguoi and trang_thai <> 'go' for update;
  select * into v_n from public.nhom_sale where id = p_nhom_id and giai_tan_luc is null;
  if v_ng.nhom_id is null or v_n.id is null then raise exception 'Nhóm này không còn xin dùng căn của bạn' using errcode = '42501'; end if;
  v_moi := case when p_cho then 'dong_y' when v_ng.trang_thai = 'dong_y' then 'tat'
                when v_ng.trang_thai = 'cho' then 'tu_choi' else v_ng.trang_thai end;
  if v_moi = v_ng.trang_thai then return v_moi; end if;
  update public.nhom_nguon set trang_thai = v_moi, chu_chan = not p_cho,
    dong_y_luc = case when p_cho then coalesce(dong_y_luc, now()) else dong_y_luc end
  where nhom_id = p_nhom_id and chu_id = v_nguoi;
  insert into public.thong_bao (nguoi_nhan, loai, noi_dung, doi_tuong_loai, doi_tuong_id)
  values (v_n.truong_nhom, 'nhom_chu_tra_loi',
          jsonb_build_object('ten_chu', public.ten_nguoi(v_nguoi), 'ten_nhom', v_n.ten, 'tra_loi', v_moi), 'nhom', v_n.id);
  return v_moi;
end $$;

revoke execute on function
  public.can_truc_tiep(uuid), public.can_cua_nhom(uuid), public.can_qua_nhom(uuid), public.tg_ket_noi_dong_nhom(), public.ten_nguoi(uuid),
  public.khoa_nhom_cua_truong(), public.kiem_la_sale(uuid), public.kiem_ten_nhom(text), public.ghi_nguon_nhom(public.nhom_sale, uuid[]),
  public.nhom_cua_link(text), public.booking_cua_nhom(uuid, uuid), public.so_lieu_thanh_vien(uuid, uuid, date)
  from public, anon, authenticated;
revoke execute on function
  public.fn_tao_nhom(text, uuid[]), public.fn_sua_nhom(text, uuid[]), public.fn_nguon_de_chia(), public.fn_lay_link_nhom(),
  public.fn_doi_link_nhom(), public.fn_xem_link_nhom(text), public.fn_vao_nhom(text), public.fn_roi_nhom(), public.fn_xoa_thanh_vien(uuid),
  public.fn_giai_tan_nhom(), public.fn_nhom_cua_toi(date), public.fn_chi_tiet_thanh_vien(uuid, date), public.fn_nhom_xin_chia(),
  public.fn_tra_loi_nhom(uuid, boolean)
  from public, anon;
grant execute on function
  public.fn_tao_nhom(text, uuid[]), public.fn_sua_nhom(text, uuid[]), public.fn_nguon_de_chia(), public.fn_lay_link_nhom(),
  public.fn_doi_link_nhom(), public.fn_xem_link_nhom(text), public.fn_vao_nhom(text), public.fn_roi_nhom(), public.fn_xoa_thanh_vien(uuid),
  public.fn_giai_tan_nhom(), public.fn_nhom_cua_toi(date), public.fn_chi_tiet_thanh_vien(uuid, date), public.fn_nhom_xin_chia(),
  public.fn_tra_loi_nhom(uuid, boolean)
  to authenticated;

-- YC14, YC10.1 bước 2: căn chung của nhóm vào Nguồn phòng, ket_noi_id trống khi sale chưa kết nối riêng với chủ đó.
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
    and (k.trang_thai = 'chu_ngung' or (k.trang_thai = 'da_ket_noi' and chu.da_xoa_luc is not null));
end $function$;

-- YC14, PQ2.SALE: đặt phòng ở căn chung thì sale có số chủ nhà để liên hệ; tình trạng cọc vẫn chỉ theo kết nối riêng.
CREATE OR REPLACE FUNCTION public.fn_sale_xem_dat_phong(p_booking_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_kq jsonb;
begin
  select jsonb_build_object(
           'id', b.id, 'can_id', b.can_id, 'ma_can', c.ma_can, 'ten_toa', tn.ten, 'so_phong_ngu', c.so_phong_ngu,
           'ten_chu', coalesce(chu.ten_hien_thi, chu.ten),
           'sdt_chu', case when chu.da_xoa_luc is null and (k.trang_thai = 'da_ket_noi' or public.can_chia_se_cho_sale(v_nguoi, b.can_id)) then chu.so_dien_thoai end,
           'ngay_nhan', b.ngay_nhan, 'ngay_tra', b.ngay_tra, 'trang_thai', b.trang_thai,
           'tien_phong', b.tien_phong, 'gia_ban', coalesce(r.tien_thu_khach, b.tien_phong),
           'tien_chenh', coalesce(r.tien_thu_khach, b.tien_phong) - b.tien_phong,
           'da_coc', case when k.trang_thai = 'da_ket_noi' and k.xem_coc
                          then coalesce(b.trang_thai_tien, 'chua_coc') <> 'chua_coc' end,
           'ghi_giup', b.nguon = 'chu_ghi',
           'sua_gan_nhat', (select jsonb_build_object('luc', tb.tao_luc, 'noi_dung', tb.noi_dung)
                            from public.thong_bao tb
                            where tb.nguoi_nhan = v_nguoi and tb.loai = 'chu_sua_dat_phong'
                              and tb.doi_tuong_loai = 'booking' and tb.doi_tuong_id = b.id
                            order by tb.tao_luc desc, tb.id limit 1))
    into v_kq
  from public.booking b
  join public.can c on c.id = b.can_id
  join public.profiles chu on chu.id = c.nguoi_giu
  left join public.toa_nha tn on tn.id = c.toa_nha_id
  left join public.ket_noi k on k.chu_id = c.nguoi_giu and k.sale_id = v_nguoi
  left join public.booking_rieng r on r.booking_id = b.id and r.nguoi_id = v_nguoi
  where b.id = p_booking_id and b.sale_id = v_nguoi and c.nguoi_giu <> v_nguoi and c.loai = 'co_lich'
    and b.nguon <> 'sale_tu_ghi';
  if v_kq is null then
    raise exception 'Không tìm thấy đặt phòng' using errcode = '42501';
  end if;
  return v_kq;
end $function$;

-- YC14, PQ2.CHU: chủ nhà thấy số của sale đặt căn qua nhóm đã được chủ đồng ý.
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
         case when ps.da_xoa_luc is null and (exists (
             select 1 from public.ket_noi k
             where k.chu_id = c.nguoi_giu and k.sale_id = b.sale_id and k.trang_thai = 'da_ket_noi')
             or public.can_chia_se_cho_sale(b.sale_id, b.can_id))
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

CREATE OR REPLACE FUNCTION public.yeu_cau_cho_chu(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    'id', y.id, 'can_id', y.can_id, 'ma_can', c.ma_can, 'ten_toa', t.ten,
    'sale_id', y.sale_id, 'ten_sale', coalesce(s.ten_hien_thi, s.ten),
    'sdt_sale', case when s.da_xoa_luc is null
                      and (exists (select 1 from public.ket_noi k
                                where k.chu_id = c.nguoi_giu and k.sale_id = y.sale_id and k.trang_thai = 'da_ket_noi')
                            or public.can_chia_se_cho_sale(y.sale_id, y.can_id))
                     then nullif(btrim(coalesce(s.so_dien_thoai, '')), '') end,
    'so_dat_phong', (select count(*) from public.booking b
                     join public.can cb on cb.id = b.can_id
                     where cb.nguoi_giu = c.nguoi_giu and b.sale_id = y.sale_id and b.trang_thai <> 'da_huy'),
    'con_ket_noi', public.can_chia_se_cho_sale(y.sale_id, y.can_id),
    'ngay_nhan', y.ngay_nhan, 'ngay_tra', y.ngay_tra, 'so_dem', y.ngay_tra - y.ngay_nhan,
    'gia_chu_dem', to_jsonb(y.gia_chu_dem), 'tong_gia_chu', (select sum(x)::bigint from unnest(y.gia_chu_dem) x),
    'loi_nhan', y.loi_nhan,
    'trang_thai', case when public.yeu_cau_qua_han(y) then 'het_han' else y.trang_thai end,
    'ly_do_tu_choi', y.ly_do_tu_choi, 'gui_luc', y.gui_luc, 'han_luc', y.han_luc, 'booking_id', y.booking_id,
    'trung_voi', case when y.trang_thai = 'cho' and not public.yeu_cau_qua_han(y)
                      then public.yeu_cau_trung_voi(y.id) else '[]'::jsonb end,
    'trung', public.yeu_cau_trung_chi_tiet(y.id),
    'da_tu_choi_theo', public.yeu_cau_tu_choi_theo(y.id))
  from public.yeu_cau_dat_phong y
  join public.can c on c.id = y.can_id
  left join public.toa_nha t on t.id = c.toa_nha_id
  join public.profiles s on s.id = y.sale_id
  where y.id = p_id
$function$;
