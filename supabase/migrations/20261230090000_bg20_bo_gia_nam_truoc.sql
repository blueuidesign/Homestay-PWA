-- BG20 · Tháng chưa đặt giá thì là chưa có giá, không lấy giá cùng tháng năm trước (QT5.3, YC4.2-NT9; Tùng 30/12/2026:
-- "giá 2027 không tự lấy theo 2026"). Bỏ quy tắc của BG16. Mọi chỗ đọc giá tháng (lịch giá, giá một đêm, sao chép giá, tiền
-- điền sẵn) đều qua hàm này nên chỉ sửa ở đây. Không đụng dòng nào trong gia_thang, không đụng booking.

-- QT5.3 bước 3, PQ5: giá tháng đặt cho đúng tháng chứa ngày p_ngay; chưa đặt thì không trả dòng nào. Hàm nội bộ, app không gọi.
create or replace function public.gia_thang_ap_dung(p_can_id uuid, p_ngay date)
returns table (gia_thuong bigint, gia_cuoi_tuan bigint)
language sql stable security definer set search_path = ''
as $$
  select g.gia_thuong, g.gia_cuoi_tuan
  from public.gia_thang g
  where g.can_id = p_can_id and g.thang = date_trunc('month', p_ngay)::date
$$;
revoke execute on function public.gia_thang_ap_dung(uuid, date) from public, anon, authenticated;
