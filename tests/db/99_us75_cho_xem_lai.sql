-- US75 · Cho sale đã ngừng xem lại (YC6.2 bước 8, QD31). Chị Hoa ngừng Sale Hùng, Sale Lan rồi mở lại.
select t.fixture();
create temp table n (k text primary key, v text);
grant all on n to anon, authenticated;
create or replace function pg_temp.v(p text) returns text language sql as $$ select v from n where k = p $$;
create or replace function pg_temp.kn(p uuid) returns text language sql security definer as
$$ select trang_thai || '|' || pham_vi || '|' || xem_coc || '|' || sale_an || '|' || (ngung_luc is null) from public.ket_noi where id = p $$;
create or replace function pg_temp.can_hoa() returns text language sql as
$$ select coalesce(string_agg(ma_can, ',' order by ma_can), '') from public.can where nguoi_giu = t.id('hoa') $$;

select t.ok(has_function_privilege('authenticated', 'public.fn_cho_xem_lai(uuid)', 'execute')
            and not has_function_privilege('anon', 'public.fn_cho_xem_lai(uuid)', 'execute')
            and not has_function_privilege('anon', 'public.fn_ds_sale_cua_toi()', 'execute'),
            'YC6.2 PQ17.LINK người chưa đăng nhập không gọi được lệnh cho xem lại, danh sách sale');

-- ===== Chuẩn bị: phạm vi của Lan chỉ 1509, cọc tắt; Hoa lấy link mời rồi mới ngừng =====
insert into public.ket_noi (id, chu_id, sale_id, trang_thai, nguon, pham_vi)
values ('00000000-0000-0000-0003-000000000009', t.id('hoa'), t.id('nga'), 'da_ket_noi', 'link_moi', 'tat_ca');
update public.ket_noi set xem_coc = false where id = t.kn('hoa', 'lan');
insert into n select 'lan_truoc', pg_temp.kn(t.kn('hoa', 'lan'));
select t.dang_nhap(t.id('hoa'));
insert into n select 'link', ma from public.fn_lay_link_moi();
select public.fn_ngung_cho_xem(t.kn('hoa', 'lan')), public.fn_ngung_cho_xem(t.kn('hoa', 'hung'));
select t.bang((select string_agg(ten || ':' || cho_xem_lai, ',' order by ten) from public.fn_ds_sale_cua_toi()),
              'Sale Hùng:true,Sale Lan:true,Sale Nga:false', 'YC6.2-NT10 chỉ dòng chủ đã ngừng mới cho xem lại được');

-- ===== YC6.2-NT11: bị ngừng rồi "Bỏ khỏi danh sách" vẫn không tự nối lại được =====
select t.dang_nhap(t.id('lan'));
select public.fn_sale_bo_dong_chu(t.kn('hoa', 'lan'));
select t.loi($$select public.fn_sale_bo_dong_chu(t.kn('hoa', 'lan'))$$, 'P0001', 'YC10.2-NT6 bỏ dòng lần hai thì báo không còn ở nguồn phòng');
select t.bang((select count(*) from public.fn_tab_can_sale() where chu_id = t.id('hoa')), 0::bigint, 'YC10.2-NT6 dòng Chị Hoa đã ẩn với Lan');
select t.loi($$select public.fn_them_lich_link_moi(pg_temp.v('link'))$$, '42501',
             'YC6.2-NT11 QD31 Lan bị ngừng, bỏ dòng rồi mở link mời còn hạn: database từ chối');
select t.bang(pg_temp.can_hoa(), '', 'YC6.2-NT11 Lan không thấy căn nào của Chị Hoa');
select t.thoat();
select t.bang(pg_temp.kn(t.kn('hoa', 'lan')), 'chu_ngung|chon_can|false|true|false', 'YC6.2-NT11 kết nối vẫn là chủ ngừng');
-- Vào nhóm có nguồn của Chị Hoa cũng không thấy lại.
insert into public.nhom_sale (id, ten, truong_nhom) values ('00000000-0000-0000-0009-000000000001', 'Nhóm Nga', t.id('nga'));
insert into public.nhom_thanh_vien (sale_id, nhom_id) values (t.id('nga'), '00000000-0000-0000-0009-000000000001'), (t.id('lan'), '00000000-0000-0000-0009-000000000001');
insert into public.nhom_nguon (nhom_id, chu_id, trang_thai, dong_y_luc) values ('00000000-0000-0000-0009-000000000001', t.id('hoa'), 'dong_y', now());
select t.ok((select count(*) from public.can_cua_nhom('00000000-0000-0000-0009-000000000001')) > 0, 'YC14 nhóm có căn chung của Chị Hoa');
select t.dang_nhap(t.id('lan'));
select t.bang(pg_temp.can_hoa(), '', 'YC6.2-NT11 YC14 Lan bị ngừng, bỏ dòng rồi vào nhóm: vẫn không thấy căn của Chị Hoa');
select t.thoat();
delete from public.nhom_sale where id = '00000000-0000-0000-0009-000000000001';

