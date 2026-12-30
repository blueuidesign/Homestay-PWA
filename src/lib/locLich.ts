// Bộ lọc lịch dùng chung cho lịch tuần của chủ nhà CN2 (YC2.5 bước 21) và lịch của sale S1 (YC7.1 bước 7a). Tùng 30/12/2026.
// Lọc theo căn: căn khớp thì hiện đủ bảy ngày, kể cả các ngày không mang trạng thái đang lọc (YC2.5-NT4).
import { chuPhongNgu } from './can';
import type { DongLichSale } from './lichSale';
import type { DatPhongLich } from './lich';
import { congNgay, type Ngay } from './ngay';

export type MucLoc = { khoa: string; chu: string };

/** Một căn đưa vào bộ lọc; `trangThai` là các trạng thái căn có trong khoảng đang xem. */
export type CanLoc = {
  id: string; ten: string; soPhongNgu: number | null; tenToa: string | null; nguoiLon: number | null; treEm: number | null;
  /** Chỉ lịch của sale: tên chủ nhà, "Căn của tôi" với căn của chính sale. */
  chu?: string | null;
  trangThai: readonly string[];
};

/** Lựa chọn đang có. Trong một mục chọn nhiều thì khớp một là được; giữa các mục phải khớp hết. */
export type BoLoc = { can: string[]; trangThai: string[]; pn: string[]; toa: string[]; chu: string[]; khach: number | null };
export const LOC_TRONG: BoLoc = { can: [], trangThai: [], pn: [], toa: [], chu: [], khach: null };

export const TRANG_THAI_CHU: MucLoc[] = [
  { khoa: 'chua_coc', chu: 'Chưa cọc' }, { khoa: 'da_coc', chu: 'Đã cọc' },
  { khoa: 'da_thanh_toan', chu: 'Đã thanh toán' }, { khoa: 'trong', chu: 'Còn ngày trống' },
];
export const TRANG_THAI_SALE: MucLoc[] = [
  { khoa: 'trong', chu: 'Còn ngày trống' }, { khoa: 'kin_het', chu: 'Kín cả 7 ngày' },
  { khoa: 'ban', chu: 'Đặt phòng của bạn' }, { khoa: 'chua_biet', chu: 'Phải gọi chủ hỏi' },
];
export const CHU_CAN_CUA_TOI = 'Căn của tôi';
export const MUC_KHACH = [2, 4, 6, 8] as const;

/** YC2.5 bước 21: trạng thái tiền của các đặt phòng chạm tuần, thêm "trong" khi còn ít nhất một đêm trống. */
export function trangThaiTuan(canId: string, t2: Ngay, datPhong: readonly DatPhongLich[]): string[] {
  const den = congNgay(t2, 7);
  const cua = datPhong.filter((b) => b.canId === canId && b.ngayNhan < den && b.ngayTra > t2);
  const kq = new Set<string>();
  for (const b of cua) if (b.trangThaiTien) kq.add(b.trangThaiTien);
  for (let i = 0; i < 7; i++) {
    const d = congNgay(t2, i);
    if (!cua.some((b) => b.ngayNhan <= d && d < b.ngayTra)) { kq.add('trong'); break; }
  }
  return [...kq];
}

/** YC7.1 bước 7a: căn trên lịch của sale, gom từ các dòng từng đêm. Đêm chính sale đặt là "ban". */
export function canLocSale(dong: readonly DongLichSale[]): CanLoc[] {
  const theo = new Map<string, { can: Omit<CanLoc, 'trangThai'>; tt: Set<string>; kin: boolean }>();
  for (const d of dong) {
    let c = theo.get(d.canId);
    if (!c) {
      const toa = d.tenToa?.trim();
      c = {
        can: {
          id: d.canId, ten: toa ? `${toa} ${d.maCan.trim()}` : d.maCan.trim(), soPhongNgu: d.soPhongNgu, tenToa: d.tenToa,
          nguoiLon: d.nguoiLon ?? null, treEm: d.treEm ?? null,
          chu: d.nhom === 'cua_toi' ? CHU_CAN_CUA_TOI : d.tenChu?.trim() || null,
        },
        tt: new Set(), kin: true,
      };
      theo.set(d.canId, c);
    }
    if (d.o === 'trong' || d.o === 'chua_biet') { c.tt.add(d.o); c.kin = false; }
    if (d.o === 'ban' || (d.o === 'kin' && d.tenSale)) c.tt.add('ban');
  }
  return [...theo.values()].map(({ can, tt, kin }) => ({ ...can, trangThai: kin ? [...tt, 'kin_het'] : [...tt] }));
}

