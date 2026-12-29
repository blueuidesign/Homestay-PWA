-- US67 · Tòa nhà ở trang quản trị (YC13.3, QT6.3, PQ21 vai ADMIN). YC13.3-NT1 đến NT5 ở lớp database.
-- Viết trước migration (US67-TA1, CL14.5): task sau không sửa file này.
select t.fixture();
update auth.users set email = 'quantri@example.invalid' where id = t.id('quantri');
update auth.users set email = 'hoa@example.invalid' where id = t.id('hoa');

-- Dữ liệu: tòa trùng "Icon 40" do Chị Hoa thêm, có căn 3402. Fixture có ICON40, Sapphire đặt sẵn.
select t.dang_nhap(t.id('hoa'));
select public.fn_them_toa('Icon 40 ');
select t.thoat();
update public.can set toa_nha_id = (select id from public.toa_nha where ten = 'Icon 40') where id = t.can('3402');

-- NT1: quản trị viên đặt sẵn ICON40 (đã có), À La Carte, Sapphire (đã có) thì chủ nhà mới thấy cả ba, cờ đặt sẵn.
select t.dang_nhap(t.id('quantri'));
select public.fn_quan_tri_luu_toa(null, 'À La Carte', 'Bãi Cháy');
select t.thoat();
select t.dang_nhap(t.id('tuan'));
select t.bang((select array_agg(ten order by ten collate "C") from public.toa_nha where home247_dat_san),
              array['ICON40', 'Sapphire', 'À La Carte'], 'YC13.3-NT1 chủ nhà thấy ba tòa Home247 đặt sẵn ở CN5-A1b');
select t.bang((select khu_vuc from public.toa_nha where ten = 'À La Carte'), 'Bãi Cháy', 'YC13.3-NT1 tòa đặt sẵn có khu vực');
select t.thoat();

-- Luật kiểm: tên trống, tên trùng tòa khác (YC13-H7).
select t.dang_nhap(t.id('quantri'));
select t.loi($$select public.fn_quan_tri_luu_toa(null, '  ', null)$$, 'Nhập tên tòa', 'YC13.3 tên trống bị từ chối');
select t.loi($$select public.fn_quan_tri_luu_toa(null, 'sapphire', null)$$, 'Đã có tòa tên này, hãy gộp',
             'YC13.3 YC13-H7 thêm tòa trùng tên (không phân biệt hoa thường) bị từ chối');
select t.loi($$select public.fn_quan_tri_luu_toa(t.toa('icon40'), ' Sapphire', 'Hùng Thắng')$$, 'Đã có tòa tên này, hãy gộp',
             'YC13.3 YC13-H7 đổi tên trùng tòa khác bị từ chối');

-- NT2: quản trị viên thêm tòa và lưu thì chủ nhà thấy.
select public.fn_quan_tri_luu_toa(null, 'Green Bay', 'Hùng Thắng');
-- Sửa tên, khu vực của tòa đặt sẵn: giữ cờ.
select public.fn_quan_tri_luu_toa(t.toa('sapphire'), 'Sapphire Hạ Long', 'Bãi Cháy');
select t.thoat();
select t.dang_nhap(t.id('hoa'));
select t.bang(t.so($$select * from public.toa_nha where ten = 'Green Bay' and home247_dat_san and khu_vuc = 'Hùng Thắng'$$), 1::bigint,
              'YC13.3-NT2 chủ nhà thấy tòa quản trị viên vừa thêm, cờ đặt sẵn');
select t.bang((select ten || '|' || khu_vuc || '|' || home247_dat_san from public.toa_nha where id = t.toa('sapphire')),
              'Sapphire Hạ Long|Bãi Cháy|true', 'YC13.3 bước 3 sửa tên, khu vực; cờ giữ nguyên');
select t.thoat();

