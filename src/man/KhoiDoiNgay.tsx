// Khối lời xin đổi ngày ở chi tiết đặt phòng có sale (YC5.6, YC5-H23): chủ nhà thấy đang chờ và rút được; sale nhập giá bán
// mới rồi đồng ý, hoặc từ chối. Trong lúc chờ đặt phòng cũ giữ nguyên.
import { useCallback, useEffect, useRef, useState } from 'react';
import { NutGhi } from '../chung/dangTai';
import { cauBaoLoi } from '../chung/matKetNoi';
import { useToast } from '../chung/Toast';
import {
  CAU_DA_DONG_Y_DOI, CAU_DA_RUT, CAU_DA_TU_CHOI_DOI, type LoiXinDoiNgay,
} from '../lib/doiNgay';
import type { DichVuHuyDatPhong } from '../lib/dichVuHuyDatPhong';
import { khoangNgay } from '../lib/lich';
import { docSoTienGo, vietSo, vietTien } from '../lib/tien';
import './KhoiHuyDatPhong.css';

export function KhoiDoiNgay(props: {
  bookingId: string; dv: DichVuHuyDatPhong; tenBenKia: string; onDoi?: () => void;
}) {
  const { bookingId, dv, onDoi } = props;
  const [xin, datXin] = useState<LoiXinDoiNgay | null>(null);
  const [gia, datGia] = useState('');
  const hienToast = useToast();
  const lan = useRef(0);

  const doc = useCallback(async () => {
    if (!dv.doiNgay) return;
    const so = ++lan.current;
    try {
      const r = await dv.doiNgay(bookingId);
      if (so === lan.current) datXin(r);
    } catch {
      // HV2: không đọc được thì không hiện khối; màn cha đã có báo lỗi mạng.
    }
  }, [dv, bookingId]);
  useEffect(() => { void doc(); }, [doc]);

  const lam = async (viec: () => Promise<void>, cau: string) => {
    try {
      await viec();
      hienToast(cau);
    } catch (e) {
      hienToast(cauBaoLoi(e), 'loi');
    }
    await doc();
    onDoi?.();
  };

  if (!xin) return null;
  const moi = `${khoangNgay(xin.ngayNhan, xin.ngayTra)} · ${vietTien(xin.tienPhong)}`;
  const giaBan = docSoTienGo(gia);
  return (
    <section className="khuy" aria-label="Xin đổi ngày">
      {xin.tinhTrang !== 'cho' ? (
        <p className="khuy-cau">
          {xin.tinhTrang === 'tu_choi' ? 'Lời xin đổi ngày đã bị từ chối' : 'Lời xin đổi ngày đã hết hạn sau 7 ngày'}: {moi}
        </p>
      ) : xin.laSale ? (
        <>
          <p className="khuy-cau">{props.tenBenKia} xin đổi thành {moi} (giá chủ nhà). Đặt phòng cũ giữ nguyên tới khi bạn đồng ý.</p>
          <label className="khuy-cau">
            Giá bán mới cho khách
            <input className="hh-input" type="text" inputMode="numeric" aria-label="Giá bán mới cho khách" value={gia}
                   onChange={(e) => { const v = docSoTienGo(e.target.value); if (v !== undefined) datGia(v == null ? '' : vietSo(v)); }} />
          </label>
          <div className="khuy-nut">
            <NutGhi chu="Từ chối đổi" chuDangGhi="Đang lưu…" lop="hh-btn hh-btn--secondary hh-btn--block"
                    onGhi={() => lam(() => dv.traLoiDoiNgay!(bookingId, false), CAU_DA_TU_CHOI_DOI)} />
            <NutGhi chu="Đồng ý đổi" chuDangGhi="Đang lưu…" lop="hh-btn hh-btn--primary hh-btn--block" disabled={!giaBan}
                    onGhi={() => lam(() => dv.traLoiDoiNgay!(bookingId, true, giaBan!), CAU_DA_DONG_Y_DOI)} />
          </div>
        </>
      ) : (
        <>
          <p className="khuy-cau">Đang chờ {props.tenBenKia} đồng ý đổi thành {moi}.</p>
          <NutGhi chu="Rút lời xin" chuDangGhi="Đang lưu…" lop="hh-btn hh-btn--text"
                  onGhi={() => lam(() => dv.rutDoiNgay!(bookingId), CAU_DA_RUT)} />
        </>
      )}
    </section>
  );
}
