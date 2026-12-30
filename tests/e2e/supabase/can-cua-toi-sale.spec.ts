// Test e2e US74 · Sale thêm căn, đặt giá, đặt phòng, sửa và xóa đặt phòng trên căn của chính mình (YC10.1, QD5), trên Supabase
// chạy ở máy với hộp thư giả. Tên, email đều giả. Chạy: E2E_SUPABASE=1 npx playwright test tests/e2e/supabase/can-cua-toi-sale.spec.ts
import { expect, test } from '@playwright/test';
import { dangNhapBangMa, idCua, sql, taoTaiKhoan } from './hoTro';

test('YC10.1-NT12 YC10.1-NT13 YC10.1-NT14 sale chưa có căn: thêm căn, đặt giá, đặt phòng, sửa rồi xóa đặt phòng, đều ở phía sale', async ({ page }) => {
  const sale = taoTaiKhoan('sale', 'Sale Có Căn');
  const saleId = idCua(sale.email);
  await dangNhapBangMa(page, sale.email);
  const tab = (ten: string) => page.getByRole('navigation', { name: 'Tab' }).getByRole('button', { name: ten });

  // YC7.1 bước 1: "Thêm căn thủ công" ở màn chưa có nguồn phòng mở form căn tự nhập, không báo "sẽ có ở bản sau".
  await page.getByRole('button', { name: /Thêm căn thủ công/ }).click();
  await expect(page.getByRole('heading', { name: 'Thêm căn tự nhập' })).toBeVisible();
  await page.getByRole('button', { name: 'Quay lại' }).click();

  // NT12: thêm căn của tôi.
  await tab('Căn').click();
  await page.getByRole('button', { name: /Thêm căn của tôi/ }).click();
  await page.getByLabel(/Mã căn/).fill('0812');
  await page.getByRole('button', { name: '2PN', exact: true }).click();
  await page.getByRole('button', { name: /Thêm tòa nhà, mô tả/ }).click();
  await page.getByLabel('Số người lớn').fill('4');
  await page.getByRole('button', { name: 'Thêm căn', exact: true }).click();
  await expect(page.getByRole('heading', { name: 'Căn của tôi · 1' })).toBeVisible();
  const can = sql(`select id from public.can where nguoi_giu = '${saleId}' and ma_can = '0812' and nguoi_lon = 4`);
  expect(can).not.toBe('');

  // Giá: Sửa căn và giá → tab Giá.
  await page.getByRole('button', { name: '0812' }).click();
  const s607 = page.locator('[data-man="S6-07"]');
  await s607.getByRole('button', { name: /^Sửa căn và giá/ }).click();
  await page.getByRole('tab', { name: 'Giá' }).or(page.getByRole('button', { name: 'Giá', exact: true })).first().click();
  await expect(page.getByRole('button', { name: /Đặt giá ngày lễ/ })).toBeVisible();
  await page.getByRole('button', { name: 'Quay lại' }).click();

  // NT13: đặt phòng khi căn chưa có giá: ô tiền trống, gõ tay.
  await s607.getByRole('button', { name: /^Đặt phòng/ }).click();
  await page.getByRole('group', { name: 'Khách / Sale' }).getByRole('button', { name: 'Khách lẻ' }).click();
  await page.getByLabel('Tên khách (không bắt buộc)').fill('Anh Nam');
  await expect(page.getByLabel('Tổng tiền (đ)')).toHaveValue('');
  await page.getByLabel('Tổng tiền (đ)').fill('900000');
  await page.getByRole('button', { name: 'Thêm đặt phòng' }).click();
  await expect(page.getByText('Đã thêm đặt phòng Anh Nam · 0812')).toBeVisible();
  await expect(s607.getByTestId('o-ngay').first()).toContainText('Kín');
  expect(sql(`select tien_phong || '|' || (sale_id is null) from public.booking where can_id = '${can}'`)).toBe('900000|true');

  // NT14: mở lại, sửa tiền, rồi xóa; S6-07 trống lại.
  await s607.getByRole('region', { name: 'Đặt phòng sắp tới' }).getByRole('button', { name: /Anh Nam/ }).click();
  await page.getByRole('button', { name: 'Sửa đặt phòng' }).click();
  await page.getByLabel('Tổng tiền (đ)').fill('1000000');
  await page.getByRole('button', { name: 'Lưu thay đổi' }).click();
  await expect(page.getByText('Đã lưu đặt phòng')).toBeVisible();
  await expect(page.getByText('1.000.000đ').first()).toBeVisible();
  await page.getByRole('button', { name: 'Xóa đặt phòng' }).click();
  await page.getByRole('alertdialog').getByRole('button', { name: /Xóa/ }).last().click();
  await expect(s607.getByRole('region', { name: 'Đặt phòng sắp tới' })).toHaveCount(0);
  await expect(s607.getByTestId('o-ngay').first()).not.toContainText('Kín');

  // Lịch của sale có căn vừa thêm.
  await s607.getByRole('button', { name: 'Quay lại' }).click();
  await tab('Lịch').click();
  await expect(page.getByRole('heading', { name: 'Lịch phòng' })).toBeVisible();
  await expect(page.getByText('Căn của tôi · 1')).toBeVisible();
});