const khac = (ds: (string | null | undefined)[]) => [...new Set(ds.map((x) => x?.trim()).filter((x): x is string => !!x))];

/** Các mục trong "Thêm lọc". Mục nào không có gì để chọn thì rỗng, màn không hiện (YC2.5-NT5). */
export function mucThemLoc(ds: readonly CanLoc[]): { pn: MucLoc[]; toa: MucLoc[]; khach: number[]; chu: MucLoc[] } {
  const so = [...new Set(ds.map((c) => c.soPhongNgu).filter((x): x is number => x != null))].sort((a, b) => a - b);
  const chu = khac(ds.map((c) => c.chu));
  const nhieuNhat = Math.max(0, ...ds.map((c) => (c.nguoiLon ?? 0) + (c.treEm ?? 0)));
  return {
    pn: so.length >= 2 ? so.map((p) => ({ khoa: String(p), chu: p === 0 ? chuPhongNgu(0) : `${p} phòng ngủ` })) : [],
    toa: khac(ds.map((c) => c.tenToa)).map((t) => ({ khoa: t, chu: t })),
    khach: MUC_KHACH.filter((n) => n <= nhieuNhat),
    chu: chu.length >= 2 ? chu.map((t) => ({ khoa: t, chu: t })) : [],
  };
}

const mot = (chon: readonly string[], co: string | null | undefined) => !chon.length || (co != null && chon.includes(co));

/** YC2.5-NT3, NT4, NT5, NT8; YC7.1-NT10. Căn chưa ghi thông tin đang lọc thì không khớp. */
export function khopLoc(c: CanLoc, l: BoLoc): boolean {
  return mot(l.can, c.id)
    && (!l.trangThai.length || l.trangThai.some((t) => c.trangThai.includes(t)))
    && mot(l.pn, c.soPhongNgu == null ? null : String(c.soPhongNgu))
    && mot(l.toa, c.tenToa?.trim())
    && mot(l.chu, c.chu?.trim())
    && (l.khach == null || (c.nguoiLon ?? 0) + (c.treEm ?? 0) >= l.khach);
}

/** Bỏ lựa chọn trỏ tới căn không còn (căn bị xóa ở máy khác), để không kẹt ở bảng rỗng. */
export function donLoc(l: BoLoc, ds: readonly CanLoc[]): BoLoc {
  const giu = (chon: string[], co: (c: CanLoc) => string | null | undefined) => chon.filter((k) => ds.some((c) => co(c)?.trim() === k));
  return {
    ...l, can: giu(l.can, (c) => c.id), pn: giu(l.pn, (c) => (c.soPhongNgu == null ? null : String(c.soPhongNgu))),
    toa: giu(l.toa, (c) => c.tenToa), chu: giu(l.chu, (c) => c.chu),
  };
}

export const soThemLoc = (l: BoLoc): number => l.pn.length + l.toa.length + l.chu.length + (l.khach == null ? 0 : 1);
export const dangLoc = (l: BoLoc): boolean => l.can.length + l.trangThai.length + soThemLoc(l) > 0;

/** Chữ trên nút: chưa chọn thì tên nút, chọn một thì tên mục đó, chọn nhiều thì "Mã căn · 2". */
export function chuNutLoc(ten: string, muc: readonly MucLoc[], chon: readonly string[]): string {
  if (!chon.length) return ten;
  return chon.length === 1 ? muc.find((m) => m.khoa === chon[0])?.chu ?? ten : `${ten} · ${chon.length}`;
}
