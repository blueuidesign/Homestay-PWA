// Hủy đặt phòng có sale (YC5.8, QD12): tình trạng hủy đọc từ fn_tinh_trang_huy và chữ trên màn (bước 33 đến 36).
import { ngayThang } from './can';

export type TinhTrang = 'hieu_luc' | 'cho_dong_y' | 'bi_tu_choi' | 'da_huy';
export interface TinhTrangHuy {
  tinhTrang: TinhTrang;
  xinHuyDuoc: boolean;
  toiXin: boolean;
  traLoiDuoc: boolean;
  tenNguoiXin: string | null;
  /** Bên kia đã xóa tài khoản: hủy luôn, không cần ai đồng ý. */
  huyThang?: boolean;
  /** Chủ nhà, khách đã đưa tiền: hủy hay đồng ý hủy phải chọn tiền đi đâu (YC5-H21). */
  hoiTien?: boolean;
  /** Khách đã ở ít nhất một đêm: không hủy cả đặt phòng (YC5-H22). */
  daNhanPhong?: boolean;
  tienKhiHuy?: TienKhiHuy;
}

export type TienKhiHuy = 'da_tra' | 'giu_lai';
export const CAU_HOI_TIEN = 'Khách đã đưa tiền. Tiền đó thế nào?';
export const CHU_DA_TRA = 'Đã trả lại khách';
export const CHU_GIU_LAI = 'Giữ lại tiền';
export const CAU_DA_NHAN_PHONG = 'Khách đã nhận phòng nên không hủy cả đặt phòng được. Muốn trả sớm thì sửa ngày trả.';

export function nhanTienKhiHuy(t: TienKhiHuy): string {
  return t === 'da_tra' ? 'Đã trả lại tiền cho khách' : 'Chủ nhà giữ lại tiền';
}

export const CAU_DA_XIN_HUY = 'Đã gửi lời xin hủy';
export const CAU_DA_DONG_Y_HUY = 'Đã hủy đặt phòng';
export const CAU_KHONG_DONG_Y_HUY = 'Đã giữ đặt phòng';

/** Đọc jsonb của fn_tinh_trang_huy. */
export function docTinhTrangHuy(d: Record<string, unknown>): TinhTrangHuy {
  const tt = d.tinh_trang;
  return {
    tinhTrang: tt === 'cho_dong_y' || tt === 'bi_tu_choi' || tt === 'da_huy' ? tt : 'hieu_luc',
    xinHuyDuoc: d.xin_huy_duoc === true,
    toiXin: d.toi_xin === true,
    traLoiDuoc: d.tra_loi_duoc === true,
    ...(d.huy_thang === true ? { huyThang: true } : {}),
    ...(d.hoi_tien === true ? { hoiTien: true } : {}),
    ...(d.da_nhan_phong === true ? { daNhanPhong: true } : {}),
    ...(d.tien_khi_huy === 'da_tra' || d.tien_khi_huy === 'giu_lai' ? { tienKhiHuy: d.tien_khi_huy as TienKhiHuy } : {}),
    tenNguoiXin: typeof d.ten_nguoi_xin === 'string' ? d.ten_nguoi_xin : null,
  };
}

/** YC5.8 bước 33 đến 36: nhãn ở cả hai bên. */
export function nhanHuy(t: TinhTrangHuy): string | null {
  if (t.tinhTrang === 'cho_dong_y') return 'Chờ đồng ý hủy';
  if (t.tinhTrang === 'bi_tu_choi') return 'Bị từ chối hủy';
  if (t.tinhTrang === 'da_huy') return 'Đã hủy';
  return null;
}

/** YC5.8 bước 33: "Xin hủy đặt phòng 1509 · 10/10 → 12/10? Sale Hùng phải đồng ý thì mới hủy." */
export function cauHoiXinHuy(maCan: string, ngayNhan: string, ngayTra: string, tenBenKia: string): string {
  return `Xin hủy đặt phòng ${maCan.trim()} · ${ngayThang(ngayNhan)} → ${ngayThang(ngayTra)}? ${tenBenKia} phải đồng ý thì mới hủy.`;
}

export function cauHoiHuyThang(maCan: string, ngayNhan: string, ngayTra: string, tenBenKia: string): string {
  return `Hủy đặt phòng ${maCan.trim()} · ${ngayThang(ngayNhan)} → ${ngayThang(ngayTra)}? ${tenBenKia} đã xóa tài khoản nên đặt phòng hủy ngay.`;
}

/** YC5.8 bước 34: dòng bên kia thấy. */
export function cauNguoiXin(t: TinhTrangHuy): string {
  return `${t.tenNguoiXin ?? 'Bên kia'} xin hủy đặt phòng này`;
}
