// Chữ và giá của S3 · Chi tiết căn của chủ nhà (YC7.4, QT5.4, GD13, glossary "Mức cộng của sale"). Tiền là số nguyên đồng.
import { chuPhongNgu, dongThongTin, ngayThang } from './can';
import { tenGoi, tenHang } from './lichSale';
import { cacDem, congNgay, laNgay, soDem, thuTrongTuan, type Ngay } from './ngay';
import { boChipMucCong, chuMuc, giaBanDem } from './mucCong';

/** Một đêm của khoảng đang xem: giá chủ, giá bán theo mức cộng đang lưu (null khi chưa có giá). */
export type DemChiTiet = { ngay: Ngay; giaChu: number | null; giaBan: number | null };
export type OLichChiTiet = { ngay: Ngay; o: 'kin' | 'trong'; tenSale?: string | null };

/** Dữ liệu fn_sale_chi_tiet_can khi sale được xem căn; ảnh đã đổi sang đường dẫn có hạn 1 giờ. */
export type ChiTietCanSale = {
  canId: string; maCan: string; tenToa: string | null; khuVuc: string | null; soPhongNgu: number | null; nguoiLon: number | null; treEm: number | null;
  loaiView: string | null; lichDoiLuc: string | null; anh: string[];
  chu: { ten: string; soDienThoai: string | null; soCan: number };
  gioNhan: string; gioTra: string; tu: Ngay; den: Ngay; dem: DemChiTiet[];
  tongGiaChu: number | null; tongGiaBan: number | null;
  mucCong: number; mucCongRieng: number | null; mucCongMacDinh: number; lamTron50k: boolean;
  lich: OLichChiTiet[];
};

/** HV5: database chỉ trả lý do. */
export type KetQuaChiTiet = { khongConQuyen: true; lyDo: string | null } | ({ khongConQuyen: false } & ChiTietCanSale);

/** YC7.4 bước 1, YC3.1: "ICON40 1509 · 2PN". */
export function tieuDeCan(c: Pick<ChiTietCanSale, 'maCan' | 'tenToa' | 'soPhongNgu'>): string {
  const ten = tenHang(c);
  return c.soPhongNgu != null ? `${ten} · ${chuPhongNgu(c.soPhongNgu)}` : ten;
}

/** YC7.4 bước 1, YC7.4-NT4: "2PN · 3 người lớn · view biển · Bãi Cháy", phần chưa nhập thì bỏ. */
export function dongThongTinCan(c: Pick<ChiTietCanSale, 'soPhongNgu' | 'nguoiLon' | 'treEm' | 'loaiView' | 'khuVuc'>): string {
  return dongThongTin({ soPhongNgu: c.soPhongNgu, nguoiLon: c.nguoiLon, treEm: c.treEm, loaiView: c.loaiView, tenToa: c.khuVuc });
}

/** YC7.4 bước 2: "Chủ nhà · 2 căn". */
export function chuChuNha(soCan: number): string {
  return `Chủ nhà · ${soCan} căn`;
}

/** YC7.4 bước 2: nút "Gọi" chỉ khi chủ nhà đã cho số; đường dẫn tel: chỉ có chữ số và dấu +. */
export function duongDanGoi(so: string | null): string | null {
  const s = (so ?? '').replace(/[^\d+]/g, '');
  return s ? `tel:${s}` : null;
}

/** YC7.4 bước 3: "10/10 → 12/10 (2 đêm)". */
export function chuKhoang(tu: Ngay, den: Ngay): string {
  return `${ngayThang(tu)} → ${ngayThang(den)} (${soDem(tu, den)} đêm)`;
}

/** Chip mức cộng: 'mac-dinh' (YC7-H7) hay một mức riêng (0 là "Không cộng"). */
export type ChonMuc = { loai: 'mac-dinh' } | { loai: 'rieng'; muc: number };

// YC7.5-NT5: bộ chip, chữ mức cộng, giá bán một đêm dùng chung với P10 (src/lib/mucCong.ts).
export { chuMuc, giaBanDem, MUC_CO_SAN } from './mucCong';

/** YC7-H7: chip "Mặc định" đứng đầu, ghi kèm mức mặc định: "Mặc định +400k". */
export function chuChipMacDinh(macDinh: number): string {
  return macDinh === 0 ? 'Mặc định (không cộng)' : `Mặc định ${chuMuc(macDinh)}`;
}

export type ChipMuc = { khoa: string; chu: string; chon: ChonMuc | 'tuy-chon'; dangChon: boolean };

/** YC7.4 bước 4, YC7-H7, YC7.5-NT5: chip "Mặc định" rồi bộ chip chung với P10; đang dùng mặc định thì chip đó được chọn sẵn. */
export function hangChip(c: Pick<ChiTietCanSale, 'mucCongRieng' | 'mucCongMacDinh'>): ChipMuc[] {
  return [
    { khoa: 'mac-dinh', chu: chuChipMacDinh(c.mucCongMacDinh), chon: { loai: 'mac-dinh' }, dangChon: c.mucCongRieng == null },
    ...boChipMucCong(c.mucCongRieng).map((x): ChipMuc => ({
      khoa: x.khoa, chu: x.chu, chon: x.muc === 'tuy-chon' ? 'tuy-chon' : { loai: 'rieng', muc: x.muc }, dangChon: x.dangChon,
    })),
  ];
}

/**
 * YC7.4 bước 4, YC7.4-NT1, NT7: "Giá bán cho khách" đổi ngay khi chọn chip, tính từ giá chủ từng đêm. Null khi có đêm chưa có giá.
 * Database tính lại cùng cách khi đọc lại (fn_sale_chi_tiet_can).
 */
