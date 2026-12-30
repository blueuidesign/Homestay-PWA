// Danh sách tòa dùng chung (YC3.4 bước 29 đến 33, QT6.3, YC3-H5). Đọc một lần qua RLS, lọc và xếp ở app.

/** Một dòng của toa_nha. khuVuc chỉ có ở tòa Home247 đặt sẵn (YC3-H5). */
export type ToaNha = { id: string; ten: string; khuVuc: string | null; home247: boolean };

/** YC3.4 bước 29: danh sách tòa và tòa người gọi đã dùng cho căn chưa ẩn của mình (mới dùng trước). */
export type DanhSachToa = { ds: ToaNha[]; daDung: string[] };

/** YC3.4 bước 29: chữ trên ô khi chưa chọn tòa. */
export const CHU_CHON_TOA = 'Chọn tòa nhà';
export const GHI_CHU_CHON_TOA = 'Chọn tòa có sẵn để sale lọc đúng tòa. Không thấy thì thêm tòa mới.';

/** YC3.4 bước 31: bỏ dấu tiếng Việt và hoa thường để so ("Mường" khớp "muong", "Đ" khớp "d"). */
export function boDau(s: string): string {
  return s.normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D').toLowerCase();
}

/** YC3.4 bước 31, YC3.4-NT1: chỉ còn tòa có tên chứa chữ đã gõ. Chưa gõ thì giữ cả danh sách. */
export function locToa(ds: ToaNha[], chu: string): ToaNha[] {
  const k = boDau(chu.trim());
  if (!k) return ds;
  return ds.filter((t) => boDau(t.ten).includes(k));
}

/** YC3.4 bước 31: dòng cuối danh sách, luôn có; đã gõ thì kèm tên. */
export function dongThemToaMoi(chu: string): string {
  const t = chu.trim();
  return t ? `+ Thêm tòa mới "${t}"` : '+ Thêm tòa mới';
}

/** YC3.4 bước 29: đủ mọi tòa. Tòa đã dùng (mới dùng trước), rồi tòa Home247 đặt sẵn, rồi tòa người khác thêm. */
export function xepToa(ds: ToaNha[], daDung: string[]): ToaNha[] {
  const bac = (t: ToaNha) => { const i = daDung.indexOf(t.id); return i >= 0 ? i : daDung.length + (t.home247 ? 0 : 1); };
  return [...ds].sort((a, b) => bac(a) - bac(b) || a.ten.localeCompare(b.ten, 'vi'));
}
