// US68, US69 · Đội nhóm sale (YC14.1, YC14.2, YC14.3, QD30): màn, câu chữ, thứ tự gọi dịch vụ. Quyền kiểm ở tests/db/99_us68_us69_doi_nhom.sql.
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { ToastProvider } from '../chung/Toast';
import { dongLoiMoi, docLoiMoiNhom, docNhom, duongDanLinkNhom, type DichVuNhom, type LoiMoiNhom, type NhomCuaToi, type NhomXinChia } from '../lib/dichVuNhom';
import { chonMan, maLinkMoi, maLinkNhom } from '../lib/dieuHuong';
import { chiaTabCan, type DongTabCan } from '../lib/tabCanSale';
import { chuCuaThongBao, diemMoTuThongBao } from '../lib/thongBao';
import { KhuNhomSale } from './KhuNhomSale';
import { ManLinkNhom } from './S803LoiMoiNhom';
import { S8DoiNhom } from './S8DoiNhom';

const HUNG: NhomCuaToi = {
  nhomId: 'n1', ten: 'Sale Bãi Cháy', laTruong: true, thang: '2026-10-01', truong: { ten: 'Sale Hùng', soDienThoai: '0900000003', daXoa: false },
  nhomSo: 14, nhomChenh: 5_900_000, toiSo: 8, toiChenh: 2_800_000,
  choChu: [{ id: 'y1', tenSale: 'Sale Tú', laToi: false, maCan: '1103', tenToa: 'Sapphire', ngayNhan: '2026-10-24', ngayTra: '2026-10-25' }],
  thanhVien: [
    { saleId: 'hung', ten: 'Sale Hùng', laTruong: true, laToi: true, so: 8, chenh: 2_800_000 },
    { saleId: 'tu', ten: 'Sale Tú', laTruong: false, laToi: false, so: 6, chenh: 3_100_000 },
  ],
  nguon: [{ chuId: 'hoa', tenChu: 'Chị Hoa', trangThai: 'dong_y', soCan: 2 }, { chuId: 'tuan', tenChu: 'Anh Tuấn', trangThai: 'cho', soCan: 4 }],
};
const TU: NhomCuaToi = {
  ...HUNG, laTruong: false, nhomSo: null, nhomChenh: null, toiSo: 6, toiChenh: 3_100_000,
  thanhVien: [{ ...HUNG.thanhVien[0]!, laToi: false, so: null, chenh: null }, { ...HUNG.thanhVien[1]!, laToi: true }],
};
const MOI: LoiMoiNhom = { trangThai: 'hop_le', ten: 'Sale Bãi Cháy', tenTruong: 'Sale Hùng', soThanhVien: 4, soChu: 3, soCan: 7, daVao: false, nhomKhac: false, saiVai: false };

function dvGia(nhom: NhomCuaToi | null, p: Partial<DichVuNhom> = {}): DichVuNhom {
  return {
    doc: vi.fn(async () => nhom), nguonDeChia: vi.fn(async () => [{ chuId: 'hoa', tenChu: 'Chị Hoa', soCan: 2, trangThai: null }, { chuId: 'tuan', tenChu: 'Anh Tuấn', soCan: 4, trangThai: null }]),
    tao: vi.fn(async () => undefined), sua: vi.fn(async () => undefined), layLink: vi.fn(async () => 'abc'), doiLink: vi.fn(async () => 'def'),
    xemLoiMoi: vi.fn(async () => MOI), vao: vi.fn(async () => undefined), roi: vi.fn(async () => undefined), xoaThanhVien: vi.fn(async () => undefined),
    giaiTan: vi.fn(async () => undefined), nhomXinChia: vi.fn(async () => []), traLoi: vi.fn(async () => undefined),
    chiTiet: vi.fn(async () => ({ saleId: 'tu', ten: 'Sale Tú', soDienThoai: '0936111117', vaoNgay: '2026-09-12', so: 6, chenh: 3_100_000, dangLam: [] })), ...p,
  };
}
const mo = (dv: DichVuNhom) => render(<ToastProvider><S8DoiNhom dv={dv} homNay="2026-10-10" onQuayLai={() => undefined} /></ToastProvider>);
const bam = (ten: string | RegExp) => fireEvent.click(screen.getByRole('button', { name: ten }));
afterEach(() => { cleanup(); vi.unstubAllGlobals(); });

