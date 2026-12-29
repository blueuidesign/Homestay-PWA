// Lệnh hủy đặt phòng có sale fn_tinh_trang_huy, fn_xin_huy, fn_tra_loi_huy (YC5.8, QD12, QD4; PQ7, PQ17). Dùng chung cho
// chi tiết đặt phòng của chủ nhà (CN3-02) và của sale (S3-10).
import type { SupabaseClient } from '@supabase/supabase-js';
import { LoiNguoiDung } from '../chung/matKetNoi';
import { docDoiNgay, type LoiXinDoiNgay } from './doiNgay';
import { docTinhTrangHuy, type TienKhiHuy, type TinhTrangHuy } from './huyDatPhong';

export interface DichVuHuyDatPhong {
  /** YC5-H23: lời xin đổi ngày gần nhất còn cần hiện; không có thì null. */
  doiNgay?(bookingId: string): Promise<LoiXinDoiNgay | null>;
  xinDoiNgay?(bookingId: string, ngayNhan: string, ngayTra: string, tienPhong: number): Promise<void>;
  rutDoiNgay?(bookingId: string): Promise<void>;
  traLoiDoiNgay?(bookingId: string, dongY: boolean, giaBan?: number): Promise<void>;
  tinhTrangHuy(bookingId: string): Promise<TinhTrangHuy>;
  /** YC5.8 bước 33. Database từ chối thì LoiNguoiDung với câu của database. */
  xinHuy(bookingId: string, tien?: TienKhiHuy): Promise<void>;
  /** YC5.8 bước 35, 36. */
  traLoiHuy(bookingId: string, dongY: boolean, tien?: TienKhiHuy): Promise<void>;
}

function loiRpc(error: { message?: string; code?: string }): Error {
  if (error.code === '42501' || error.code === 'P0001') return new LoiNguoiDung(error.message ?? 'Có lỗi');
  return Object.assign(new Error(error.message ?? 'Lỗi'), { code: error.code });
}

export function taoDichVuHuySupabase(sb: SupabaseClient): DichVuHuyDatPhong {
  const goi = async (lenh: string, doiSo: Record<string, unknown>) => {
    const { data, error } = await sb.rpc(lenh, doiSo);
    if (error) throw loiRpc(error);
    return data;
  };
  return {
    async doiNgay(bookingId) {
      return docDoiNgay((await goi('fn_doi_ngay', { p_booking_id: bookingId })) as Record<string, unknown> | null);
    },
    async xinDoiNgay(bookingId, ngayNhan, ngayTra, tienPhong) {
      await goi('fn_xin_doi_ngay', { p_booking_id: bookingId, p_ngay_nhan: ngayNhan, p_ngay_tra: ngayTra, p_tien_phong: tienPhong });
    },
    async rutDoiNgay(bookingId) {
      await goi('fn_rut_doi_ngay', { p_booking_id: bookingId });
    },
    async traLoiDoiNgay(bookingId, dongY, giaBan) {
      await goi('fn_tra_loi_doi_ngay', { p_booking_id: bookingId, p_dong_y: dongY, ...(giaBan ? { p_gia_ban: giaBan } : {}) });
    },
    async tinhTrangHuy(bookingId) {
      const { data, error } = await sb.rpc('fn_tinh_trang_huy', { p_booking_id: bookingId });
      if (error) throw loiRpc(error);
      return docTinhTrangHuy((data ?? {}) as Record<string, unknown>);
    },
    async xinHuy(bookingId, tien) {
      const { error } = await sb.rpc('fn_xin_huy', { p_booking_id: bookingId, ...(tien ? { p_tien: tien } : {}) });
      if (error) throw loiRpc(error);
    },
    async traLoiHuy(bookingId, dongY, tien) {
      const { error } = await sb.rpc('fn_tra_loi_huy', { p_booking_id: bookingId, p_dong_y: dongY, ...(tien ? { p_tien: tien } : {}) });
      if (error) throw loiRpc(error);
    },
  };
}
