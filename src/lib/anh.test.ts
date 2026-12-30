// Test unit luật ảnh căn phía app (YC3.3 Luật kiểm "File ảnh", bước 23, 26).
import { describe, expect, it } from 'vitest';
import { CAU_LOI_FILE, catVienTrang, cauBoAnh, chiaChoTrong, CO_TOI_DA, coMoi, kiemFileAnh, loaiFile } from './anh';

const MB = 1024 * 1024;

describe('YC3.3 · luật file ảnh', () => {
  it('YC3.3-NT6 file 20 MB hay file PDF thì báo "Ảnh phải là JPEG, PNG hoặc HEIC, tối đa 15 MB"', () => {
    expect(kiemFileAnh({ type: 'image/jpeg', name: 'a.jpg', size: 20 * MB })).toBe(CAU_LOI_FILE);
    expect(kiemFileAnh({ type: 'application/pdf', name: 'a.pdf', size: 100_000 })).toBe(CAU_LOI_FILE);
    expect(CAU_LOI_FILE).toBe('Ảnh phải là JPEG, PNG hoặc HEIC, tối đa 15 MB');
  });

  it('YC3.3-NT6 JPEG, PNG, HEIC tới 15 MB thì nhận; HEIC không ghi loại thì nhận theo đuôi', () => {
    expect(kiemFileAnh({ type: 'image/jpeg', name: 'a.jpg', size: CO_TOI_DA })).toBeNull();
    expect(kiemFileAnh({ type: 'image/png', name: 'a.png', size: 1 })).toBeNull();
    expect(kiemFileAnh({ type: 'image/heic', name: 'a.heic', size: 1 })).toBeNull();
    expect(kiemFileAnh({ type: '', name: 'IMG_1.HEIC', size: 1 })).toBeNull();
    expect(loaiFile({ type: '', name: 'x.pdf' })).toBe('');
    expect(kiemFileAnh({ type: 'image/gif', name: 'a.gif', size: 1 })).toBe(CAU_LOI_FILE);
    expect(kiemFileAnh({ type: 'image/jpeg', name: 'a.jpg', size: CO_TOI_DA + 1 })).toBe(CAU_LOI_FILE);
  });

  it('YC3.3-NT3 chọn 15 ảnh khi chưa có ảnh nào thì chỉ nhận 12, bỏ 3', () => {
    const r = chiaChoTrong(0, Array.from({ length: 15 }, (_, i) => i));
    expect(r.nhan).toEqual([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]);
    expect(r.bo).toBe(3);
    expect(chiaChoTrong(10, [1, 2, 3])).toEqual({ nhan: [1, 2], bo: 1 });
    expect(chiaChoTrong(12, [1])).toEqual({ nhan: [], bo: 1 });
    expect(cauBoAnh(3)).toBe('Mỗi căn tối đa 12 ảnh. Đã bỏ 3 ảnh.');
  });

  it('YC3.3 bước 23 thu ảnh về cạnh dài 1600 px, giữ tỉ lệ; ảnh nhỏ giữ nguyên', () => {
    expect(coMoi(4032, 3024)).toEqual({ rong: 1600, cao: 1200 });
    expect(coMoi(3024, 4032)).toEqual({ rong: 1200, cao: 1600 });
    expect(coMoi(800, 600)).toEqual({ rong: 800, cao: 600 });
  });
});

/** Ảnh giả: nền xám, viền trắng theo số điểm từng bên. */
function anhCoVien(rong: number, cao: number, v: { trai?: number; phai?: number; tren?: number; duoi?: number }) {
  const d = new Uint8ClampedArray(rong * cao * 4).fill(255);
  for (let y = v.tren ?? 0; y < cao - (v.duoi ?? 0); y++) {
    for (let x = v.trai ?? 0; x < rong - (v.phai ?? 0); x++) d.fill(90, (y * rong + x) * 4, (y * rong + x) * 4 + 3);
  }
  return d;
}

describe('YC3.3-NT7 · cắt khung trắng của máy chụp', () => {
  it('YC3.3-NT7 ảnh có khung trắng đều hai bên thì cắt hết khung', () => {
    expect(catVienTrang(anhCoVien(400, 300, { trai: 16, phai: 17, tren: 16, duoi: 30 }), 400, 300))
      .toEqual({ x: 18, y: 18, rong: 363, cao: 250 });
  });

  it('YC3.3-NT7 ảnh không có khung thì giữ nguyên', () => {
    expect(catVienTrang(anhCoVien(400, 300, {}), 400, 300)).toEqual({ x: 0, y: 0, rong: 400, cao: 300 });
  });

  it('YC3.3-NT7 trắng một bên, trắng quá rộng, hay trắng cả ảnh thì giữ nguyên', () => {
    const nguyen = { x: 0, y: 0, rong: 400, cao: 300 };
    expect(catVienTrang(anhCoVien(400, 300, { trai: 20 }), 400, 300)).toEqual(nguyen);
    expect(catVienTrang(anhCoVien(400, 300, { trai: 100, phai: 100 }), 400, 300)).toEqual(nguyen);
    expect(catVienTrang(new Uint8ClampedArray(400 * 300 * 4).fill(255), 400, 300)).toEqual(nguyen);
    expect(catVienTrang(new Uint8ClampedArray(4).fill(255), 1, 1)).toEqual({ x: 0, y: 0, rong: 1, cao: 1 });
  });
});
