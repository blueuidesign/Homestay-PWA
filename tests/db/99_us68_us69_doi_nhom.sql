-- US68, US69 · Đội nhóm sale (YC14, QD30). Hùng là trưởng nhóm; Lan, Nga là thành viên; Chị Hoa là chủ nhà của căn chung.
select t.fixture();
create temp table n (k text primary key, v text);
grant all on n to anon, authenticated;
create or replace function pg_temp.v(p text) returns text language sql as $$ select v from n where k = p $$;
create or replace function pg_temp.nhom() returns jsonb language sql as $$ select public.fn_nhom_cua_toi('2027-01-01') $$;

-- ===== Danh mục, PQ22 =====
select t.bang((select count(*) from pg_class where relname in ('nhom_sale','nhom_thanh_vien','nhom_nguon','nhom_link') and relrowsecurity), 4::bigint,
              'PQ22 bốn bảng nhóm bật RLS');
select t.ok(not has_table_privilege('authenticated','public.nhom_sale','select') and not has_table_privilege('authenticated','public.nhom_thanh_vien','insert')
            and not has_table_privilege('authenticated','public.nhom_nguon','update') and not has_table_privilege('authenticated','public.nhom_link','select'),
            'PQ22 app không đọc, ghi thẳng bảng nhóm');
select t.bang((select count(*) from pg_proc p where p.pronamespace='public'::regnamespace and has_function_privilege('anon', p.oid, 'execute')
               and (p.proname ~ 'nhom$|nhom_|thanh_vien|can_truc_tiep|nguon_de_chia|ten_nguoi') and p.proname not in ('booking_dem')), 0::bigint,
              'PQ22.LINK khách chưa đăng nhập không gọi được hàm nào của nhóm');
select t.ok(not has_function_privilege('authenticated','public.so_lieu_thanh_vien(uuid,uuid,date)','execute')
            and not has_function_privilege('authenticated','public.can_cua_nhom(uuid)','execute')
            and not has_function_privilege('authenticated','public.can_truc_tiep(uuid)','execute')
            and not has_function_privilege('authenticated','public.booking_cua_nhom(uuid,uuid)','execute')
            and not has_function_privilege('authenticated','public.ten_nguoi(uuid)','execute')
            and not has_function_privilege('authenticated','public.ghi_nguon_nhom(public.nhom_sale,uuid[])','execute'),
            'PQ22 hàm nội bộ của nhóm không gọi thẳng được');

-- ===== YC14.1-NT3: tạo nhóm =====
select t.dang_nhap(t.id('hoa'));
select t.loi($$select public.fn_tao_nhom('Nhóm chủ')$$, '42501', 'YC14.1 chủ nhà không tạo được nhóm');
select t.dang_nhap(t.id('hung'));
select t.loi($$select public.fn_tao_nhom('  ')$$, 'Chưa nhập tên nhóm', 'YC14.1-NT2 tên trống thì database từ chối');
select t.loi(format($$select public.fn_tao_nhom('X', array[%L]::uuid[])$$, t.id('tuan')), '42501', 'YC14.1 không chia được căn của chủ nhà chưa kết nối');
select t.khong_loi(format($$insert into n values ('nhom', public.fn_tao_nhom('Sale Bãi Cháy', array[%L]::uuid[])::text)$$, t.id('hoa')), 'YC14.1-NT3 tạo nhóm được');
select t.bang(pg_temp.nhom()->>'la_truong', 'true', 'YC14.1-NT3 người tạo là trưởng nhóm');
select t.bang((select string_agg(x->>'ten_chu' || ':' || (x->>'trang_thai'), ',') from jsonb_array_elements(pg_temp.nhom()->'nguon') x), 'Chị Hoa:cho',
              'YC14.1-NT3 YC14-H2 nhóm có đúng nguồn đã chọn, đang chờ chủ nhà');