describe('YC14.1 · tạo nhóm và mời', () => {
  it('YC14.1-NT1 chưa ở nhóm nào thì thấy S8-00 với nút "+ Tạo nhóm"', async () => {
    mo(dvGia(null));
    expect(await screen.findByRole('button', { name: '+ Tạo nhóm' })).toBeInTheDocument();
    expect(screen.getByText(/Mở link trưởng nhóm gửi trong Zalo/)).toBeInTheDocument();
  });
  it('YC14.1-NT2 tên nhóm trống bấm Tạo nhóm thì báo ở ô, không gửi', async () => {
    const dv = dvGia(null);
    mo(dv);
    fireEvent.click(await screen.findByRole('button', { name: '+ Tạo nhóm' }));
    fireEvent.click(await screen.findByRole('button', { name: 'Tạo nhóm' }));
    expect(await screen.findByRole('alert')).toHaveTextContent('Chưa nhập tên nhóm');
    expect(dv.tao).not.toHaveBeenCalled();
  });
  it('YC14.1-NT3 tạo nhóm gửi tên và đúng chủ nhà đã chọn, rồi mở màn mời', async () => {
    let nhom: NhomCuaToi | null = null;
    const dv = dvGia(null, { doc: async () => nhom, tao: vi.fn(async () => { nhom = HUNG; }) });
    mo(dv);
    fireEvent.click(await screen.findByRole('button', { name: '+ Tạo nhóm' }));
    fireEvent.click(await screen.findByRole('button', { name: 'Chị Hoa · 2 căn' }));
    expect(screen.getByText(/phải đồng ý thì cả nhóm mới thấy/)).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText('Tên nhóm *'), { target: { value: ' Sale Bãi Cháy ' } });
    bam('Tạo nhóm');
    expect(await screen.findByText(`${window.location.origin}/n/abc`)).toBeInTheDocument();
    expect(dv.tao).toHaveBeenCalledWith('Sale Bãi Cháy', ['hoa']);
  });
  it('YC14.1-NT4 sao chép link: link https của app dạng /n/<mã>', async () => {
    const chep = vi.fn(async () => undefined);
    Object.defineProperty(navigator, 'clipboard', { value: { writeText: chep }, configurable: true });
    mo(dvGia(HUNG));
    fireEvent.click(await screen.findByRole('button', { name: '+ Mời' }));
    fireEvent.click(await screen.findByRole('button', { name: 'Sao chép link' }));
    await waitFor(() => expect(chep).toHaveBeenCalledWith(`${window.location.origin}/n/abc`));
    expect(duongDanLinkNhom('https://a.vn/', 'x')).toBe('https://a.vn/n/x');
  });
  it('YC14.1-NT5 mở link: đọc được địa chỉ, chưa đăng nhập vẫn giữ màn của link', () => {
    expect(maLinkNhom('/n/abc_1')).toBe('abc_1');
    expect(maLinkNhom('/l/abc')).toBeNull();
    expect(maLinkMoi('/n/abc')).toBeNull();
    expect(chonMan({ duongDan: '/n/abc', phien: 'co', hoSo: { ten: 'A', soDienThoai: '0900000000', vaiChon: 'sale' } })).toBe('xem-truoc-link');
  });
  it('YC14.1-NT5 S8-03 nói rõ trưởng nhóm thấy gì trước khi bấm Vào nhóm; bấm thì vào', async () => {
    const dv = dvGia(null);
    const xong = vi.fn();
    render(<ToastProvider><ManLinkNhom ma="abc" dv={dv} onVeLich={() => undefined} onDaVao={xong} /></ToastProvider>);
    expect(await screen.findByText('4 thành viên · 3 chủ nhà · 7 căn')).toBeInTheDocument();
    expect(screen.getByText(/Trưởng nhóm thấy số điện thoại, số đặt phòng và tiền chênh của bạn/)).toBeInTheDocument();
    bam('Vào nhóm');
    await waitFor(() => expect(xong).toHaveBeenCalledWith('Sale Bãi Cháy'));
    expect(dv.vao).toHaveBeenCalledWith('abc');
  });
  it('YC14.1-NT5 link hỏng, đang ở nhóm khác, tài khoản chủ nhà: không có nút Vào nhóm', async () => {
    for (const [m, cau] of [[{ trangThai: 'khong_dung_duoc' }, 'Link mời không dùng được'], [{ ...MOI, nhomKhac: true }, 'Bạn đang ở một nhóm khác'], [{ ...MOI, saiVai: true }, 'Tài khoản này là chủ nhà']] as [LoiMoiNhom, string][]) {
      const { unmount } = render(<ToastProvider><ManLinkNhom ma="a" dv={dvGia(null, { xemLoiMoi: async () => m })} onVeLich={() => undefined} onDaVao={() => undefined} /></ToastProvider>);
      expect(await screen.findByText(cau)).toBeInTheDocument();
      expect(screen.queryByRole('button', { name: 'Vào nhóm' })).toBeNull();
      unmount();
    }
    expect(dongLoiMoi({ soThanhVien: 1, soChu: 0, soCan: 0 })).toBe('1 thành viên');
    expect(docLoiMoiNhom(null)).toEqual({ trangThai: 'khong_dung_duoc' });
  });
  it('YC14.1-NT5 tab Căn: căn thấy nhờ nhóm gom theo chủ nhà, không có kết nối riêng', () => {
    const d = { nhom: 'nguon', canId: 'c1', maCan: '1509', ketNoiId: null, chuId: 'hoa', tenChu: 'Chị Hoa', chuDaXoa: false } as DongTabCan;
    const t = chiaTabCan([d, { ...d, canId: 'c2', maCan: '3402' }]);
    expect(t.chuNha).toHaveLength(1);
    expect(t.chuNha[0]).toMatchObject({ ketNoiId: null, ten: 'Chị Hoa' });
    expect(t.chuNha[0]!.can.map((c) => c.ten)).toEqual(['1509', '3402']);
  });
});

