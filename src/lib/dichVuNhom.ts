// Đội nhóm sale (YC14, QD30, PQ22, PQ15, PQ10). Đọc và ghi qua các hàm fn_* của nhóm; database tự kiểm ai là trưởng nhóm, thành viên,
// chủ nhà và chỉ trả đúng phần người gọi được thấy. App không tự lọc số của người khác.
import type { SupabaseClient } from '@supabase/supabase-js';
import { LoiNguoiDung } from '../chung/matKetNoi';
import { khoangNgay } from './lich';
import type { Ngay } from './ngay';
import { vietTienGon } from './tien';

/** cho: chờ chủ nhà; dong_y: cả nhóm xem được; tu_choi, tat: chủ nhà không cho. */
export type TrangThaiNguon = 'cho' | 'dong_y' | 'tu_choi' | 'tat';

/** YC14.1 bước 2: một chủ nhà trưởng nhóm có thể chia cho nhóm. trangThai null là chưa chia. */
export type NguonDeChia = { chuId: string; tenChu: string; soCan: number; trangThai: TrangThaiNguon | null };
export type ChoChuNhom = { id: string; tenSale: string; laToi: boolean; maCan: string; tenToa: string | null; ngayNhan: Ngay; ngayTra: Ngay };
/** so, chenh: chỉ trưởng nhóm nhận số của người khác (YC14.2-NT4); không được thấy thì null. */
export type ThanhVienNhom = { saleId: string; ten: string; laTruong: boolean; laToi: boolean; so: number | null; chenh: number | null };
export type NhomCuaToi = {
  nhomId: string; ten: string; laTruong: boolean; thang: Ngay;
  truong: { ten: string; soDienThoai: string | null; daXoa: boolean };
  nhomSo: number | null; nhomChenh: number | null; toiSo: number; toiChenh: number;
  choChu: ChoChuNhom[]; thanhVien: ThanhVienNhom[];
  nguon: { chuId: string; tenChu: string; trangThai: TrangThaiNguon; soCan: number }[];
};
export type ChiTietThanhVien = {
  saleId: string; ten: string; soDienThoai: string | null; vaoNgay: Ngay; so: number; chenh: number;
  dangLam: { id: string; loai: 'cho' | 'da_chot'; maCan: string; tenToa: string | null; ngayNhan: Ngay; ngayTra: Ngay }[];
};
/** YC14.1 bước 5: xem trước lời mời; không có giá, mã căn, số điện thoại (PQ22.LINK). */
export type LoiMoiNhom =
  | { trangThai: 'khong_dung_duoc' }
  | { trangThai: 'hop_le'; ten: string; tenTruong: string; soThanhVien: number; soChu: number; soCan: number; daVao: boolean; nhomKhac: boolean; saiVai: boolean };
/** YC14.3 bước 1: nhóm sale đang xin hay đang dùng căn của chủ nhà. */
export type NhomXinChia = { nhomId: string; ten: string; tenTruong: string; trangThai: TrangThaiNguon; soCan: number; thanhVien: string[] };

export interface DichVuNhom {
  doc(thang: Ngay): Promise<NhomCuaToi | null>;
  nguonDeChia(): Promise<NguonDeChia[]>;
  tao(ten: string, chuIds: string[]): Promise<void>;
  sua(ten: string, chuIds: string[]): Promise<void>;
  layLink(): Promise<string>;
  doiLink(): Promise<string>;
  xemLoiMoi(ma: string): Promise<LoiMoiNhom>;
  vao(ma: string): Promise<void>;
  roi(): Promise<void>;
  xoaThanhVien(saleId: string): Promise<void>;
  giaiTan(): Promise<void>;
  chiTiet(saleId: string, thang: Ngay): Promise<ChiTietThanhVien>;
  /** YC14.3, phía chủ nhà. */
  nhomXinChia(): Promise<NhomXinChia[]>;
  traLoi(nhomId: string, cho: boolean): Promise<void>;
}

