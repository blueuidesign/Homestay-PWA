// Test unit Q4 Tòa nhà, Q4-01, Q4-02 (YC13.3). Dịch vụ giả. Luật kiểm và quyền thật ở tests/db/96_us67_toa_nha_quan_tri.sql.
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { LoiNguoiDung } from '../chung/matKetNoi';
import { ToastProvider } from '../chung/Toast';
import type { DichVuQuanTri, ToaNhaQt } from '../lib/dichVuQuanTri';
import { Q4ToaNha } from './Q4ToaNha';

afterEach(cleanup);
const TOA: ToaNhaQt[] = [
  { id: 'i40', ten: 'ICON40', khuVuc: 'Bãi Cháy', datSan: true, soCan: 12 },
  { id: 'i40b', ten: 'Icon 40', khuVuc: null, datSan: false, soCan: 1 },
  { id: 'sap', ten: 'Sapphire', khuVuc: 'Bãi Cháy', datSan: true, soCan: 0 },
];
const dv = (g: Partial<DichVuQuanTri> = {}) => ({
  dsToa: vi.fn(async () => TOA),
  luuToa: vi.fn(async () => undefined),
  gopToa: vi.fn(async () => undefined),
  ...g,
}) as unknown as DichVuQuanTri & { dsToa: ReturnType<typeof vi.fn>; luuToa: ReturnType<typeof vi.fn>; gopToa: ReturnType<typeof vi.fn> };
const mo = (d: DichVuQuanTri) => render(<ToastProvider><Q4ToaNha dichVu={d} onLoi={() => undefined} /></ToastProvider>);

describe('YC13.3 · Q4 Tòa nhà', () => {
  it('YC13.3-NT3 tòa chủ nhà thêm ghi "người dùng thêm", tòa đặt sẵn ghi "Home247 đặt sẵn", kèm khu vực và số căn', async () => {
    mo(dv());
    const dong = (await screen.findByText('Icon 40')).closest('li')!;
    expect(within(dong).getByText('Người dùng thêm · 1 căn')).toBeTruthy();
    const goc = screen.getByText('ICON40').closest('li')!;
    expect(within(goc).getByText('Home247 đặt sẵn · Bãi Cháy · 12 căn')).toBeTruthy();
  });

  it('YC13.3 bước 2 thêm tòa: ô tên, khu vực; tên trùng thì hiện câu của database', async () => {
    const d = dv({ luuToa: vi.fn(async () => { throw new LoiNguoiDung('Đã có tòa tên này, hãy gộp'); }) });
    mo(d);
    fireEvent.click(await screen.findByRole('button', { name: 'Thêm tòa' }));
    fireEvent.change(screen.getByLabelText('Tên tòa'), { target: { value: 'sapphire' } });
    fireEvent.change(screen.getByLabelText('Khu vực'), { target: { value: 'Bãi Cháy' } });
    fireEvent.click(screen.getByRole('button', { name: 'Lưu' }));
    expect(await screen.findByText('Đã có tòa tên này, hãy gộp')).toBeTruthy();
    expect(d.luuToa).toHaveBeenCalledWith({ id: null, ten: 'sapphire', khuVuc: 'Bãi Cháy' });
  });

  it('YC13.3 bước 3 sửa tòa: ô đã điền sẵn', async () => {
    const d = dv();
    mo(d);
    fireEvent.click(await screen.findByText('Sapphire'));
    expect((screen.getByLabelText('Tên tòa') as HTMLInputElement).value).toBe('Sapphire');
    expect((screen.getByLabelText('Khu vực') as HTMLInputElement).value).toBe('Bãi Cháy');
    fireEvent.change(screen.getByLabelText('Tên tòa'), { target: { value: 'Sapphire Hạ Long' } });
    fireEvent.click(screen.getByRole('button', { name: 'Lưu' }));
    await waitFor(() => expect(d.luuToa).toHaveBeenCalledWith({ id: 'sap', ten: 'Sapphire Hạ Long', khuVuc: 'Bãi Cháy' }));
  });

  it('YC13.3-NT5 Q4-02 gộp "Icon 40" vào ICON40: chọn tòa, bấm "Gộp" hai lần', async () => {
    const d = dv();
    mo(d);
    fireEvent.click(await screen.findByText('Icon 40'));
    fireEvent.click(screen.getByRole('button', { name: 'Gộp vào tòa khác' }));
    fireEvent.click(screen.getByRole('radio', { name: /^ICON40/ }));
    fireEvent.click(screen.getByRole('button', { name: 'Gộp' }));
    expect(d.gopToa).not.toHaveBeenCalled();
    expect(screen.getByText('1 căn của "Icon 40" sẽ chuyển sang ICON40, rồi "Icon 40" bị xóa khỏi danh sách.')).toBeTruthy();
    fireEvent.click(screen.getByRole('button', { name: 'Bấm lần nữa để gộp' }));
    await waitFor(() => expect(d.gopToa).toHaveBeenCalledWith('i40b', 'i40'));
    await waitFor(() => expect(d.dsToa).toHaveBeenCalledTimes(2));
  });
});