select t.loi($$select public.fn_tao_nhom('Nhóm hai')$$, 'P0001', 'YC14-H4 đang ở một nhóm thì không tạo nhóm nữa');
insert into n values ('link', public.fn_lay_link_nhom());
select t.bang(public.fn_lay_link_nhom(), pg_temp.v('link'), 'YC14.1-NT4 lấy link hai lần ra cùng một link');

-- ===== YC14.1-NT5: mở link, vào nhóm; chủ chưa đồng ý thì chưa thấy căn =====
select t.dang_nhap(t.id('nga'));
select t.bang(public.fn_xem_link_nhom(pg_temp.v('link'))->>'ten_truong', 'Sale Hùng', 'YC14.1-NT5 xem trước có người mời');
select t.bang(public.fn_xem_link_nhom(pg_temp.v('link'))->>'so_can', '0', 'YC14.1-NT5 QD30 chủ chưa đồng ý thì chưa có căn chung');
select t.bang(public.fn_xem_link_nhom('sai')->>'trang_thai', 'khong_dung_duoc', 'YC14.1 mã sai thì link không dùng được');
select t.ok(not (public.fn_xem_link_nhom(pg_temp.v('link'))::text ~* 'gia|ma_can|dien_thoai'), 'PQ22.LINK xem trước không có giá, mã căn, số điện thoại');
select t.bang(pg_temp.nhom()->>'co_nhom', 'false', 'PQ22 chưa bấm Vào nhóm thì không thấy gì của nhóm');
select t.bang(public.fn_vao_nhom(pg_temp.v('link')), 'da_vao', 'YC14.1-NT5 vào nhóm được');
select t.bang(public.fn_vao_nhom(pg_temp.v('link')), 'da_o_nhom', 'YC14.1-NT5 bấm lại không vào lần hai');
select t.bang(t.so('select 1 from public.can'), 0::bigint, 'QD30 YC14-H2 chủ nhà chưa đồng ý thì thành viên không thấy căn nào');
select t.bang(t.so('select 1 from public.gia_thang'), 0::bigint, 'QD30 chủ nhà chưa đồng ý thì thành viên không thấy giá');
select t.dang_nhap(t.id('lan'));
select t.bang(public.fn_vao_nhom(pg_temp.v('link')), 'da_vao', 'YC14.1-NT5 Lan vào nhóm');
select t.dang_nhap(t.id('hoa'));
select t.bang(public.fn_xem_link_nhom(pg_temp.v('link'))->>'sai_vai', 'true', 'YC14.1 tài khoản chủ nhà được báo nhóm chỉ dành cho sale');
select t.loi(format($$select public.fn_vao_nhom(%L)$$, pg_temp.v('link')), '42501', 'YC14.1 chủ nhà không vào nhóm sale được');

-- ===== YC14.3: chủ nhà trả lời =====
select t.bang((select ten || '|' || ten_truong || '|' || trang_thai || '|' || so_can || '|' || array_to_string(thanh_vien, ',') from public.fn_nhom_xin_chia()),
              'Sale Bãi Cháy|Sale Hùng|cho|2|Sale Lan,Sale Nga', 'YC14.3-NT1 chủ nhà thấy nhóm nào xin, ai trong nhóm');
