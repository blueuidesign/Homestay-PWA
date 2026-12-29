// Xin đổi ngày đặt phòng của sale (YC5.6, YC5-H23, Tùng chốt 29/12/2026): kiểu và chữ trên màn.
export interface LoiXinDoiNgay {
  tinhTrang: 'cho' | 'tu_choi' | 'het_han';
  laSale: boolean;
  ngayNhan: string;
  ngayTra: string;
  tienPhong: number;
}

export const CHU_GUI_XIN = 'Gửi sale xin đổi ngày';
export const CAU_DA_GUI_XIN = 'Đã gửi lời xin đổi ngày, chờ sale trả lời';
export const CAU_CHI_GUI_NGAY = 'Đơn của sale: đổi ngày phải được sale đồng ý. Lời xin chỉ gửi ngày và tiền phòng mới, phần khác sửa riêng sau.';
export const CAU_DA_DONG_Y_DOI = 'Đã đồng ý đổi ngày';
export const CAU_DA_TU_CHOI_DOI = 'Đã từ chối đổi ngày';
export const CAU_DA_RUT = 'Đã rút lời xin';

export function docDoiNgay(d: Record<string, unknown> | null): LoiXinDoiNgay | null {
  if (!d) return null;
  return {
    tinhTrang: d.tinh_trang as LoiXinDoiNgay['tinhTrang'], laSale: d.la_sale === true,
    ngayNhan: String(d.ngay_nhan), ngayTra: String(d.ngay_tra), tienPhong: Number(d.tien_phong),
  };
}