type Rpc = Record<string, unknown>;
const chu = (x: unknown): string | null => (typeof x === 'string' && x !== '' ? x : null);
const so = (x: unknown): number | null => (x == null ? null : Number(x));
const mang = (x: unknown): Rpc[] => (Array.isArray(x) ? (x as Rpc[]) : []);
const trangThai = (x: unknown): TrangThaiNguon | null => (x === 'cho' || x === 'dong_y' || x === 'tu_choi' || x === 'tat' ? x : null);

export function docNhom(d: Rpc | null | undefined): NhomCuaToi | null {
  if (!d || d.co_nhom !== true) return null;
  const t = (d.truong ?? {}) as Rpc;
  return {
    nhomId: String(d.nhom_id), ten: String(d.ten ?? ''), laTruong: d.la_truong === true, thang: String(d.thang).slice(0, 10),
    truong: { ten: chu(t.ten) ?? 'Trưởng nhóm', soDienThoai: chu(t.so_dien_thoai), daXoa: t.da_xoa === true },
    nhomSo: so(d.nhom_so), nhomChenh: so(d.nhom_chenh), toiSo: so(d.toi_so) ?? 0, toiChenh: so(d.toi_chenh) ?? 0,
    choChu: mang(d.cho_chu).map((x) => ({
      id: String(x.id), tenSale: chu(x.ten_sale) ?? 'Sale', laToi: x.la_toi === true, maCan: String(x.ma_can ?? ''), tenToa: chu(x.ten_toa),
      ngayNhan: String(x.ngay_nhan), ngayTra: String(x.ngay_tra),
    })),
    thanhVien: mang(d.thanh_vien).map((x) => ({
      saleId: String(x.sale_id), ten: chu(x.ten) ?? 'Sale', laTruong: x.la_truong === true, laToi: x.la_toi === true, so: so(x.so), chenh: so(x.chenh),
    })),
    nguon: mang(d.nguon).flatMap((x) => {
      const tt = trangThai(x.trang_thai);
      return tt ? [{ chuId: String(x.chu_id), tenChu: chu(x.ten_chu) ?? 'Chủ nhà', trangThai: tt, soCan: so(x.so_can) ?? 0 }] : [];
    }),
  };
}

export function docLoiMoiNhom(d: Rpc | null | undefined): LoiMoiNhom {
  if (!d || d.trang_thai !== 'hop_le') return { trangThai: 'khong_dung_duoc' };
  return {
    trangThai: 'hop_le', ten: String(d.ten ?? ''), tenTruong: chu(d.ten_truong) ?? 'Sale', soThanhVien: so(d.so_thanh_vien) ?? 0,
    soChu: so(d.so_chu) ?? 0, soCan: so(d.so_can) ?? 0, daVao: d.da_vao === true, nhomKhac: d.nhom_khac === true, saiVai: d.sai_vai === true,
  };
}

/** pwa.md P4: link https trên tên miền đang chạy app, dạng /n/<mã>. */
export function duongDanLinkNhom(goc: string, ma: string): string {
  return `${goc.replace(/\/+$/, '')}/n/${ma}`;
}
/** YC14.1 bước 4: tin soạn sẵn khi chia sẻ link. */
export function tinMoiNhom(tenNhom: string, link: string): string {
  return `Mời bạn vào nhóm sale "${tenNhom}" trên Lịch phòng Hạ Long. Bấm link để dùng chung nguồn phòng của nhóm:\n${link}`;
}
/** S8-03: "4 thành viên · 3 chủ nhà · 7 căn"; chưa có chủ nhà nào đồng ý thì chỉ ghi số thành viên. */
export function dongLoiMoi(m: { soThanhVien: number; soChu: number; soCan: number }): string {
  return [`${m.soThanhVien} thành viên`, ...(m.soCan > 0 ? [`${m.soChu} chủ nhà`, `${m.soCan} căn`] : [])].join(' · ');
}
/** S8: "6 đặt phòng · chênh 3,1tr". */
export function dongSoThanhVien(t: Pick<ThanhVienNhom, 'so' | 'chenh'>): string | null {
  return t.so === null || t.chenh === null ? null : `${t.so} đặt phòng · chênh ${t.chenh === 0 ? '0đ' : vietTienGon(t.chenh)}`;
}
export function dongCanNgay(d: { maCan: string; tenToa: string | null; ngayNhan: Ngay; ngayTra: Ngay }): string {
  return `${[d.tenToa, d.maCan].filter(Boolean).join(' ')} · ${khoangNgay(d.ngayNhan, d.ngayTra).replace(/ \(.*/, '')}`;
}
/** Nhãn nguồn phòng chung ở phía trưởng nhóm. */
export const NHAN_NGUON: Record<TrangThaiNguon, string> = {
  cho: 'Chờ chủ đồng ý', dong_y: 'Đang chia sẻ', tu_choi: 'Chủ không đồng ý', tat: 'Chủ đã tắt',
};

