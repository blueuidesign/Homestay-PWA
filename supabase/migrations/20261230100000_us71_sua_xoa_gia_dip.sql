-- US71 · Sửa, xóa một dải giá ngày lễ hay dịp đặc biệt đã lưu (YC4.3 bước 9, 10; YC4-H2 Tùng giao làm 30/12/2026).
-- Đặt phòng đã ghi giữ nguyên tiền: giá dịp chỉ đọc lúc điền sẵn và lúc hiện lịch giá.

-- YC4.3 bước 10, PQ5.CHU, HV5: xóa một dải của căn mình giữ. Dải không còn hay của người khác thì cùng một câu.
create function public.fn_xoa_gia_dip(p_id uuid) returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_nguoi uuid := public.can_dang_nhap();
  v_can uuid;
begin
  select c.id into v_can from public.gia_dip g join public.can c on c.id = g.can_id
  where g.id = p_id and c.nguoi_giu = v_nguoi and c.an_luc is null
  for update of c;
  if not found then
    raise exception 'Không tìm thấy giá dịp này' using errcode = 'P0001';
  end if;
  delete from public.gia_dip where id = p_id;
  -- YC4 "Dữ liệu": mọi lệnh đổi giá cập nhật lúc lịch đổi của căn.
  update public.can set lich_doi_luc = now() where id = v_can;
end $$;
revoke execute on function public.fn_xoa_gia_dip(uuid) from public, anon, authenticated;
grant execute on function public.fn_xoa_gia_dip(uuid) to authenticated;

-- YC4.3 bước 9, YC4.3 Luật kiểm, PQ5.CHU, QT5.5: sửa là bỏ dải cũ rồi lưu dải mới trong cùng một lệnh, nên dùng lại mọi luật
-- kiểm và câu lỗi của fn_luu_gia_dip, và dải không tự báo trùng với chính nó. Bị từ chối thì cả lệnh quay lui, dải cũ còn nguyên.
create function public.fn_sua_gia_dip(p_id uuid, p_tu_ngay date, p_den_ngay date, p_ten text, p_gia bigint, p_la_ngay_le boolean)
returns uuid
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_can uuid;
begin
  select g.can_id into v_can from public.gia_dip g where g.id = p_id;
  perform public.fn_xoa_gia_dip(p_id);
  return public.fn_luu_gia_dip(v_can, p_tu_ngay, p_den_ngay, p_ten, p_gia, p_la_ngay_le);
end $$;
revoke execute on function public.fn_sua_gia_dip(uuid, date, date, text, bigint, boolean) from public, anon, authenticated;
grant execute on function public.fn_sua_gia_dip(uuid, date, date, text, bigint, boolean) to authenticated;
