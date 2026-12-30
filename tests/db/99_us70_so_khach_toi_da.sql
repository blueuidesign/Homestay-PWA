-- US70 · Số khách tối đa: người lớn, trẻ em, thay ô số giường (YC3.2 Luật kiểm, YC3.4-NT5, YC3.5-NT4, YC10.3; Tùng 30/12/2026).
select t.fixture();
-- Chạy câu lệnh, mong bị từ chối với đúng mã lỗi và đúng câu (QT5.5: câu tiếng Việt, không phải lỗi chung).
create or replace function t.loi_cau(cau text, ma_mong text, cau_mong text, ten text) returns void
language plpgsql as $$
declare ma text; cau_loi text;
begin
  begin
    execute cau;
  exception when others then
    get stacked diagnostics ma = returned_sqlstate, cau_loi = message_text;
    if ma = ma_mong and cau_loi = cau_mong then
      raise notice 'ok - %', ten;
    else
      raise notice 'not ok - % (ra: % "%", mong: % "%")', ten, ma, cau_loi, ma_mong, cau_mong;
    end if;
    return;
  end;
  raise notice 'not ok - % (không bị từ chối)', ten;
end $$;
grant execute on function t.loi_cau(text, text, text, text) to anon, authenticated;


select t.bang(public.chu_so_khach(4::smallint, 2::smallint) || '|' || coalesce(public.chu_so_khach(4::smallint, 0::smallint), '-')
              || '|' || coalesce(public.chu_so_khach(null, null), '-'), '4 người lớn, 2 trẻ em|4 người lớn|-',
              'YC3.4-NT5 chữ số khách: đủ hai số, trẻ em 0 thì bỏ, chưa nhập thì trống');

select t.dang_nhap(t.id('hoa'));
select t.khong_loi($$select public.fn_tao_can(p_ma_can => '8101', p_so_phong_ngu => 2, p_nguoi_lon => 4, p_tre_em => 2, p_client_id => gen_random_uuid())$$,
                   'YC3.4-NT5 thêm căn 4 người lớn, 2 trẻ em thì qua');
select t.bang(t.gt($$(select nguoi_lon || '|' || tre_em from public.v_can_cua_toi where ma_can = '8101')$$), '4|2',
              'YC3.4-NT5 danh sách căn đọc đúng 4 người lớn, 2 trẻ em');
select t.khong_loi($$select public.fn_tao_can(p_ma_can => '8102', p_so_phong_ngu => 2, p_client_id => gen_random_uuid())$$,
                   'YC3.4-NT5 không nhập số khách vẫn thêm được');
select t.loi_cau($$select public.fn_tao_can(p_ma_can => '8103', p_so_phong_ngu => 2, p_tre_em => 51, p_client_id => gen_random_uuid())$$,
                 'P0001', 'Số trẻ em từ 0 đến 50', 'YC3.2-NT8 51 trẻ em thì bị từ chối bằng câu');
select t.loi_cau($$select public.fn_tao_can(p_ma_can => '8103', p_so_phong_ngu => 2, p_nguoi_lon => 0, p_client_id => gen_random_uuid())$$,
                 'P0001', 'Số người lớn từ 1 đến 50', 'YC3.2-NT8 0 người lớn thì bị từ chối bằng câu');
select t.khong_loi($$select public.fn_sua_can(t.can('1509'), '{"tre_em": 1}'::jsonb)$$, 'YC3.5-NT4 sửa riêng số trẻ em thì qua');
select t.bang(t.gt($$(select coalesce(nguoi_lon::text, '-') || '|' || coalesce(tre_em::text, '-') from public.v_can_cua_toi where id = t.can('1509'))$$),
              '3|1', 'YC3.5-NT4 sửa trẻ em không đụng số người lớn');
-- Bản app cũ còn mở trên máy vẫn gửi so_giuong: không lỗi, không đổi số khách.
select t.khong_loi($$select public.fn_tao_can(p_ma_can => '8104', p_so_phong_ngu => 2, p_so_giuong => 3, p_client_id => gen_random_uuid())$$,
                   'YC3.2-NT2 bản app cũ gửi so_giuong vẫn thêm được căn');
select t.thoat();

-- Sale được chia sẻ thấy số khách ở chi tiết căn và ở lịch (YC7.4-NT4, YC7.1).
select t.dang_nhap(t.id('hung'));
select t.bang((public.fn_sale_chi_tiet_can(t.can('1509'), '2026-10-10', '2026-10-12') ->> 'nguoi_lon') || '|' || (public.fn_sale_chi_tiet_can(t.can('1509'), '2026-10-10', '2026-10-12') ->> 'tre_em'),
              '3|1', 'YC7.4-NT4 sale thấy số người lớn, trẻ em của 1509');
select t.thoat();
select t.dang_nhap(t.id('nga'));
select t.ok((public.fn_sale_chi_tiet_can(t.can('1509'), '2026-10-10', '2026-10-12') ->> 'nguoi_lon') is null, 'YC7.4-NT4 PQ1.SALE sale chưa kết nối không đọc được số khách');
select t.thoat();
