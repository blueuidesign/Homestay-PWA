// Test unit khối xin đổi ngày (YC5.6, YC5-H23).
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { ToastProvider } from '../chung/Toast';
import { docDoiNgay, type LoiXinDoiNgay } from '../lib/doiNgay';
import { KhoiDoiNgay } from './KhoiDoiNgay';

afterEach(cleanup);
const XIN: LoiXinDoiNgay = { tinhTrang: 'cho', laSale: true, ngayNhan: '2026-10-10', ngayTra: '2026-10-14', tienPhong: 4_000_000 };
const dv = (x: LoiXinDoiNgay) => ({
  tinhTrangHuy: vi.fn(), xinHuy: vi.fn(), traLoiHuy: vi.fn(),
  doiNgay: vi.fn(async () => x), rutDoiNgay: vi.fn(async () => {}), traLoiDoiNgay: vi.fn(async () => {}),
});
const ve = (d: ReturnType<typeof dv>) =>
  render(<ToastProvider><KhoiDoiNgay bookingId="B1" dv={d} tenBenKia="Chị Hoa" /></ToastProvider>);

describe('YC5.6 · xin đổi ngày đơn của sale', () => {
  it('YC5.6 sale phải nhập giá bán mới rồi mới đồng ý được', async () => {
    const d = dv(XIN);
    ve(d);
    const nut = await screen.findByRole('button', { name: 'Đồng ý đổi' });
    expect(nut).toBeDisabled();
    fireEvent.change(screen.getByLabelText('Giá bán mới cho khách'), { target: { value: '4800000' } });
    fireEvent.click(nut);
    await waitFor(() => expect(d.traLoiDoiNgay).toHaveBeenCalledWith('B1', true, 4_800_000));
  });
  it('YC5.6 sale từ chối thì không cần giá', async () => {
    const d = dv(XIN);
    ve(d);
    fireEvent.click(await screen.findByRole('button', { name: 'Từ chối đổi' }));
    await waitFor(() => expect(d.traLoiDoiNgay).toHaveBeenCalledWith('B1', false));
  });
  it('YC5.6 chủ nhà thấy đang chờ và rút được', async () => {
    const d = dv({ ...XIN, laSale: false });
    ve(d);
    fireEvent.click(await screen.findByRole('button', { name: 'Rút lời xin' }));
    await waitFor(() => expect(d.rutDoiNgay).toHaveBeenCalledWith('B1'));
    expect(screen.queryByRole('button', { name: 'Đồng ý đổi' })).not.toBeInTheDocument();
  });
  it('YC5.6 đọc kết quả database', () => {
    expect(docDoiNgay(null)).toBeNull();
    expect(docDoiNgay({ tinh_trang: 'cho', la_sale: true, ngay_nhan: '2026-10-10', ngay_tra: '2026-10-14', tien_phong: 4000000 })).toEqual(XIN);
  });
});