select t.bang((select count(*) from public.thong_bao where loai = 'nhom_xin_chia'), 1::bigint, 'YC14.3-NT1 chủ nhà có một thông báo');
select t.dang_nhap(t.id('tuan'));
select t.loi(format('select public.fn_tra_loi_nhom(%L, true)', pg_temp.v('nhom')), '42501', 'YC14.3-NT4 PQ22.CHU chủ nhà khác không đồng ý thay được');
select t.dang_nhap(t.id('hung'));
select t.loi(format('select public.fn_tra_loi_nhom(%L, true)', pg_temp.v('nhom')), '42501', 'YC14.3-NT4 trưởng nhóm không tự đồng ý được');
select t.dang_nhap(t.id('hoa'));
select t.bang(public.fn_tra_loi_nhom(pg_temp.v('nhom')::uuid, true), 'dong_y', 'YC14.3-NT2 chủ nhà đồng ý');
select t.dang_nhap(t.id('nga'));
select t.bang((select string_agg(ma_can, ',' order by ma_can) from public.can), '1509,3402', 'YC14.3-NT2 đồng ý rồi thì thành viên thấy căn chung');
select t.ok(t.so('select 1 from public.gia_thang') > 0, 'YC14.3-NT2 QD7 thấy căn thì thấy giá chủ nhà');
select t.bang((select string_agg(ma_can || ':' || ten_chu || ':' || coalesce(ket_noi_id::text, 'nhom'), ',' order by ma_can) from public.fn_tab_can_sale() where nhom = 'nguon'),
              '1509:Chị Hoa:nhom,3402:Chị Hoa:nhom', 'YC14.1-NT5 tab Căn có căn chung');
select t.bang(t.so('select 1 from public.booking'), 0::bigint, 'KT-DB.3.5 thành viên vẫn không đọc bảng booking');
select t.dang_nhap(t.id('lan'));
select t.bang((select string_agg(ma_can, ',' order by ma_can) from public.can), '1509,3402', 'YC14.1-NT5 Lan: nguồn riêng (1509) và căn chung, không trùng dòng');
select t.bang((select count(*) from public.fn_tab_can_sale() where nhom = 'nguon'), 2::bigint, 'YC14.1-NT5 tab Căn của Lan không lặp căn');
select t.dang_nhap(t.id('hung'));
select t.bang((select string_agg(ma_can, ',' order by ma_can) from public.can where loai = 'tu_nhap'), 'Villa Tuần Châu', 'YC14-H3 căn tự nhập vẫn của Hùng');
select t.dang_nhap(t.id('nga'));
select t.bang(t.so($$select 1 from public.can where loai = 'tu_nhap'$$), 0::bigint, 'YC14-H3 thành viên không thấy căn tự nhập của trưởng nhóm');

-- ===== Đặt phòng qua nhóm =====
select t.thoat();
insert into public.gia_thang (can_id, thang, gia_thuong, gia_cuoi_tuan)
select c, m, 800000, 800000 from unnest(array[t.can('1509'), t.can('3402')]) c,
  (select distinct date_trunc('month', public.local_today() + i)::date m from generate_series(0, 60, 15) i) x on conflict do nothing;
select t.dang_nhap(t.id('nga'));
select t.khong_loi(format($$insert into n select 'yc', (public.fn_gui_yeu_cau(%L, public.local_today() + 10, public.local_today() + 12, null, null))->>'id'$$, t.can('3402')),
                   'YC14 YC9.1 thành viên gửi yêu cầu cho căn chung được');
select t.dang_nhap(t.id('lan'));
select t.bang((select string_agg((x->>'ten_sale') || ' ' || (x->>'ma_can') || ' ' || (x->>'la_toi'), ',') from jsonb_array_elements(pg_temp.nhom()->'cho_chu') x),
              'Sale Nga 3402 false', 'YC14.2-NT2 thành viên khác thấy ai đang chờ chủ căn nào');
select t.ok(not (pg_temp.nhom()::text ~ 'khach|loi_nhan|gia_'), 'YC14.2-NT2 QD11 dòng chờ chủ không có khách, lời nhắn, giá');
select t.dang_nhap(t.id('hoa'));
select t.bang((public.fn_chu_xem_yeu_cau(pg_temp.v('yc')::uuid))->>'sdt_sale', '0900000005', 'YC14 PQ2.CHU chủ nhà thấy số của sale gửi qua nhóm');
select t.khong_loi(format('select public.fn_chap_nhan_yeu_cau(%L)', pg_temp.v('yc')), 'YC14 YC9.2 chủ nhà nhận yêu cầu của thành viên');
select t.dang_nhap(t.id('nga'));
select t.bang((select public.fn_sale_xem_dat_phong(b.id)->>'sdt_chu' from public.v_booking_cua_sale b), '0900000001', 'YC14 thành viên có số chủ nhà để liên hệ');