-- ===== YC6.2-NT12: chỉ chủ của kết nối mở lại được =====
select t.dang_nhap(t.id('tuan'));
select t.loi($$select public.fn_cho_xem_lai(t.kn('hoa', 'lan'))$$, '42501', 'YC6.2-NT12 PQ17.CHU Anh Tuấn không mở lại được sale của Chị Hoa');
select t.dang_nhap(t.id('lan'));
select t.loi($$select public.fn_cho_xem_lai(t.kn('hoa', 'lan'))$$, '42501', 'YC6.2-NT12 PQ17.SALE Lan không tự mở lại cho mình được');

-- ===== YC6.2-NT10: Chị Hoa cho Lan xem lại =====
select t.dang_nhap(t.id('hoa'));
select t.bang(t.gt($$select nhom || '|' || coalesce(so_dien_thoai, '-') || '|' || cho_xem_lai from public.fn_ds_sale_cua_toi() where ten = 'Sale Lan'$$),
              'da_ngung|-|true', 'YC6.2-NT10 Lan đã bỏ dòng: Chị Hoa vẫn mở lại được, không thấy số');
select t.bang(public.fn_cho_xem_lai(t.kn('hoa', 'lan')), 'da_ket_noi', 'YC6.2-NT10 Chị Hoa cho Lan xem lại được');
select t.bang(public.fn_cho_xem_lai(t.kn('hoa', 'lan')), 'da_ket_noi', 'YC6.2-NT10 bấm lần hai không lỗi');
select t.thoat();
select t.bang(pg_temp.kn(t.kn('hoa', 'lan')), pg_temp.v('lan_truoc'), 'YC6.2-NT10 phạm vi căn và "Tình trạng cọc" như trước lúc ngừng');
select t.bang((select count(*) from public.thong_bao where nguoi_nhan = t.id('lan') and loai = 'chu_dong_y_ket_noi'), 1::bigint,
              'YC6.2-NT10 Lan nhận đúng một thông báo');
select t.dang_nhap(t.id('lan'));
select t.bang(pg_temp.can_hoa(), '1509', 'YC6.2-NT10 PQ3.SALE Lan thấy lại đúng căn 1509');
select t.ok(t.so($$select * from public.gia_thang where can_id = t.can('1509')$$) > 0, 'YC6.2-NT10 PQ5.SALE Lan thấy lại giá');
select t.thoat();
select t.bang(split_part(pg_temp.kn(t.kn('hoa', 'hung')), '|', 1), 'chu_ngung', 'YC6.2-NT10 mở lại Lan không đổi Sale Hùng');

-- ===== Không mở lại được: sale tự bỏ, sale đã xóa tài khoản =====
update public.ket_noi set trang_thai = 'sale_bo', ngung_luc = now() where id = '00000000-0000-0000-0003-000000000009';
update public.profiles set so_dien_thoai = null, da_xoa_luc = now() where id = t.id('hung');
select t.dang_nhap(t.id('hoa'));
select t.loi($$select public.fn_cho_xem_lai('00000000-0000-0000-0003-000000000009')$$, 'P0001', 'YC6.2-NT12 QD31 sale tự bỏ lịch thì chủ không tự nối lại được');
select t.loi($$select public.fn_cho_xem_lai(t.kn('hoa', 'hung'))$$, 'P0001', 'YC6.2-NT12 QD13 sale đã xóa tài khoản thì không mở lại');
select t.bang((select string_agg(ten || ':' || nhom || ':' || cho_xem_lai, ',' order by ten) from public.fn_ds_sale_cua_toi() where ten in ('Sale Hùng', 'Sale Nga')),
              'Sale Hùng:da_ngung:false,Sale Nga:da_ngung:false', 'YC6.2-NT12 hai dòng này không có nút cho xem lại');
select t.thoat();
