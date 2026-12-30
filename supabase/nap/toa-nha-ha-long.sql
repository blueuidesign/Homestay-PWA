-- Danh sách tòa chung cư, căn hộ du lịch ở Hạ Long cho ô chọn tòa nhà (YC3.4 bước 29, US70). Tùng 30/12/2026: "thêm các tòa chung cư
-- ở Hạ Long vào dropdown cho người dùng chọn, người dùng có thể thêm mới".
-- Chạy tay trên từng database, chạy lại được: tòa đã có (không phân biệt hoa thường) thì giữ nguyên, kể cả tòa người dùng tự thêm.
-- Không nằm trong migration vì đây là dữ liệu; sửa tên, gộp tòa trùng ở trang quản trị (YC13, Q4 Tòa nhà).
-- Nguồn: tìm trên mạng và lời trong họp 30/12/2026, chờ Tùng soát. "Bim 17 tầng", "Bim 30 tầng" chỉ theo lời họp.
insert into public.toa_nha (ten, khu_vuc, home247_dat_san)
select v.ten, v.khu_vuc, true
from (values
  ('A La Carte Hạ Long Bay', null),
  ('Aria Bay', null),
  ('Bim 17 tầng', null),
  ('Bim 30 tầng', null),
  ('Citadines Marina', null),
  ('Dragon Castle', 'Bãi Cháy'),
  ('Green Bay Garden', null),
  ('Green Bay Premium (Bim 24 tầng)', null),
  ('ICON40', null),
  ('Lạc Hồng Lotus', null),
  ('Mon Bay', null),
  ('Newlife', null),
  ('Ramada Hạ Long Bay View', null),
  ('Sky M', 'Hòn Gai'),
  ('The Holiday Hạ Long', null),
  ('The Sapphire Residence', null),
  ('Times Garden', null)
) as v(ten, khu_vuc)
on conflict (lower(btrim(ten))) do nothing;
