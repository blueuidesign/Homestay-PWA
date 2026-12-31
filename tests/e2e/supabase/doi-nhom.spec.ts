// US68, US69 · Đội nhóm sale (YC14.1, YC14.2, YC14.3, QD30): ba điện thoại cùng chạy, từ tạo nhóm tới rời nhóm.
// Supabase chạy ở máy, tên giả. ANH_NHOM=<thư mục> thì chụp từng màn.
import { expect, test, type Browser, type Page } from '@playwright/test';
import { dangNhapBangMa, idCua, layMa, nhapMa, sql, taoCanCoAnh, taoTaiKhoan } from './hoTro';

test.describe.configure({ timeout: 90_000 });
const homNay = () => new Date(Date.now() + 7 * 3_600_000).toISOString().slice(0, 10);
const ANH = process.env.ANH_NHOM;
const chup = async (p: Page, ten: string) => { if (ANH) { await p.waitForTimeout(300); await p.screenshot({ path: `${ANH}/${ten}.png`, fullPage: true }); } };
const may = async (b: Browser) => {
  const p = await (await b.newContext(ANH ? { deviceScaleFactor: 2 } : {})).newPage();
  p.setDefaultTimeout(15_000);
  // YC12.1: mở lại app khi có thông báo mới thì popup phủ lên; đóng nó như người dùng.
  await p.addLocatorHandler(p.getByTestId('s106-nen'), async () => { await p.getByRole('dialog').getByRole('button', { name: 'Đóng' }).click(); });
  return p;
};
const tab = (p: Page, ten: string) => p.getByRole('navigation', { name: 'Tab' }).getByRole('button', { name: ten }).click();
const moNhom = async (p: Page) => { await p.goto('/'); await tab(p, 'Cá nhân'); await p.getByRole('button', { name: 'Đội nhóm' }).click(); };

