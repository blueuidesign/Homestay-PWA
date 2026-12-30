// Test unit bộ lọc lịch dùng chung (YC2.5 bước 21, YC7.1 bước 7a). Số theo DLM.4.
import { describe, expect, it } from 'vitest';
import type { DongLichSale } from './lichSale';
import { canLocSale, donLoc, khopLoc, LOC_TRONG, mucThemLoc, trangThaiTuan, type CanLoc } from './locLich';

const can = (id: string, them: Partial<CanLoc> = {}): CanLoc => ({
  id, ten: id, soPhongNgu: 2, tenToa: null, nguoiLon: null, treEm: null, trangThai: [], ...them,
});

describe('YC2.5 · lọc căn trên lịch', () => {
  it('YC2.5-NT4 một căn có cả "Đã cọc" lẫn "Chưa cọc" trong tuần thì lọc trạng thái nào cũng ra căn đó', () => {
    const b = (id: string, ngayNhan: string, ngayTra: string, trangThaiTien: 'chua_coc' | 'da_coc') => ({ id, canId: 'a', ngayNhan, ngayTra, trangThaiTien });
    const tt = trangThaiTuan('a', '2026-12-28', [b('1', '2026-12-31', '2027-01-01', 'da_coc'), b('2', '2027-01-02', '2027-01-05', 'chua_coc')]);
    expect([...tt].sort()).toEqual(['chua_coc', 'da_coc', 'trong']);
    for (const t of ['chua_coc', 'da_coc', 'trong']) expect(khopLoc(can('a', { trangThai: tt }), { ...LOC_TRONG, trangThai: [t] })).toBe(true);
  });

  it('YC2.5-NT4 ngày trả không tính là đêm có khách (QT2.1); kín cả bảy đêm thì không có "trong"', () => {
    const b = (ngayNhan: string, ngayTra: string) => [{ id: '1', canId: 'a', ngayNhan, ngayTra, trangThaiTien: 'da_coc' as const }];
    expect(trangThaiTuan('a', '2026-10-05', b('2026-10-01', '2026-10-05'))).toEqual(['trong']);
    expect(trangThaiTuan('a', '2026-10-05', b('2026-10-05', '2026-10-12'))).toEqual(['da_coc']);
    expect(trangThaiTuan('khac', '2026-10-05', b('2026-10-05', '2026-10-12'))).toEqual(['trong']);
  });

  it('YC2.5-NT8 chọn nhiều trong một mục là "một trong các", giữa các mục là "và"; số khách tính cả trẻ em', () => {
    const a = can('a', { tenToa: 'ICON40', nguoiLon: 4, treEm: 2 });
    const c = can('c', { tenToa: 'Sky M', nguoiLon: 4 });
    expect([a, c].filter((x) => khopLoc(x, { ...LOC_TRONG, toa: ['ICON40', 'Sky M'] }))).toEqual([a, c]);
    expect([a, c].filter((x) => khopLoc(x, { ...LOC_TRONG, toa: ['ICON40', 'Sky M'], khach: 6 }))).toEqual([a]);
    expect(khopLoc(can('d'), { ...LOC_TRONG, khach: 2 })).toBe(false); // chưa ghi số khách
  });

  it('YC2.5-NT5 Studio ghi "Studio"; căn chưa ghi số phòng ngủ không sinh mục', () => {
    expect(mucThemLoc([can('a'), can('b', { soPhongNgu: null })]).pn).toEqual([]);
    expect(mucThemLoc([can('a'), can('b', { soPhongNgu: 0 })]).pn.map((x) => x.chu)).toEqual(['Studio', '2 phòng ngủ']);
  });

  it('YC2.5 bước 21 căn đang lọc bị xóa ở máy khác thì bỏ lựa chọn đó', () => {
    expect(donLoc({ ...LOC_TRONG, can: ['a', 'mat'], toa: ['Tòa cũ'] }, [can('a')])).toEqual({ ...LOC_TRONG, can: ['a'] });
  });
});

describe('YC7.1 · lọc trên lịch của sale', () => {
  const dong = (canId: string, dem: string, o: DongLichSale['o'], them: Partial<DongLichSale> = {}): DongLichSale => ({
    canId, nhom: 'nguon', maCan: canId, tenToa: null, tenChu: 'Chị Hoa', soPhongNgu: 1, loaiView: null, lichDoiLuc: null, soBan: 0, dem, o, giaBan: null, ...them,
  });
  it('YC7.1-NT10 trạng thái của căn: còn trống, kín cả 7 ngày, đặt phòng của mình, căn tự nhập', () => {
    const ds = canLocSale([
      dong('a', '2026-10-07', 'kin'), dong('a', '2026-10-08', 'trong'),
      dong('b', '2026-10-07', 'kin'), dong('b', '2026-10-08', 'kin', { tenSale: 'Sale Hùng' }),
      dong('v', '2026-10-07', 'chua_biet', { nhom: 'tu_nhap', tenChu: 'Chú Bình' }), dong('v', '2026-10-08', 'ban', { nhom: 'tu_nhap', tenChu: 'Chú Bình' }),
      dong('t', '2026-10-07', 'trong', { nhom: 'cua_toi', tenChu: null }),
    ]);
    expect(ds.map((c) => [c.id, [...c.trangThai].sort(), c.chu])).toEqual([
      ['a', ['trong'], 'Chị Hoa'], ['b', ['ban', 'kin_het'], 'Chị Hoa'], ['v', ['ban', 'chua_biet'], 'Chú Bình'], ['t', ['trong'], 'Căn của tôi'],
    ]);
    expect(mucThemLoc(ds).chu.map((x) => x.chu)).toEqual(['Chị Hoa', 'Chú Bình', 'Căn của tôi']);
  });
});
