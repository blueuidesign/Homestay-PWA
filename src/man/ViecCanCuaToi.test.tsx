// Test unit US74 · sale thêm, sửa, đặt giá, đặt phòng căn của chính mình từ tab Căn (YC10.1 bước 7, 7a, 11; QD5).
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { ToastProvider } from '../chung/Toast';
import type { DichVuCan } from '../lib/dichVuCan';
import { congNgay, homNay } from '../lib/ngay';
import { ManSale } from './ManSale';

afterEach(cleanup);
const NAY = homNay();
const CT = {
  canId: 'g0812', maCan: '0812', tenToa: 'Green Bay', soPhongNgu: 2, nguoiLon: 4, treEm: null, loaiView: null, anh: [],
  dem: Array.from({ length: 7 }, (_, i) => ({ ngay: congNgay(NAY, i), o: 'trong' as const, gia: 750_000 })),
};
const DP = { id: 'dp1', canId: 'g0812', ngayNhan: congNgay(NAY, 3), ngayTra: congNgay(NAY, 5), nguoiDat: { loai: 'khach' as const, ten: 'Anh Nam' } };

function ve() {
  const dv = {
    layCanCuaToi: vi.fn(async () => [{ id: 'g0812', maCan: '0812' }, { id: 'm1605', maCan: '1605' }]),
    taoCan: vi.fn(), layCan: vi.fn(() => new Promise(() => {})), suaCan: vi.fn(),
    layToa: vi.fn(async () => ({ ds: [], daDung: [] })),
    datPhong: {
      layDatPhong: vi.fn(async () => [DP, { ...DP, id: 'cu', ngayNhan: congNgay(NAY, -5), ngayTra: congNgay(NAY, -3) }]),
      layGiaDem: vi.fn(async (_c: string, n: string) => [{ dem: n, gia: 750_000 }]),
      layNguoiDat: vi.fn(async () => ({ sale: [], tenKhach: [] })),
      layGioMacDinh: vi.fn(async () => ({ gioNhan: '14:00', gioTra: '12:00' })),
      taoDatPhong: vi.fn(async (_d: unknown) => 'moi'),
      layChiTiet: vi.fn(() => new Promise(() => {})),
    },
  };
  const tabCan = {
    doc: vi.fn(async () => ({ cuaToi: [{ canId: 'g0812', ten: 'Green Bay 0812', phu: '2PN', tinhTrang: { co: false, chu: 'Trống hôm nay ✓' }, anh: null }], chuNha: [], tuNhap: [] })),
    docCanCuaToi: vi.fn(async () => CT),
  };
  render(<ToastProvider><ManSale ten="Sale Hùng" dichVuCan={dv as unknown as DichVuCan} onDangXuat={vi.fn()}
                                 dvLich={{ doc: vi.fn(async () => []), tabCan } as never} /></ToastProvider>);
  fireEvent.click(within(screen.getByRole('navigation', { name: 'Tab' })).getByRole('button', { name: 'Căn' }));
  return { dv, tabCan };
}
const moCan = async () => { fireEvent.click(await screen.findByRole('button', { name: /Green Bay 0812/ })); await screen.findByText('Bạn tự ghi lịch và giá cho căn này, như chủ nhà.'); };

describe('YC10.1 · việc với căn của chính sale', () => {
  it('YC10.1-NT12 "Thêm căn" mở form thêm căn, không còn báo "sẽ có ở bản sau"', async () => {
    ve();
    fireEvent.click(await screen.findByRole('button', { name: /Thêm căn$/ }));
    expect(await screen.findByLabelText(/Mã căn/)).toBeInTheDocument();
    expect(screen.queryByText(/bản sau/)).toBeNull();
  });

  it('YC10.1-NT13 "Đặt phòng" mở form với căn đó chọn sẵn, không có "+ Sale mới"; lưu xong về S6-07 với toast, S6-07 đọc lại', async () => {
    const { dv, tabCan } = ve();
    await moCan();
    fireEvent.click(screen.getByRole('button', { name: /^Đặt phòng/ }));
    await waitFor(() => expect(screen.getByRole('button', { name: '0812' })).toHaveAttribute('aria-pressed', 'true'));
    fireEvent.click(await screen.findByRole('button', { name: 'Khách lẻ' }));
    expect(screen.queryByRole('button', { name: '+ Sale mới' })).toBeNull();
    await waitFor(() => expect(screen.getByRole('button', { name: 'Thêm đặt phòng' })).not.toBeDisabled());
    fireEvent.click(screen.getByRole('button', { name: 'Thêm đặt phòng' }));
    expect(await screen.findByText(/Đã thêm đặt phòng/)).toBeInTheDocument();
    expect(dv.datPhong.taoDatPhong.mock.calls[0]![0]).toMatchObject({ canId: 'g0812', saleId: null });
    await screen.findByText('Bạn tự ghi lịch và giá cho căn này, như chủ nhà.');
    expect(tabCan.docCanCuaToi).toHaveBeenCalledTimes(2);
  });

  it('YC10.1-NT14 S6-07 có mục "Đặt phòng sắp tới", bỏ đặt phòng đã trả phòng; chạm mở chi tiết đặt phòng', async () => {
    const { dv } = ve();
    await moCan();
    const muc = within(await screen.findByRole('region', { name: 'Đặt phòng sắp tới' }));
    const dong = muc.getAllByRole('button');
    expect(dong).toHaveLength(1);
    expect(dong[0]).toHaveTextContent('Anh Nam');
    fireEvent.click(dong[0]!);
    await waitFor(() => expect(dv.datPhong.layChiTiet).toHaveBeenCalledWith('dp1'));
  });

  it('YC10.1-NT12 "Sửa căn và giá" mở màn sửa căn của chủ nhà cho căn đó', async () => {
    const { dv } = ve();
    await moCan();
    fireEvent.click(screen.getByRole('button', { name: /^Sửa căn và giá/ }));
    await waitFor(() => expect(dv.layCan).toHaveBeenCalledWith('g0812'));
  });
});
