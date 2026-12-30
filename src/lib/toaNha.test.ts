// Test unit lọc tòa không dấu, xếp danh sách tòa (YC3.4 bước 29, 31, YC3.4-NT1).
import { describe, expect, it } from 'vitest';
import { boDau, dongThemToaMoi, locToa, xepToa, type ToaNha } from './toaNha';

// DLM: 5 tòa Home247 đặt sẵn; Green Bay có khu vực Bãi Cháy (supabase/seed/dlm.sql).
const DLM: ToaNha[] = [
  { id: 't1', ten: 'ICON40', khuVuc: null, home247: true },
  { id: 't2', ten: 'Sapphire', khuVuc: null, home247: true },
  { id: 't3', ten: 'À La Carte', khuVuc: null, home247: true },
  { id: 't4', ten: 'Green Bay', khuVuc: 'Bãi Cháy', home247: true },
  { id: 't5', ten: 'Mường Thanh', khuVuc: null, home247: true },
];
const BIM: ToaNha = { id: 'u1', ten: 'Bim Hạ Long', khuVuc: null, home247: false };
const ten = (ds: ToaNha[]) => ds.map((t) => t.ten);

describe('YC3.4 bước 31 · lọc tòa', () => {
  it('YC3.4-NT1 gõ "green" thì chỉ còn "Green Bay" và có dòng "+ Thêm tòa mới "green""', () => {
    expect(ten(locToa(DLM, 'green'))).toEqual(['Green Bay']);
    expect(dongThemToaMoi('green')).toBe('+ Thêm tòa mới "green"');
  });

  it('YC3.4 bước 31 không phân biệt hoa thường và dấu', () => {
    expect(ten(locToa(DLM, 'GREEN'))).toEqual(['Green Bay']);
    expect(ten(locToa(DLM, 'muong'))).toEqual(['Mường Thanh']);
    expect(ten(locToa(DLM, 'MƯỜNG'))).toEqual(['Mường Thanh']);
    expect(ten(locToa(DLM, 'a la'))).toEqual(['À La Carte']);
    expect(ten(locToa([...DLM, BIM], 'ha long'))).toEqual(['Bim Hạ Long']);
    expect(boDau('Đồi Đá')).toBe('doi da');
  });

  it('YC3.4 bước 30 chưa gõ thì hiện cả danh sách, dòng cuối là "+ Thêm tòa mới"', () => {
    expect(locToa(DLM, '')).toEqual(DLM);
    expect(locToa(DLM, '   ')).toEqual(DLM);
    expect(dongThemToaMoi('  ')).toBe('+ Thêm tòa mới');
  });

  it('YC3.4 bước 31 dòng thêm tòa mới bỏ khoảng trắng đầu cuối; không khớp tòa nào thì danh sách trống', () => {
    expect(dongThemToaMoi('  Bim Hạ Long ')).toBe('+ Thêm tòa mới "Bim Hạ Long"');
    expect(locToa(DLM, 'xyz')).toEqual([]);
  });
});

describe('YC3.4 bước 29 · thứ tự tòa trong danh sách xổ xuống', () => {
  it('YC3.4-NT6 đủ mọi tòa: tòa mình đã dùng (mới dùng trước), tòa Home247 đặt sẵn, rồi tòa người khác thêm', () => {
    const LA: ToaNha = { id: 'u2', ten: 'Amber', khuVuc: null, home247: false };
    expect(ten(xepToa([...DLM, BIM, LA], ['u1', 't4']))).toEqual(
      ['Bim Hạ Long', 'Green Bay', 'À La Carte', 'ICON40', 'Mường Thanh', 'Sapphire', 'Amber']);
    expect(xepToa([...DLM, BIM], [])).toHaveLength(6);
  });
});
