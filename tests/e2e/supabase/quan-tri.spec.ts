// Test e2e trang quản trị (YC13), trên Supabase chạy ở máy với hộp thư giả. Email đều giả, đuôi vidu.test.
// Quản trị viên đầu tiên ghi bằng SQL như Tùng làm ở mỗi môi trường (docs/ha-tang/Phat_hanh.md mục 5).
import { expect, test } from '@playwright/test';
import { datQuanTriGoc, emailMoi, idCua, sql, taoTaiKhoan, vaoQuanTri } from './hoTro';

test.describe.configure({ mode: 'serial' });

test('YC13.1-NT1 YC13.1-NT2 quản trị viên đầu tiên đăng nhập bằng mã, thêm người; người đó đăng nhập vào được trang', async ({ page, browser }) => {
  const goc = datQuanTriGoc();
  await vaoQuanTri(page, goc);
  await expect(page.getByRole('heading', { name: 'Quản trị Home247' })).toBeVisible();
  await expect(page.getByText(`${goc} · quản trị viên đầu tiên`)).toBeVisible();

  await page.getByRole('tab', { name: 'Quản trị viên' }).click();
  const dong = emailMoi('dongqt');
  await page.getByLabel('Email người đồng quản trị').fill(dong);
  await page.getByRole('button', { name: 'Thêm' }).click();
  await expect(page.locator('[data-man="Q2"]').getByText(dong)).toBeVisible();
  expect(sql(`select count(*) from public.admins where email = '${dong}' and not la_goc`)).toBe('1');

  const ctx = await browser.newContext();
  const p2 = await ctx.newPage();
  await vaoQuanTri(p2, dong);
  await expect(p2.getByRole('heading', { name: 'Quản trị Home247' })).toBeVisible();
  await p2.getByRole('tab', { name: 'Quản trị viên' }).click();
  await expect(p2.getByLabel('Email người đồng quản trị')).toHaveCount(0);
  await ctx.close();
});

test('YC13.1-NT6 email chưa được thêm đăng nhập được nhưng chỉ thấy Q1-02', async ({ page }) => {
  datQuanTriGoc();
  const ngoai = emailMoi('ngoai');
  await vaoQuanTri(page, ngoai);
  await expect(page.locator('[data-man="Q1-02"]').getByText('Email này không có quyền quản trị')).toBeVisible();
  await page.getByRole('button', { name: 'Đăng xuất' }).click();
  await expect(page.locator('[data-man="Q1"]')).toBeVisible();
});

test('YC13.3-NT2 YC13.3-NT5 quản trị viên thêm tòa ở Q4, rồi gộp tòa trùng có 1 căn vào tòa đó ở Q4-02', async ({ page }) => {
  const goc = datQuanTriGoc();
  const duoi = Date.now().toString(36);
  const ten = `Tòa E2E ${duoi}`;
  const trung = `Toa E2E trung ${duoi}`;
  // Tòa trùng do một chủ nhà thêm, có một căn (ghi bằng SQL như dữ liệu sẵn có).
  const chu = idCua(taoTaiKhoan('chu_nha').email);
  sql(`insert into public.toa_nha (ten, home247_dat_san, tao_boi) values ('${trung}', false, '${chu}');
       insert into public.can (nguoi_giu, loai, ma_can, toa_nha_id)
       values ('${chu}', 'co_lich', 'E2E-${duoi}', (select id from public.toa_nha where ten = '${trung}'))`);
  await vaoQuanTri(page, goc);
  await page.getByRole('tab', { name: 'Tòa nhà' }).click();
  const q4 = page.locator('[data-man="Q4"]');
  await expect(q4.getByText(trung)).toBeVisible();
  await q4.getByRole('button', { name: 'Thêm tòa' }).click();
  await page.getByLabel('Tên tòa').fill(ten);
  await page.getByLabel('Khu vực').fill('Bãi Cháy');
  await page.getByRole('button', { name: 'Lưu' }).click();
  await expect(q4.getByText(ten, { exact: true })).toBeVisible();
  expect(sql(`select home247_dat_san from public.toa_nha where ten = '${ten}'`)).toBe('t');

  await q4.getByText(trung).click();
  await page.getByRole('button', { name: 'Gộp vào tòa khác' }).click();
  await page.locator('[data-man="Q4-02"]').getByRole('radio', { name: new RegExp(`^${ten}`) }).check();
  await page.getByRole('button', { name: 'Gộp', exact: true }).click();
  await page.getByRole('button', { name: 'Bấm lần nữa để gộp' }).click();
  await expect(q4.getByText(ten, { exact: true })).toBeVisible();
  await expect(q4.getByText(trung)).toHaveCount(0);
  expect(sql(`select t.ten from public.can c join public.toa_nha t on t.id = c.toa_nha_id where c.ma_can = 'E2E-${duoi}'`)).toBe(ten);
});
