// Test unit cho chữ trên thẻ căn (YC3.1 bước 10 đến 12, glossary "Phòng ngủ", "Số khách tối đa").
import { describe, expect, it } from 'vitest';
import { canGoiYAnh, CAU_GOI_Y_ANH, chuSoKhach, dongThongTin, tenCan, tinhTrangHomNay, type CanTomTat } from './can';

const can = (ghiDe: Partial<CanTomTat> = {}): CanTomTat => ({
  id: 'c1', maCan: '1509', soPhongNgu: 2, nguoiLon: 3, treEm: null, loaiView: 'bien', tenToa: 'ICON40',
  soAnh: 12, anhDaiDien: null, moiThem: false, khachDen: null, ...ghiDe,
});

describe('YC3.1 · chữ trên thẻ căn', () => {
  it('YC3.1-NT3 1509 có 3 người lớn thì dòng thẻ có "2PN · 3 người lớn"', () => {
    expect(dongThongTin(can())).toBe('2PN · 3 người lớn · view biển · ICON40');
  });

  it('YC3.1-NT3 căn 2PN chưa nhập số khách thì ghi "2PN"', () => {
    const d = dongThongTin(can({ nguoiLon: null, treEm: null, loaiView: null, tenToa: null }));
    expect(d).toBe('2PN');
  });

  it('YC3.1 bước 10 phần chưa nhập thì bỏ, Studio thì ghi "Studio"', () => {
    expect(dongThongTin(can({ soPhongNgu: 1, nguoiLon: null, treEm: null, tenToa: 'Sapphire' }))).toBe('1PN · view biển · Sapphire');
    expect(dongThongTin(can({ soPhongNgu: 0, nguoiLon: 1, treEm: null, loaiView: 'nui', tenToa: null }))).toBe('Studio · 1 người lớn · view núi');
    expect(dongThongTin(can({ soPhongNgu: null, nguoiLon: null, treEm: null, loaiView: 'thanh_pho', tenToa: null }))).toBe('view thành phố');
  });

  it('YC3.1-NT4 có cả người lớn và trẻ em thì ghi "4 người lớn, 2 trẻ em"; trẻ em 0 hay chưa nhập thì bỏ', () => {
    expect(dongThongTin(can({ nguoiLon: 4, treEm: 2 }))).toBe('2PN · 4 người lớn, 2 trẻ em · view biển · ICON40');
    expect(dongThongTin(can({ nguoiLon: 4, treEm: 0 }))).toBe('2PN · 4 người lớn · view biển · ICON40');
    expect(chuSoKhach(null, 2)).toBe('2 trẻ em');
    expect(chuSoKhach(null, null)).toBe('');
  });

  it('YC3.1-NT5 5 ảnh thì có gợi ý thêm ảnh, 6 ảnh thì không', () => {
    expect(canGoiYAnh(5)).toBe(true);
    expect(canGoiYAnh(6)).toBe(false);
    expect(canGoiYAnh(0)).toBe(true);
    expect(CAU_GOI_Y_ANH).toBe('Nên thêm ảnh: sale cần ít nhất 6 ảnh');
  });

  it('YC3.1 bước 10 tình trạng hôm nay: có khách thì "Có khách đến <ngày trả>", không thì "Trống hôm nay ✓"', () => {
    expect(tinhTrangHomNay(can({ khachDen: '2026-10-12' }))).toEqual({ co: true, chu: 'Có khách đến 12/10' });
    expect(tinhTrangHomNay(can({ khachDen: null }))).toEqual({ co: false, chu: 'Trống hôm nay ✓' });
  });

  it('YC3.1 bước 10 mã căn là số phòng thì "Phòng 1509", mã tự do thì giữ nguyên', () => {
    expect(tenCan('1509')).toBe('Phòng 1509');
    expect(tenCan('Greenbay')).toBe('Greenbay');
  });
});

// US20 · Giá trên thẻ căn (YC4.1).
import { chuGiaTuan, thuHaiCuaTuan } from './can';

describe('YC4.1 · chữ giá trên thẻ căn', () => {
  it('YC4.1-NT2 1509 ghi "Tuần này 900k – 1,3tr", 3402 ghi "Tuần này 800k – 1,1tr"', () => {
    expect(chuGiaTuan({ thap: 900000, cao: 1300000 })).toBe('Tuần này 900k – 1,3tr');
    expect(chuGiaTuan({ thap: 800000, cao: 1100000 })).toBe('Tuần này 800k – 1,1tr');
  });

  it('YC4.1 thấp bằng cao thì ghi một số', () => {
    expect(chuGiaTuan({ thap: 700000, cao: 700000 })).toBe('Tuần này 700k');
  });

  it('YC4.1-NT1 chưa có đêm nào có giá thì không có chữ giá (thẻ ghi "Chưa đặt giá")', () => {
    expect(chuGiaTuan({ thap: null, cao: null })).toBeNull();
  });

  it('YC4.1 thứ Hai của tuần chứa ngày đã cho (giờ Việt Nam): 07/10/2026 (T4) là 05/10, Chủ nhật 11/10 vẫn là 05/10', () => {
    expect(thuHaiCuaTuan('2026-10-05')).toBe('2026-10-05');
    expect(thuHaiCuaTuan('2026-10-07')).toBe('2026-10-05');
    expect(thuHaiCuaTuan('2026-10-11')).toBe('2026-10-05');
    expect(thuHaiCuaTuan('2026-10-12')).toBe('2026-10-12');
    expect(thuHaiCuaTuan('2026-11-01')).toBe('2026-10-26');
  });
});
