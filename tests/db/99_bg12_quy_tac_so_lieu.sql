-- BG12 · Quy tắc Tùng chốt 29/12/2026: công suất khi ghi bù (YC11-H11), mã căn tự nhập dùng lại và căn đã ẩn (YC10-H10).
select t.fixture();
-- Căn thêm ngày 16/10/2026, ghi bù hai đặt phòng 10 đêm trong tháng 10: 20 đêm có khách trên 31 đêm, không quá 100%.
update public.can set an_luc = now() where nguoi_giu = t.id('hoa') and id <> t.can('1509');
update public.can set tao_luc = '2026-10-16 09:00+07' where id = t.can('1509');
select t.tao_booking('G1', t.can('1509'), '2026-10-01', '2026-10-11', 9000000);
select t.tao_booking('G2', t.can('1509'), '2026-10-20', '2026-10-30', 9000000);
update public.can set an_luc = null where nguoi_giu = t.id('hoa');
update public.can set tao_luc = '2027-01-01' where nguoi_giu = t.id('hoa') and id <> t.can('1509');
select t.dang_nhap(t.id('hoa'));
select t.bang((select (k ->> 'so_dem') || '/' || (k ->> 'mau_so') from public.fn_thong_ke_chu('2026-10-01') k), '20/31',
              'YC11.1 YC11-H11 căn thêm 16/10, ghi bù từ 01/10: 20 đêm trên 31');
select t.thoat();