export function giaBanTheoChon(c: Pick<ChiTietCanSale, 'dem' | 'mucCongMacDinh' | 'lamTron50k'>, chon: ChonMuc): number | null {
  const muc = chon.loai === 'mac-dinh' ? c.mucCongMacDinh : chon.muc;
  let tong = 0;
  for (const d of c.dem) {
    if (d.giaChu == null) return null;
    tong += giaBanDem(d.giaChu, muc, c.lamTron50k);
  }
  return c.dem.length ? tong : null;
}

/** Mức đang chọn theo dữ liệu database. */
export function chonHienTai(c: Pick<ChiTietCanSale, 'mucCongRieng'>): ChonMuc {
  return c.mucCongRieng == null ? { loai: 'mac-dinh' } : { loai: 'rieng', muc: c.mucCongRieng };
}

/** Một ô "Lịch 2 tuần tới". */
export type OHaiTuan = { ngay: Ngay; so: string; chu: string; loai: 'kin' | 'cua_ban' | 'trong' | 'qua'; khachHoi: boolean };

/**
 * YC7.4 bước 5, YC7-H6: 14 ô từ thứ Hai (database trả), "Kín", "Trống", hay tên sale ở đêm mình đã đặt (YC7.4-NT8); ngày đã qua để trống chữ (trừ Kín, như canvas);
 * đêm khách hỏi (từ ngày nhận tới trước ngày trả, QT2.1) được tô khi `toKhachHoi`.
 */
export function oHaiTuan(lich: readonly OLichChiTiet[], homNay: Ngay, khach: { tu: Ngay; den: Ngay } | null): OHaiTuan[] {
  return lich.map((l) => {
    const qua = l.ngay < homNay;
    const ten = l.o === 'kin' ? tenGoi(l.tenSale) : null;
    const loai = ten ? 'cua_ban' : l.o === 'kin' ? 'kin' : qua ? 'qua' : 'trong';
    return {
      ngay: l.ngay, so: String(Number(l.ngay.slice(8, 10))),
      chu: ten ?? (l.o === 'kin' ? 'Kín' : qua ? '' : 'Trống'), loai,
      khachHoi: !!khach && l.ngay >= khach.tu && l.ngay < khach.den,
    };
  });
}

/** YC7.4 bước 6: "Nhận phòng 14:00 · Trả phòng 12:00". */
export function chuGio(gioNhan: string, gioTra: string): string {
  return `Nhận phòng ${gioNhan} · Trả phòng ${gioTra}`;
}

/** YC7 Quy tắc "Chạm căn mở đâu", YC7-H6: khoảng mở S3 từ lịch 7 ngày là ngày đầu đang xem, 1 đêm, không tô ngày khách hỏi. */
export function khoangTuLich(tu: Ngay): { tu: Ngay; den: Ngay; khachHoi: false } {
  return { tu, den: congNgay(tu, 1), khachHoi: false };
}

/** fn_sale_chi_tiet_can nhận tối đa 31 đêm. */
export const TOI_DA_DEM = 31;
export const CAU_TOI_DA_DEM = `Mỗi lần xem tối đa ${TOI_DA_DEM} đêm`;
export type KhoangO = { tu: Ngay; den: Ngay };

/** YC7.4 bước 3a, YC7.4-NT9: đổi ngày nhận thì giữ số đêm. Ngày hỏng hay trước hôm nay (YC7-H1) thì giữ nguyên. */
export function doiNgayNhan(k: KhoangO, nhan: string, homNay: Ngay): KhoangO {
  return laNgay(nhan) && nhan >= homNay ? { tu: nhan, den: congNgay(nhan, soDem(k.tu, k.den)) } : k;
}

/** YC7.4 bước 3a: đổi ngày trả, phải sau ngày nhận. */
export function doiNgayTra(k: KhoangO, tra: string): KhoangO {
  return laNgay(tra) && tra > k.tu ? { tu: k.tu, den: tra } : k;
}

/** Thứ Hai của tuần có ngày này: ô đầu của "Lịch 2 tuần tới". */
export function thuHaiCua(ngay: Ngay): Ngay {
  return congNgay(ngay, -((thuTrongTuan(ngay) + 6) % 7));
}

/** YC7.4-NT10: các đêm đã kín trong khoảng đang chọn (theo phần lịch đã đọc về; database vẫn kiểm lại lúc gửi, QD6). */
export function demKinTrongKhoang(lich: readonly OLichChiTiet[], k: KhoangO): Ngay[] {
  const kin = new Set(lich.filter((l) => l.o === 'kin').map((l) => l.ngay));
  return cacDem(k.tu, k.den).filter((d) => kin.has(d));
}

/** YC7.4-NT10: "Đêm 13/10 và 14/10 đã kín. Đổi ngày để gửi yêu cầu." */
export function cauDemKin(dem: readonly Ngay[]): string {
  const n = dem.map(ngayThang);
  return `Đêm ${n.length > 1 ? `${n.slice(0, -1).join(', ')} và ${n[n.length - 1]}` : n[0]} đã kín. Đổi ngày để gửi yêu cầu.`;
}

/** Thứ trong tuần cho đầu lưới, theo canvas. */
export const THU_LUOI = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'] as const;

export const CAU_CHI_BAN_THAY = 'Chỉ bạn thấy giá này. Khách và chủ nhà không thấy phần cộng thêm.';