function loiRpc(e: { message?: string; code?: string }): Error {
  if (e.code === '42501' || e.code === 'P0001') return new LoiNguoiDung(e.message ?? 'Có lỗi');
  return Object.assign(new Error(e.message ?? 'Lỗi'), { code: e.code });
}

export function taoDichVuNhomSupabase(sb: SupabaseClient): DichVuNhom {
  const goi = async (ten: string, p?: Rpc): Promise<unknown> => {
    const { data, error } = await sb.rpc(ten, p);
    if (error) throw loiRpc(error);
    return data;
  };
  return {
    async doc(thang) { return docNhom((await goi('fn_nhom_cua_toi', { p_thang: thang })) as Rpc); },
    async nguonDeChia() {
      return mang(await goi('fn_nguon_de_chia')).map((x) => ({
        chuId: String(x.chu_id), tenChu: chu(x.ten_chu) ?? 'Chủ nhà', soCan: so(x.so_can) ?? 0, trangThai: trangThai(x.trang_thai),
      }));
    },
    async tao(ten, chuIds) { await goi('fn_tao_nhom', { p_ten: ten, p_chu_ids: chuIds }); },
    async sua(ten, chuIds) { await goi('fn_sua_nhom', { p_ten: ten, p_chu_ids: chuIds }); },
    async layLink() { return String(await goi('fn_lay_link_nhom')); },
    async doiLink() { return String(await goi('fn_doi_link_nhom')); },
    async xemLoiMoi(ma) { return docLoiMoiNhom((await goi('fn_xem_link_nhom', { p_ma: ma })) as Rpc); },
    async vao(ma) { await goi('fn_vao_nhom', { p_ma: ma }); },
    async roi() { await goi('fn_roi_nhom'); },
    async xoaThanhVien(saleId) { await goi('fn_xoa_thanh_vien', { p_sale_id: saleId }); },
    async giaiTan() { await goi('fn_giai_tan_nhom'); },
    async chiTiet(saleId, thang) {
      const d = ((await goi('fn_chi_tiet_thanh_vien', { p_sale_id: saleId, p_thang: thang })) ?? {}) as Rpc;
      return {
        saleId: String(d.sale_id), ten: chu(d.ten) ?? 'Sale', soDienThoai: chu(d.so_dien_thoai), vaoNgay: String(d.vao_ngay), so: so(d.so) ?? 0, chenh: so(d.chenh) ?? 0,
        dangLam: mang(d.dang_lam).map((x) => ({
          id: String(x.id), loai: x.loai === 'cho' ? 'cho' as const : 'da_chot' as const, maCan: String(x.ma_can ?? ''), tenToa: chu(x.ten_toa),
          ngayNhan: String(x.ngay_nhan), ngayTra: String(x.ngay_tra),
        })),
      };
    },
    async nhomXinChia() {
      return mang(await goi('fn_nhom_xin_chia')).flatMap((x) => {
        const tt = trangThai(x.trang_thai);
        return tt ? [{
          nhomId: String(x.nhom_id), ten: String(x.ten ?? ''), tenTruong: chu(x.ten_truong) ?? 'Sale', trangThai: tt, soCan: so(x.so_can) ?? 0,
          thanhVien: Array.isArray(x.thanh_vien) ? (x.thanh_vien as unknown[]).map(String) : [],
        }] : [];
      });
    },
    async traLoi(nhomId, cho) { await goi('fn_tra_loi_nhom', { p_nhom_id: nhomId, p_cho: cho }); },
  };
}