-- ===== YC14.2-NT1, NT4: số đặt phòng và tiền chênh tháng 1/2027 =====
select t.thoat();
select t.tao_booking('h1', t.can('1509'), '2027-01-02', '2027-01-04', 2000000, t.id('hung'));
select t.tao_booking('l1', t.can('1509'), '2027-01-05', '2027-01-06', 1000000, t.id('lan'));
select t.tao_booking('l2', t.can('1509'), '2027-01-30', '2027-02-02', 3000000, t.id('lan'));
select t.tao_booking('l3', t.can('1509'), '2027-01-20', '2027-01-21', 1000000, t.id('lan'));
update public.booking set tao_luc = now() - interval '1 day' where id = t.b('l3');
select t.tao_booking('l4', t.can('1103'), '2027-01-20', '2027-01-21', 1000000, t.id('lan'));
delete from public.booking_rieng where booking_id = any (array[t.b('h1'), t.b('l1'), t.b('l2'), t.b('l3'), t.b('l4')]);
insert into public.booking_rieng (booking_id, nguoi_id, ten_khach, tien_thu_khach) values
  (t.b('h1'), t.id('hung'), 'Khách A', 2400000), (t.b('l1'), t.id('lan'), 'Khách B', 1300000), (t.b('l2'), t.id('lan'), 'Khách C', 3600000),
  (t.b('l3'), t.id('lan'), 'Khách D', 9000000), (t.b('l4'), t.id('lan'), 'Khách E', 9000000);
select t.dang_nhap(t.id('hung'));
select t.bang((select string_agg((x->>'ten') || ' ' || (x->>'so') || ' ' || (x->>'chenh'), ',' order by x->>'ten') from jsonb_array_elements(pg_temp.nhom()->'thanh_vien') x
               where x->>'ten' <> 'Sale Nga'), 'Sale Hùng 1 400000,Sale Lan 2 700000',
              'YC14.2-NT1 QT3.2 số từng người: đêm tháng 2, đặt phòng trước khi vào nhóm, chủ nhà ngoài nhóm không tính');
select t.bang((pg_temp.nhom()->>'nhom_so')::int, (select sum((x->>'so')::int)::int from jsonb_array_elements(pg_temp.nhom()->'thanh_vien') x),
              'YC14.2-NT1 tổng nhóm bằng tổng từng người');
select t.ok(not (public.fn_chi_tiet_thanh_vien(t.id('lan'), '2027-01-01')::text ~ 'Khách|gia_ban|thu_khach'), 'YC14.2 QD11 chi tiết thành viên không có tên khách, giá bán');
select t.bang(public.fn_chi_tiet_thanh_vien(t.id('lan'), '2027-01-01')->>'chenh', '700000', 'YC14.2 chi tiết thành viên cùng số với màn nhóm');
select t.dang_nhap(t.id('lan'));
select t.bang((select count(*) from jsonb_array_elements(pg_temp.nhom()->'thanh_vien') x where x->>'la_toi' = 'false' and (x->>'so' is not null or x->>'chenh' is not null)), 0::bigint,
              'YC14.2-NT4 PQ15.SALE thành viên không nhận số của người khác');