test('YC14.1-NT5 YC14.2-NT2 YC14.3-NT2 YC14.3-NT3 tạo nhóm, mời, chủ đồng ý thì thấy căn, tắt thì mất, rời nhóm', async ({ browser }) => {
  const hoa = taoTaiKhoan('chu_nha', 'Chị Hoa');
  const hung = taoTaiKhoan('sale', 'Sale Hùng');
  const tu = taoTaiKhoan(null, 'Sale Tú'); // chưa chọn vai: mở link nhóm thì chọn sẵn vai sale
  const hoaId = idCua(hoa.email), hungId = idCua(hung.email);
  const can = taoCanCoAnh(hoaId, '1509', 'ICON40', 2, 3, 'bien');
  taoCanCoAnh(hoaId, '3402', 'ICON40', 1, 2, 'bien');
  sql(`insert into public.gia_thang (can_id, thang, gia_thuong, gia_cuoi_tuan)
       select '${can}', (date_trunc('month', date '${homNay()}') + make_interval(months => i))::date, 1100000, 1100000 from generate_series(0, 2) i`);
  sql(`insert into public.ket_noi (chu_id, sale_id, trang_thai, nguon, pham_vi) values ('${hoaId}', '${hungId}', 'da_ket_noi', 'link_moi', 'tat_ca')`);

  // YC14.1: Hùng tạo nhóm, chọn Chị Hoa, lấy link.
  const pHung = await may(browser);
  await dangNhapBangMa(pHung, hung.email);
  await tab(pHung, 'Cá nhân');
  await pHung.getByRole('button', { name: 'Đội nhóm' }).click();
  await chup(pHung, '1-chua-co-nhom');
  await pHung.getByRole('button', { name: '+ Tạo nhóm' }).click();
  await pHung.getByLabel('Tên nhóm *').fill('Sale Bãi Cháy');
  await pHung.getByRole('button', { name: 'Chị Hoa · 2 căn' }).click();
  await chup(pHung, '2-tao-nhom');
  await pHung.getByRole('button', { name: 'Tạo nhóm' }).click();
  const link = await pHung.getByText(/\/n\/[A-Za-z0-9_-]+$/).innerText();
  await chup(pHung, '3-moi');

  // Tú mở link khi chưa đăng nhập, đăng nhập xong về đúng lời mời, vào nhóm; chủ chưa đồng ý nên chưa có căn.
  const pTu = await may(browser);
  await pTu.goto(new URL(link).pathname);
  await pTu.getByRole('button', { name: 'Tôi đã có tài khoản · Đăng nhập' }).click();
  await pTu.getByLabel('Email').fill(tu.email);
  await pTu.getByRole('button', { name: 'Gửi mã đăng nhập' }).click();
  await nhapMa(pTu, await layMa(tu.email));
  await pTu.getByRole('button', { name: 'Đăng nhập' }).click();
  await expect(pTu.getByText('Sale Hùng mời bạn vào nhóm')).toBeVisible();
  await expect(pTu.getByText(/Trưởng nhóm thấy số điện thoại, số đặt phòng và tiền chênh/)).toBeVisible();
  await chup(pTu, '4-loi-moi');
  await pTu.getByRole('button', { name: 'Vào nhóm' }).click();
  await expect(pTu.getByText('Đã vào nhóm Sale Bãi Cháy')).toBeVisible();
  await tab(pTu, 'Căn');
  await expect(pTu.getByText('Chưa có căn nào')).toBeVisible();

  // YC14.3: Chị Hoa đồng ý ở tab Sale.
  const pHoa = await may(browser);
  await dangNhapBangMa(pHoa, hoa.email);
  await expect(pHoa.getByRole('navigation', { name: 'Tab' })).toBeVisible();
  await pHoa.goto('/sale');
  const khu = pHoa.getByRole('article', { name: 'Nhóm Sale Bãi Cháy' });
  await expect(khu.getByText('Trưởng nhóm: Sale Hùng. Thành viên: Sale Tú.')).toBeVisible();
  await chup(pHoa, '5-chu-nha-duoc-hoi');
  await khu.getByRole('button', { name: 'Đồng ý', exact: true }).click();
  await expect(khu.getByRole('button', { name: 'Tắt chia sẻ cho nhóm' })).toBeVisible();
  await chup(pHoa, '6-chu-nha-da-dong-y');

  // Tú thấy căn chung, gửi yêu cầu từ S3.
  await pTu.goto('/');
  await tab(pTu, 'Căn');
  await expect(pTu.getByText('Căn chung của nhóm')).toBeVisible();
  await chup(pTu, '7-can-chung');
  await pTu.getByRole('button', { name: 'ICON40 1509' }).click();
  await pTu.getByRole('button', { name: 'Gửi yêu cầu đặt phòng' }).click();
  await pTu.getByRole('button', { name: /^Gửi yêu cầu/ }).click();
  await expect.poll(() => sql(`select count(*) from public.yeu_cau_dat_phong where can_id = '${can}' and trang_thai = 'cho'`)).toBe('1');

  // YC14.2-NT2: Hùng thấy Tú đang chờ chủ căn nào; mở chi tiết Tú.
  await moNhom(pHung);
  await expect(pHung.getByRole('region', { name: 'Chờ chủ nhà trả lời · 1' })).toContainText('Sale Tú');
  await chup(pHung, '8-truong-nhom');
  await pHung.getByRole('button', { name: /Sale Tú/ }).click();
  await expect(pHung.getByRole('button', { name: 'Xóa khỏi nhóm' })).toBeVisible();
  await chup(pHung, '9-chi-tiet-thanh-vien');
  await pHung.getByRole('button', { name: 'Quay lại' }).click();
  await pHung.getByRole('button', { name: 'Sửa nhóm' }).click();
  await expect(pHung.getByRole('button', { name: /Chị Hoa · 2 căn/ })).toHaveAttribute('aria-pressed', 'true');
  await chup(pHung, '10-sua-nhom');

  // YC14.2-NT4: Tú chỉ thấy số của mình.
  await moNhom(pTu);
  await expect(pTu.getByText('Trưởng nhóm: Sale Hùng')).toBeVisible();
  await expect(pTu.getByText('Tiền chênh nhóm')).toHaveCount(0);
  await chup(pTu, '11-thanh-vien');

  // YC14.3-NT3: chủ tắt thì Tú mất căn, Hùng vẫn còn.
  await khu.getByRole('button', { name: 'Tắt chia sẻ cho nhóm' }).click();
  await pHoa.getByRole('alertdialog').getByRole('button', { name: 'Tắt chia sẻ' }).click();
  await expect(khu.getByRole('button', { name: 'Cho nhóm xem' })).toBeVisible();
  await pTu.goto('/');
  await tab(pTu, 'Căn');
  await expect(pTu.getByText('Chưa có căn nào')).toBeVisible();
  await pHung.goto('/');
  await tab(pHung, 'Căn');
  await expect(pHung.getByRole('button', { name: 'ICON40 1509' })).toBeVisible();

  // YC14.2-NT5: Tú rời nhóm.
  await moNhom(pTu);
  await pTu.getByRole('button', { name: 'Rời nhóm' }).click();
  await pTu.getByRole('alertdialog').getByRole('button', { name: 'Rời nhóm' }).click();
  await expect(pTu.getByRole('button', { name: '+ Tạo nhóm' })).toBeVisible();
});
