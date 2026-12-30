// Test unit màn CN5 Danh sách căn (YC3.1 bước 9 đến 14).
import { cleanup, fireEvent, render, screen, within } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import type { CanTomTat } from '../lib/can';
import { CN5DanhSachCan } from './CN5DanhSachCan';

afterEach(cleanup);

const can = (ghiDe: Partial<CanTomTat> = {}): CanTomTat => ({
  id: 'c1509', maCan: '1509', soPhongNgu: 2, nguoiLon: 3, treEm: null, loaiView: 'bien', tenToa: 'ICON40',
  soAnh: 12, anhDaiDien: 'https://anh.vidu.test/1509.jpg', moiThem: false, khachDen: null, ...ghiDe,
});

// Bộ của Chị Hoa (DLM): 1509 và 3402.
const CUA_HOA = [can(), can({ id: 'c3402', maCan: '3402', soPhongNgu: 1, nguoiLon: null, treEm: null, tenToa: 'Sapphire', soAnh: 3 })];

function ve(ds: CanTomTat[], mo = vi.fn(), them = vi.fn()) {
  render(<CN5DanhSachCan ds={ds} onMoCan={mo} onThemCan={them} />);
  return { mo, them };
}

describe('YC3.1 · CN5 Danh sách căn', () => {
  it('YC3.1-NT2 Chị Hoa có 2 căn thì tab Căn ghi "2 căn" và có đúng 2 thẻ', () => {
    ve(CUA_HOA);
    expect(screen.getByRole('heading', { name: 'Căn của tôi' })).toBeInTheDocument();
    expect(screen.getByText('2 căn')).toBeInTheDocument();
    const the = screen.getAllByRole('button', { name: /^Phòng / });
    expect(the).toHaveLength(2);
    expect(screen.queryByText(/1103/)).toBeNull();
  });

  it('YC3.1-NT3 thẻ 1509 có 3 người lớn ghi "2PN · 3 người lớn"; căn 2PN chưa nhập số khách ghi "2PN"', () => {
    ve([can(), can({ id: 'c2', maCan: '2208', nguoiLon: null, treEm: null, loaiView: null, tenToa: null })]);
    expect(screen.getByText('2PN · 3 người lớn · view biển · ICON40')).toBeInTheDocument();
    const the2208 = screen.getByRole('button', { name: /Phòng 2208/ });
    expect(within(the2208).getByText('2PN')).toBeInTheDocument();
  });

  it('YC3.1-NT4 thẻ ghi đủ người lớn và trẻ em', () => {
    ve([can({ nguoiLon: 4, treEm: 2 })]);
    expect(screen.getByText('2PN · 4 người lớn, 2 trẻ em · view biển · ICON40')).toBeInTheDocument();
  });

  it('YC3.1-NT7 giá đứng ngay dưới tên căn, trước dòng thông tin; thẻ không có mũi tên', () => {
    render(<CN5DanhSachCan ds={[can()]} onMoCan={vi.fn()} onThemCan={vi.fn()} giaTuan={{ [can().id]: { thap: 500000, cao: 1000000 } }} />);
    const the = screen.getByRole('button', { name: 'Phòng 1509' });
    expect(the.textContent).toMatch(/Phòng 1509Tuần này 500k – 1tr2PN/);
    expect(the.querySelector('svg')).toBeNull();
  });

  it('YC3.1-NT5 căn có 5 ảnh thì có gợi ý thêm ảnh; có 6 ảnh thì không', () => {
    ve([can({ id: 'a', maCan: '1001', soAnh: 5 }), can({ id: 'b', maCan: '1002', soAnh: 6 })]);
    const nam = screen.getByRole('button', { name: /Phòng 1001/ });
    const sau = screen.getByRole('button', { name: /Phòng 1002/ });
    expect(within(nam).getByText(/Nên thêm ảnh: sale cần ít nhất 6 ảnh/)).toBeInTheDocument();
    expect(within(sau).queryByText(/Nên thêm ảnh/)).toBeNull();
    expect(within(nam).getByText('5 ảnh')).toBeInTheDocument();
  });

  it('YC3.1 bước 11 căn không có ảnh thì chỗ ảnh ghi "Chưa có ảnh"', () => {
    ve([can({ maCan: 'Greenbay', soAnh: 0, anhDaiDien: null })]);
    expect(screen.getByText('Chưa có ảnh')).toBeInTheDocument();
  });

  it('YC3.1 bước 10 tình trạng hôm nay', () => {
    ve([can({ khachDen: '2026-10-12' }), can({ id: 'x', maCan: '3402', khachDen: null })]);
    expect(screen.getByText('Có khách đến 12/10')).toBeInTheDocument();
    expect(screen.getByText('Trống hôm nay ✓')).toBeInTheDocument();
  });

  it('YC3.1 bước 12 GD14 căn mới thêm có nhãn "Mới thêm"', () => {
    ve([can({ moiThem: true }), can({ id: 'x', maCan: '3402' })]);
    expect(screen.getAllByText('Mới thêm')).toHaveLength(1);
    expect(within(screen.getByRole('button', { name: /Phòng 1509/ })).getByText('Mới thêm')).toBeInTheDocument();
  });

  it('YC3.1 bước 13, 14 chạm thẻ mở căn đó; bấm "Thêm căn" mở form thêm căn', () => {
    const { mo, them } = ve(CUA_HOA);
    fireEvent.click(screen.getByRole('button', { name: /Phòng 3402/ }));
    expect(mo).toHaveBeenCalledWith('c3402');
    const nut = screen.getAllByRole('button', { name: 'Thêm căn' });
    expect(nut).toHaveLength(2);
    nut.forEach((n) => fireEvent.click(n));
    expect(them).toHaveBeenCalledTimes(2);
  });

  it('YC3.1-NT6 nút "Thêm căn" có ở đầu màn (cạnh tiêu đề) và cuối danh sách; nút cuối viền xanh, khác nút "Đặt giá cho căn này"', () => {
    render(<CN5DanhSachCan ds={CUA_HOA} onMoCan={vi.fn()} onThemCan={vi.fn()} giaTuan={{ c1509: { thap: null, cao: null } }} />);
    const [tren, duoi] = screen.getAllByRole('button', { name: 'Thêm căn' });
    expect(tren!.closest('header')).toContainElement(screen.getByRole('heading', { name: 'Căn của tôi' }));
    expect(duoi!.className).toContain('hh-btn--vien');
    expect(duoi!.className).toContain('hh-btn--block');
    expect(screen.getByRole('button', { name: 'Đặt giá cho căn này' }).className).not.toContain('hh-btn--vien');
  });
});

