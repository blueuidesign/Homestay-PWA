// Test e2e các luồng Tùng nhờ thử lại sau họp 30/12/2026: ngày lễ chọn nhanh (YC4.3), sửa đơn của sale (YC5.6), căn chưa có giá
// (YC5.2-NT5), "Thêm chi tiết" (YC5.2-NT10), ngày quá khứ (YC5.3-NT8), thêm sale tại chỗ (YC5.2-NT14). Tên, email, số đều giả.
import { expect, test, type Page } from '@playwright/test';
import { dangNhapBangMa, emailMoi, idCua, sql, taoDatPhongCuaSale, taoTaiKhoan, vaoQuanTri } from './hoTro';

const DIP = 'Lễ 30/4 – 1/5';
const themCan = (chuId: string, ma = '1509') =>
  sql(`insert into public.can (nguoi_giu, ma_can, so_phong_ngu) values ('${chuId}', '${ma}', 2) returning id`).split('\n')[0]!;
const ngay = (them: number) => sql(`select to_char(public.local_today() + ${them}, 'YYYY-MM-DD')`);
async function vao(page: Page, email: string) {
  await dangNhapBangMa(page, email);
  await expect(page.getByRole('navigation', { name: 'Tab' })).toBeVisible();
}

test('YC4.3-NT1 YC13.2 quản trị đặt dải lễ 30/4 năm sau, chủ nhà chọn nhanh ra đúng dải, nới hai đầu, thoát chưa lưu thì mất, lưu rồi sửa và xóa được', async ({ page, browser }) => {
  const nam = Number(ngay(0).slice(0, 4)) + 1;
  const qt = emailMoi('qtle');
  sql(`insert into public.admins (email, la_goc) values ('${qt}', false); delete from public.ngay_le where ten = '${DIP}'`);
  const q = await browser.newPage();
  await vaoQuanTri(q, qt);
  await q.getByRole('tab', { name: 'Ngày lễ' }).click();
  const q3 = q.locator('[data-man="Q3"]');
  while (!(await q3.getByText(`Năm ${nam}`, { exact: true }).isVisible())) await q3.getByRole('button', { name: 'Năm sau' }).click();
  await q3.getByRole('button', { name: 'Thêm dải ngày lễ' }).click();
  await q.getByLabel('Tên dịp').fill(DIP);
  await q.getByLabel('Ngày đầu').fill(`${nam}-04-30`);
  await q.getByLabel('Ngày cuối').fill(`${nam}-05-03`);
  await q.getByRole('button', { name: 'Lưu' }).click();
  await expect(q3.getByText(`30/04/${nam} → 03/05/${nam} · 4 ngày`)).toBeVisible();
  await q.close();

  const chu = taoTaiKhoan('chu_nha', 'Chủ Đặt Giá Lễ');
  const can = themCan(idCua(chu.email));
  await vao(page, chu.email);
  await page.goto(`/can/${can}/gia`);
  const moDip = () => page.getByRole('button', { name: /Đặt giá ngày lễ, dịp đặc biệt/ }).click();
  const tu = page.getByLabel('Từ ngày');
  const den = page.getByLabel('Đến ngày');
  await moDip();
  await page.getByRole('button', { name: DIP }).click();
  await expect(tu).toHaveValue(`${nam}-04-30`);
  await expect(den).toHaveValue(`${nam}-05-03`);
  await expect(page.getByLabel('Tên dịp')).toHaveValue(DIP);
  // Nới thêm một ngày mỗi đầu.
  await tu.fill(`${nam}-04-29`);
  await den.fill(`${nam}-05-04`);
  await expect(page.locator(`[data-ngay="${nam}-04-29"]`)).toHaveAttribute('aria-pressed', 'true');
  await expect(page.locator(`[data-ngay="${nam}-05-04"]`)).toHaveAttribute('aria-pressed', 'true');
  // Thoát khi chưa lưu: không ghi gì, vào lại chọn nhanh vẫn ra dải của quản trị.
  await page.getByRole('button', { name: 'Quay lại' }).click();
  expect(sql(`select count(*) from public.gia_dip where can_id = '${can}'`)).toBe('0');
  await moDip();
  await page.getByRole('button', { name: DIP }).click();
  await expect(tu).toHaveValue(`${nam}-04-30`);
  await page.getByLabel('Giá mỗi đêm (đ)').fill('2500000');
  await page.getByRole('button', { name: 'Lưu giá' }).click();
  const muc = page.getByRole('region', { name: 'Giá ngày lễ' });
  await expect(muc.getByText(DIP)).toBeVisible();
  // YC4.3-NT11, NT12: sửa giá, rồi xóa.
  await muc.getByRole('button', { name: new RegExp(DIP) }).click();
  await page.getByLabel('Giá mỗi đêm (đ)').fill('2700000');
  await page.getByRole('button', { name: 'Lưu giá' }).click();
  await expect(muc.getByText(/2\.700\.000đ|2,7tr/)).toBeVisible();
  await muc.getByRole('button', { name: new RegExp(DIP) }).click();
  await page.getByRole('button', { name: 'Xóa giá này' }).click();
  await page.getByRole('dialog').getByRole('button', { name: 'Xóa giá', exact: true }).click();
  await expect(muc.getByText(DIP, { exact: true })).toHaveCount(0);
  expect(sql(`select count(*) from public.gia_dip where can_id = '${can}'`)).toBe('0');
});