describe('YC14.2 · xem nhóm', () => {
  it('YC14.2-NT1 trưởng nhóm thấy tổng nhóm và số từng người', async () => {
    mo(dvGia(HUNG));
    expect(within(await screen.findByRole('region', { name: 'Đặt phòng nhóm tháng 10' })).getByText('14')).toBeInTheDocument();
    expect(screen.getByText('6 đặt phòng · chênh 3,1tr')).toBeInTheDocument();
    expect(screen.getByText('Chờ chủ đồng ý')).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: 'Rời nhóm' })).toBeNull();
  });
  it('YC14.2-NT2 cả nhóm thấy ai đang chờ chủ căn nào', async () => {
    mo(dvGia(TU));
    const khu = await screen.findByRole('region', { name: 'Chờ chủ nhà trả lời · 1' });
    expect(khu).toHaveTextContent('Sapphire 1103 · 24/10 → 25/10');
    expect(khu).toHaveTextContent('Sale Tú · chờ chủ nhà trả lời');
  });
  it('YC14.2-NT3 xóa thành viên phải hỏi lại rồi mới xóa', async () => {
    const dv = dvGia(HUNG);
    mo(dv);
    fireEvent.click(await screen.findByRole('button', { name: /Sale Tú/ }));
    fireEvent.click(await screen.findByRole('button', { name: 'Xóa khỏi nhóm' }));
    expect(dv.xoaThanhVien).not.toHaveBeenCalled();
    fireEvent.click(within(screen.getByRole('alertdialog')).getByRole('button', { name: 'Xóa khỏi nhóm' }));
    await waitFor(() => expect(dv.xoaThanhVien).toHaveBeenCalledWith('tu'));
  });
  it('YC14.2-NT4 thành viên chỉ thấy số của mình, không mở được người khác', async () => {
    mo(dvGia(TU));
    expect(within(await screen.findByRole('region', { name: 'Tiền chênh của bạn' })).getByText('3.100.000đ')).toBeInTheDocument();
    expect(screen.queryByText(/· chênh/)).toBeNull();
    expect(screen.queryByRole('button', { name: /Sale Hùng/ })).toBeNull();
    expect(screen.queryByRole('button', { name: '+ Mời' })).toBeNull();
    expect(docNhom({ co_nhom: false })).toBeNull();
  });
  it('YC14.2-NT5 rời nhóm hỏi lại, xong về S8-00', async () => {
    let nhom: NhomCuaToi | null = TU;
    const dv = dvGia(TU, { doc: async () => nhom, roi: vi.fn(async () => { nhom = null; }) });
    mo(dv);
    fireEvent.click(await screen.findByRole('button', { name: 'Rời nhóm' }));
    expect(dv.roi).not.toHaveBeenCalled();
    fireEvent.click(within(screen.getByRole('alertdialog')).getByRole('button', { name: 'Rời nhóm' }));
    expect(await screen.findByRole('button', { name: '+ Tạo nhóm' })).toBeInTheDocument();
  });
});