select t.ok(pg_temp.nhom()->>'nhom_so' is null and pg_temp.nhom()->>'nhom_chenh' is null, 'YC14.2-NT4 thành viên không nhận tổng của nhóm');
select t.bang(pg_temp.nhom()->>'toi_chenh', '700000', 'YC14.2-NT4 thành viên thấy số của mình');
select t.loi(format('select public.fn_chi_tiet_thanh_vien(%L)', t.id('hung')), '42501', 'YC14.2-NT4 thành viên không mở được chi tiết người khác');
select t.loi(format('select public.fn_xoa_thanh_vien(%L)', t.id('nga')), '42501', 'PQ22.SALE thành viên không xóa được người khác');
select t.loi($$select public.fn_lay_link_nhom()$$, '42501', 'PQ22.SALE thành viên không lấy được link mời');
select t.loi($$select public.fn_giai_tan_nhom()$$, '42501', 'PQ22.SALE thành viên không giải tán được nhóm');
select t.dang_nhap(t.id('hoa'));
select t.bang(pg_temp.nhom()->>'co_nhom', 'false', 'PQ22.CHU chủ nhà không thấy màn nhóm, tiền chênh');
select t.ok(not ((select to_jsonb(x) from public.fn_nhom_xin_chia() x)::text ~ 'chenh|so_dat|dien_thoai'), 'PQ22.CHU PQ15.CHU chủ nhà không nhận tiền chênh, số điện thoại thành viên');

-- ===== Chủ ngừng riêng một thành viên; chủ tắt, bật lại =====
select t.thoat();
update public.ket_noi set trang_thai = 'chu_ngung' where id = t.kn('hoa', 'lan');
select t.dang_nhap(t.id('lan'));
select t.bang(t.so('select 1 from public.can'), 0::bigint, 'YC14 PQ17.CHU chủ đã ngừng riêng Lan thì Lan không thấy lại căn qua nhóm');
select t.dang_nhap(t.id('hoa'));
select t.bang(public.fn_tra_loi_nhom(pg_temp.v('nhom')::uuid, false), 'tat', 'YC14.3-NT3 chủ nhà tắt chia sẻ');
select t.dang_nhap(t.id('nga'));
select t.bang(t.so('select 1 from public.can'), 0::bigint, 'YC14.3-NT3 tắt rồi thì thành viên không thấy căn');
select t.loi(format($$select public.fn_gui_yeu_cau(%L, public.local_today() + 20, public.local_today() + 21, null, null)$$, t.can('3402')), '42501', 'YC14.3-NT3 tắt rồi thì không gửi yêu cầu được');
select t.bang(t.so('select 1 from public.v_booking_cua_sale'), 1::bigint, 'YC14.3-NT3 đặt phòng đã chốt vẫn của sale');
select t.dang_nhap(t.id('hung'));
select t.khong_loi($$select public.fn_sua_nhom('Sale Bãi Cháy', '{}')$$, 'YC14-H5 trưởng nhóm bỏ nguồn');
select t.khong_loi(format($$select public.fn_sua_nhom('Nhóm mới', array[%L]::uuid[])$$, t.id('hoa')), 'YC14-H5 trưởng nhóm thêm lại nguồn, đổi tên');
select t.bang(pg_temp.nhom()->'nguon'->0->>'trang_thai', 'tat', 'YC14.3-NT3 chủ đã tắt thì bỏ rồi thêm lại không xin lại được');
select t.bang(pg_temp.nhom()->>'ten', 'Nhóm mới', 'YC14-H5 đổi tên nhóm');
select t.dang_nhap(t.id('hoa'));
select t.bang(public.fn_tra_loi_nhom(pg_temp.v('nhom')::uuid, true), 'dong_y', 'YC14.3-NT3 chủ nhà bật lại');
select t.dang_nhap(t.id('nga'));
select t.bang(t.so('select 1 from public.can'), 2::bigint, 'YC14.3-NT3 bật lại thì thấy căn');