test('YC5.6 đơn của sale: chỉ sửa cọc thì lưu ngay; xin đổi ngày mà sale từ chối thì ngày cũ giữ nguyên, chủ nhà thấy câu báo', async ({ page, browser }) => {
  const chu = taoTaiKhoan('chu_nha', 'Chủ Xin Đổi');
  const sale = taoTaiKhoan('sale', 'Sale Từ Chối');
  const chuId = idCua(chu.email);
  const saleId = idCua(sale.email);
  sql(`insert into public.ket_noi (chu_id, sale_id, trang_thai, nguon) values ('${chuId}', '${saleId}', 'da_ket_noi', 'link_moi')`);
  const b = taoDatPhongCuaSale(themCan(chuId), chuId, saleId, ngay(20), ngay(22), 2200000);
  const goc = `${ngay(20)}|${ngay(22)}`;
  await vao(page, chu.email);

  // Chỉ sửa cọc: nút là "Lưu thay đổi", không phải xin.
  await page.goto(`/dat-phong/${b}/sua`);
  await expect(page.getByLabel('Tổng tiền (đ)')).toHaveValue('2.200.000');
  await page.getByRole('group', { name: 'Trạng thái tiền' }).getByRole('button', { name: 'Đã cọc' }).click();
  await page.getByLabel('Số tiền cọc (đ)').fill('500000');
  await page.getByRole('button', { name: 'Lưu thay đổi' }).click();
  await expect(page.getByText('Đã lưu đặt phòng')).toBeVisible();
  expect(sql(`select trang_thai_tien || '|' || tien_coc from public.booking where id = '${b}'`)).toBe('da_coc|500000');
  expect(sql(`select count(*) from public.doi_ngay where booking_id = '${b}'`)).toBe('0');

  // Xin đổi ngày.
  await page.goto(`/dat-phong/${b}`);
  await page.getByRole('button', { name: 'Sửa đặt phòng' }).click();
  await expect(page.getByLabel('Ngày nhận phòng')).toHaveValue(ngay(20));
  await page.getByLabel('Ngày nhận phòng').fill(ngay(25));
  await expect(page.getByLabel('Tổng tiền (đ)')).toHaveValue(''); // căn chưa có giá: đổi ngày thì ô tiền trống, gõ lại
  await page.getByLabel('Tổng tiền (đ)').fill('2300000');
  await page.getByRole('button', { name: 'Gửi sale xin đổi ngày' }).click();
  await expect(page.getByText('Đã gửi lời xin đổi ngày, chờ sale trả lời')).toBeVisible();

  // Sale từ chối.
  const s = await browser.newPage();
  await vao(s, sale.email);
  const popup = s.getByRole('dialog').getByRole('button', { name: 'Đóng' });
  await s.addLocatorHandler(popup, async () => { await popup.click(); }); // popup thông báo lúc mở app, nếu có
  await s.getByRole('navigation', { name: 'Tab' }).getByRole('button', { name: 'Thống kê' }).click();
  await s.getByRole('button', { name: 'Xem tất cả đặt phòng và yêu cầu' }).click();
  await s.getByRole('button', { name: /Chủ Xin Đổi đã ghi giúp bạn/ }).click();
  await expect(s.getByText(/Chủ Xin Đổi xin đổi thành/)).toBeVisible();
  await s.getByRole('button', { name: 'Từ chối đổi' }).click();
  await expect.poll(() => sql(`select trang_thai from public.doi_ngay where booking_id = '${b}'`)).toBe('tu_choi');
  expect(sql(`select ngay_nhan || '|' || ngay_tra || '|' || tien_phong from public.booking where id = '${b}'`)).toBe(`${goc}|2200000`);
  await s.close();

  await page.goto(`/dat-phong/${b}`);
  await expect(page.getByText(/Lời xin đổi ngày đã bị từ chối/)).toBeVisible();
});