describe('YC14.3 · chủ nhà trả lời nhóm', () => {
  const XIN: NhomXinChia = { nhomId: 'n1', ten: 'Sale Bãi Cháy', tenTruong: 'Sale Hùng', trangThai: 'cho', soCan: 2, thanhVien: ['Sale Tú'] };
  it('YC14.3-NT1 không có nhóm nào thì không hiện khu; có thì thấy trưởng nhóm, thành viên, số căn', async () => {
    const { container, unmount } = render(<ToastProvider><KhuNhomSale dv={dvGia(null)} /></ToastProvider>);
    await waitFor(() => expect(container).not.toHaveTextContent('Nhóm sale'));
    unmount();
    render(<ToastProvider><KhuNhomSale dv={dvGia(null, { nhomXinChia: async () => [XIN] })} /></ToastProvider>);
    expect(await screen.findByText('Sale Hùng muốn cho nhóm xem lịch và giá 2 căn của bạn.')).toBeInTheDocument();
    expect(screen.getByText('Trưởng nhóm: Sale Hùng. Thành viên: Sale Tú.')).toBeInTheDocument();
  });
  it('YC14.3-NT2 bấm Đồng ý gửi đồng ý', async () => {
    const dv = dvGia(null, { nhomXinChia: async () => [XIN] });
    render(<ToastProvider><KhuNhomSale dv={dv} /></ToastProvider>);
    fireEvent.click(await screen.findByRole('button', { name: 'Đồng ý' }));
    await waitFor(() => expect(dv.traLoi).toHaveBeenCalledWith('n1', true));
  });
  it('YC14.3-NT3 đang chia sẻ thì tắt phải hỏi lại', async () => {
    const dv = dvGia(null, { nhomXinChia: async () => [{ ...XIN, trangThai: 'dong_y' }] });
    render(<ToastProvider><KhuNhomSale dv={dv} /></ToastProvider>);
    fireEvent.click(await screen.findByRole('button', { name: 'Tắt chia sẻ cho nhóm' }));
    expect(dv.traLoi).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole('button', { name: 'Tắt chia sẻ' }));
    await waitFor(() => expect(dv.traLoi).toHaveBeenCalledWith('n1', false));
  });
  it('YC14.3-NT1 thông báo của nhóm có chữ và mở đúng màn', () => {
    const tb = { loai: 'nhom_xin_chia', noiDung: { ten_truong: 'Sale Hùng', ten_nhom: 'Sale Bãi Cháy', so_can: 2 }, doiTuongId: 'n1' };
    expect(chuCuaThongBao(tb)).toEqual({ chinh: 'Sale Hùng muốn cho nhóm xem căn của bạn', phu: 'Nhóm Sale Bãi Cháy · 2 căn · cần bạn đồng ý' });
    for (const loai of ['nhom_xin_chia', 'nhom_chu_tra_loi', 'nhom_co_nguoi_vao', 'nhom_co_nguoi_roi', 'nhom_bi_xoa', 'nhom_giai_tan']) {
      expect(diemMoTuThongBao({ ...tb, loai }, 'sale')).toEqual({ kieu: 'nhom' });
      expect(chuCuaThongBao({ ...tb, loai }).chinh).not.toBe('Thông báo mới');
    }
  });
});