-- NT3: tòa chủ nhà thêm thì quản trị viên thấy "người dùng thêm" (cờ false), kèm số căn để gộp.
select t.dang_nhap(t.id('quantri'));
select t.bang((select (x ->> 'home247_dat_san') || '|' || (x ->> 'so_can')
               from jsonb_array_elements(public.fn_quan_tri_ds_toa()) x where x ->> 'ten' = 'Icon 40'),
              'false|1', 'YC13.3-NT3 quản trị viên thấy tòa chủ nhà thêm là "người dùng thêm", 1 căn');
select t.bang(jsonb_array_length(public.fn_quan_tri_ds_toa()), 5, 'YC13.3 bước 1 danh sách mọi tòa');
-- Sửa tòa người dùng thêm: cờ giữ false.
select public.fn_quan_tri_luu_toa((select id from public.toa_nha where ten = 'Icon 40'), 'Icon 40', 'Bãi Cháy');
select t.bang((select home247_dat_san from public.toa_nha where ten = 'Icon 40'), false, 'YC13.3 sửa tòa người dùng thêm giữ cờ');
select t.loi($$select public.fn_quan_tri_gop_toa(t.toa('icon40'), t.toa('icon40'))$$, 'Chọn tòa khác để gộp',
             'YC13.3 gộp tòa vào chính nó bị từ chối');
select t.thoat();

-- NT4: người không phải quản trị viên ghi tòa ở lệnh trang quản trị bị từ chối, dữ liệu không đổi.
select t.dang_nhap(t.id('hoa'));
select t.loi($$select public.fn_quan_tri_luu_toa(null, 'Tòa Lạ', null)$$, '42501', 'YC13.3-NT4 chủ nhà thêm tòa ở lệnh quản trị bị từ chối');
select t.loi($$select public.fn_quan_tri_luu_toa(t.toa('icon40'), 'ICON 99', null)$$, '42501', 'YC13.3-NT4 chủ nhà sửa tòa bị từ chối');
select t.loi($$select public.fn_quan_tri_gop_toa((select id from public.toa_nha where ten = 'Icon 40'), t.toa('icon40'))$$, '42501',
             'YC13.3-NT4 chủ nhà gộp tòa bị từ chối');
select t.loi($$select public.fn_quan_tri_ds_toa()$$, '42501', 'YC13.3-NT4 chủ nhà đọc danh sách quản trị bị từ chối');
select t.loi($$update public.toa_nha set ten = 'x'$$, '42501', 'YC13.3-NT4 chủ nhà sửa thẳng bảng bị từ chối');
select t.thoat();
select t.dang_nhap(t.id('hung'));
select t.loi($$select public.fn_quan_tri_luu_toa(null, 'Tòa Lạ', null)$$, '42501', 'YC13.3-NT4 sale thêm tòa ở lệnh quản trị bị từ chối');
select t.loi($$delete from public.toa_nha$$, '42501', 'YC13.3-NT4 sale xóa thẳng bảng bị từ chối');
select t.thoat();
select t.bang((select count(*) from public.toa_nha where ten in ('Tòa Lạ', 'ICON 99', 'x')), 0::bigint, 'YC13.3-NT4 dữ liệu không đổi');

-- NT5: gộp "Icon 40" (1 căn) vào ICON40: căn sang ICON40, "Icon 40" không còn.
select t.dang_nhap(t.id('quantri'));
select public.fn_quan_tri_gop_toa((select id from public.toa_nha where ten = 'Icon 40'), t.toa('icon40'));
select t.thoat();
select t.bang((select toa_nha_id from public.can where id = t.can('3402')), t.toa('icon40'), 'YC13.3-NT5 căn của tòa gộp vào thuộc ICON40');
select t.bang(t.so($$select * from public.toa_nha where ten = 'Icon 40'$$), 0::bigint, 'YC13.3-NT5 "Icon 40" không còn trong danh sách tòa');
select t.bang((select toa_nha_id from public.can where id = t.can('1509')), t.toa('icon40'), 'YC13.3-NT5 căn vốn ở ICON40 không đổi');