test('YC5.2-NT5 YC5.2-NT10 YC5.3-NT8 YC5.2-NT14 căn chưa có giá, ngày đã qua, thêm sale tại chỗ; "Thêm chi tiết" lưu rồi mở lại còn đủ', async ({ page }) => {
  const chu = taoTaiKhoan('chu_nha', 'Chủ Chưa Đặt Giá');
  const chuId = idCua(chu.email);
  const can = themCan(chuId);
  await vao(page, chu.email);
  await page.getByRole('banner').getByRole('button', { name: 'Đặt phòng' }).click();
  await page.getByLabel('Ngày nhận phòng').fill(ngay(-2));
  await expect(page.getByLabel('Tổng tiền (đ)')).toHaveValue('');
  await expect(page.getByText(/chưa đặt giá/).first()).toBeVisible();

  // Thêm sale ngay trong form, các ô đã nhập giữ nguyên.
  await page.getByRole('button', { name: '+ Sale mới' }).click();
  const tam = page.getByRole('dialog', { name: 'Thêm sale mới' });
  await tam.getByLabel('Tên sale *').fill('Sale Thử');
  await tam.getByLabel('Số điện thoại *').fill('0900111222');
  await tam.getByRole('button', { name: 'Lưu sale' }).click();
  await expect(page.getByRole('button', { name: 'Sale Thử' })).toHaveAttribute('aria-pressed', 'true');
  await expect(page.getByLabel('Ngày nhận phòng')).toHaveValue(ngay(-2));

  await page.getByRole('button', { name: 'Thêm chi tiết' }).click();
  await page.getByRole('button', { name: 'Thêm một khách' }).click();
  const soKhach = await page.locator('output[aria-label="Số khách"]').textContent();
  await page.getByLabel('Giờ nhận').fill('15:30');
  await page.getByLabel('Giờ trả').fill('10:15');
  await page.getByLabel('Ghi chú').fill('Khách xin nhận sớm');
  await page.getByLabel('Tổng tiền (đ)').fill('900000');
  await page.getByRole('button', { name: 'Thêm đặt phòng' }).click();

  // Ngày đã qua: hỏi lại, "Sửa lại ngày" không ghi, "OK, vẫn lưu" mới ghi.
  await page.getByRole('button', { name: 'Sửa lại ngày' }).click();
  expect(sql(`select count(*) from public.booking where can_id = '${can}'`)).toBe('0');
  await page.getByRole('button', { name: 'Thêm đặt phòng' }).click();
  await page.getByRole('button', { name: 'OK, vẫn lưu' }).click();
  await expect(page.getByText('Đã thêm đặt phòng Sale Thử · 1509')).toBeVisible();

  const b = sql(`select id from public.booking where can_id = '${can}'`);
  await page.goto(`/dat-phong/${b}/sua`);
  await expect(page.getByLabel('Tổng tiền (đ)')).toHaveValue('900.000');
  if (!(await page.getByLabel('Giờ nhận').isVisible())) await page.getByRole('button', { name: 'Thêm chi tiết' }).click();
  await expect(page.getByLabel('Giờ nhận')).toHaveValue('15:30');
  await expect(page.getByLabel('Giờ trả')).toHaveValue('10:15');
  await expect(page.getByLabel('Ghi chú')).toHaveValue('Khách xin nhận sớm');
  await expect(page.locator('output[aria-label="Số khách"]')).toHaveText(soKhach!);
});