-- ===== YC14.2-NT3, NT5: rời nhóm, xóa khỏi nhóm =====
select t.khong_loi(format($$select public.fn_gui_yeu_cau(%L, public.local_today() + 20, public.local_today() + 21, null, null)$$, t.can('3402')), 'YC14.2 Nga có yêu cầu đang chờ');
select t.khong_loi('select public.fn_roi_nhom()', 'YC14.2-NT5 rời nhóm được');
select t.bang(t.so('select 1 from public.can'), 0::bigint, 'YC14.2-NT5 rời nhóm thì mất căn chung');
select t.bang((select count(*) from public.yeu_cau_dat_phong where trang_thai = 'cho'), 0::bigint, 'YC14.2-NT5 yêu cầu đang chờ ở căn chung hủy theo');
select t.thoat();
update public.ket_noi set trang_thai = 'da_ket_noi' where id = t.kn('hoa', 'lan');
select t.dang_nhap(t.id('hung'));
select t.loi('select public.fn_roi_nhom()', 'P0001', 'YC14-H5 trưởng nhóm không rời nhóm, chỉ giải tán');
select t.khong_loi(format('select public.fn_xoa_thanh_vien(%L)', t.id('lan')), 'YC14.2-NT3 trưởng nhóm xóa thành viên');
select t.dang_nhap(t.id('lan'));
select t.bang((select string_agg(ma_can, ',') from public.can), '1509', 'YC14.2-NT3 người bị xóa mất căn chung, giữ nguồn riêng');
select t.ok((public.fn_thong_ke_sale('2027-01-01')->>'so_dat_phong')::int >= 2, 'YC14.2-NT3 đặt phòng đã làm vẫn ở thống kê của họ');

-- ===== Link đổi, kết nối của trưởng nhóm mất, giải tán =====
select t.dang_nhap(t.id('hung'));
insert into n values ('link2', public.fn_doi_link_nhom());
select t.dang_nhap(t.id('nga'));
select t.loi(format('select public.fn_vao_nhom(%L)', pg_temp.v('link')), 'P0001', 'YC14-H5 link cũ hết dùng sau khi đổi');
select t.bang(public.fn_vao_nhom(pg_temp.v('link2')), 'da_vao', 'YC14-H5 link mới dùng được');
select t.bang(t.so('select 1 from public.can'), 2::bigint, 'YC14 vào sau khi chủ đã đồng ý thì thấy căn ngay (đồng ý một lần cho cả nhóm)');
select t.dang_nhap(t.id('hoa'));
select t.khong_loi(format('select public.fn_ngung_cho_xem(%L)', t.kn('hoa', 'hung')), 'YC14 chủ nhà ngừng trưởng nhóm');
select t.dang_nhap(t.id('nga'));
select t.bang(t.so('select 1 from public.can'), 0::bigint, 'YC14 PQ17.CHU chủ ngừng trưởng nhóm thì cả nhóm mất căn');
select t.thoat();
update public.ket_noi set trang_thai = 'da_ket_noi' where id = t.kn('hoa', 'hung');
select t.dang_nhap(t.id('nga'));
select t.bang(t.so('select 1 from public.can'), 0::bigint, 'YC14 QD30 trưởng nhóm kết nối lại không tự bật lại cho nhóm');
select t.dang_nhap(t.id('hung'));
select t.khong_loi('select public.fn_giai_tan_nhom()', 'YC14-H5 giải tán nhóm');
select t.bang(pg_temp.nhom()->>'co_nhom', 'false', 'YC14-H5 giải tán rồi thì không còn nhóm');
select t.dang_nhap(t.id('nga'));
select t.bang(pg_temp.nhom()->>'co_nhom', 'false', 'YC14-H5 thành viên cũng không còn nhóm');
select t.loi(format('select public.fn_vao_nhom(%L)', pg_temp.v('link2')), 'P0001', 'YC14-H5 link của nhóm đã giải tán không dùng được');
select t.khach();
select t.ok(t.ma_loi(format('select public.fn_xem_link_nhom(%L)', pg_temp.v('link2'))) = '42501', 'KT-DB.3.1 khách chưa đăng nhập không xem được link nhóm');
select t.thoat();