describe('YC4.1 · CN5 giá trên thẻ căn', () => {
  const theCua = (ma: string) => screen.getByRole('button', { name: new RegExp(`^(Phòng )?${ma}$`) }).closest('li') as HTMLElement;
  const GIA = { c1509: { thap: 900000, cao: 1300000 }, c3402: { thap: 800000, cao: 1100000 } };

  it('YC4.1-NT2 xem tuần 05/10 – 11/10/2026 thì thẻ 1509 ghi "Tuần này 900k – 1,3tr", thẻ 3402 ghi "Tuần này 800k – 1,1tr"', () => {
    render(<CN5DanhSachCan ds={CUA_HOA} onMoCan={vi.fn()} onThemCan={vi.fn()} giaTuan={GIA} />);
    expect(within(theCua('1509')).getByText('Tuần này 900k – 1,3tr')).toBeInTheDocument();
    expect(within(theCua('3402')).getByText('Tuần này 800k – 1,1tr')).toBeInTheDocument();
    expect(screen.queryByText('Chưa đặt giá')).toBeNull();
    expect(screen.queryByRole('button', { name: 'Đặt giá cho căn này' })).toBeNull();
  });

  it('YC4.1-NT1 căn chưa có giá đêm nào trong tuần thì thẻ ghi "Chưa đặt giá" và có nút "Đặt giá cho căn này"', () => {
    const ds = [...CUA_HOA, can({ id: 'cgb', maCan: 'Greenbay', soPhongNgu: 3, soAnh: 0, anhDaiDien: null })];
    render(<CN5DanhSachCan ds={ds} onMoCan={vi.fn()} onThemCan={vi.fn()} giaTuan={{ ...GIA, cgb: { thap: null, cao: null } }} />);
    const the = theCua('Greenbay');
    expect(within(the).getByText('Chưa đặt giá')).toBeInTheDocument();
    expect(within(the).getByRole('button', { name: 'Đặt giá cho căn này' })).toBeInTheDocument();
    expect(screen.getAllByRole('button', { name: 'Đặt giá cho căn này' })).toHaveLength(1);
  });

  it('YC4.1 bước 2 bấm "Đặt giá cho căn này" thì mở tab Giá của căn đó, không mở chi tiết căn', () => {
    const moGia = vi.fn();
    const mo = vi.fn();
    render(<CN5DanhSachCan ds={[can({ id: 'cgb', maCan: 'Greenbay' })]} onMoCan={mo} onThemCan={vi.fn()} onDatGia={moGia}
                           giaTuan={{ cgb: { thap: null, cao: null } }} />);
    fireEvent.click(screen.getByRole('button', { name: 'Đặt giá cho căn này' }));
    expect(moGia).toHaveBeenCalledWith('cgb');
    expect(mo).not.toHaveBeenCalled();
  });

  it('YC4.1 đọc giá tuần lỗi (chưa có số) thì thẻ vẫn hiện, không ghi giá, không ghi "Chưa đặt giá"', () => {
    render(<CN5DanhSachCan ds={CUA_HOA} onMoCan={vi.fn()} onThemCan={vi.fn()} />);
    expect(screen.getAllByRole('button', { name: /^Phòng / })).toHaveLength(2);
    expect(screen.queryByText(/Tuần này/)).toBeNull();
    expect(screen.queryByText('Chưa đặt giá')).toBeNull();
  });

  it('YC4.1 bước 3 bấm "Đặt giá nhiều căn" ở đầu tab Căn thì báo cho màn cha', () => {
    const nhieu = vi.fn();
    render(<CN5DanhSachCan ds={CUA_HOA} onMoCan={vi.fn()} onThemCan={vi.fn()} onDatGiaNhieu={nhieu} />);
    fireEvent.click(screen.getByRole('button', { name: 'Đặt giá nhiều căn' }));
    expect(nhieu).toHaveBeenCalledTimes(1);
  });
});
