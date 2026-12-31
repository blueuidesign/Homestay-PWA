// CN7 · Khu "Nhóm sale" ở tab Sale của chủ nhà (YC14.3, QD30, PQ22.CHU, PQ15.CHU): nhóm nào xin dùng căn, ai trong nhóm,
// đồng ý, không đồng ý, tắt, bật lại. Chủ nhà không thấy tiền chênh, số điện thoại của thành viên. Không có nhóm nào thì không hiện.
import { useCallback, useEffect, useState } from 'react';
import { NutGhi } from '../chung/dangTai';
import { cauBaoLoi } from '../chung/matKetNoi';
import { useQuayLaiTuNen } from '../chung/nhap';
import { useToast } from '../chung/Toast';
import type { DichVuNhom, NhomXinChia } from '../lib/dichVuNhom';
import { HoiLai } from './CN704ChiTietSale';
import './S8DoiNhom.css';

export const cauHoiTat = (ten: string) => `Tắt chia sẻ cho nhóm ${ten}? Các thành viên không còn thấy căn và giá của bạn, yêu cầu đang chờ của họ không nhận được nữa. Trưởng nhóm vẫn xem như trước. Đặt phòng đã chốt vẫn giữ.`;

export function KhuNhomSale(props: { dv?: Pick<DichVuNhom, 'nhomXinChia' | 'traLoi'> }) {
  const { dv } = props;
  const hienToast = useToast();
  const [ds, datDs] = useState<NhomXinChia[]>([]);
  const [loi, datLoi] = useState(false);
  const [tat, datTat] = useState<NhomXinChia | null>(null);
  const tai = useCallback(async () => {
    if (!dv) return;
    try { datDs(await dv.nhomXinChia()); datLoi(false); } catch { datLoi(true); }
  }, [dv]);
  useEffect(() => { void tai(); }, [tai]);
  useQuayLaiTuNen(() => { void tai(); });
  const traLoi = async (n: NhomXinChia, cho: boolean) => {
    try {
      await dv!.traLoi(n.nhomId, cho);
      hienToast(cho ? `Nhóm ${n.ten} xem được căn của bạn` : n.trangThai === 'dong_y' ? `Đã tắt chia sẻ cho nhóm ${n.ten}` : `Đã từ chối nhóm ${n.ten}`);
      datTat(null);
    } catch (e) { hienToast(cauBaoLoi(e), 'loi'); }
    await tai();
  };
  if (loi) {
    return (
      <section className="cn7-the" aria-label="Nhóm sale">
        <p className="cn7-moi-cau">Chưa tải được nhóm sale.</p>
        <button type="button" className="hh-btn hh-btn--secondary" onClick={() => void tai()}>Thử lại nhóm sale</button>
      </section>
    );
  }
  if (ds.length === 0) return null;
  return (
    <section className="cn7-nhom" aria-label={`Nhóm sale · ${ds.length}`}>
      <h2 className="cn7-muc">Nhóm sale · {ds.length}</h2>
      {ds.map((n) => (
        <article key={n.nhomId} className="cn7-the" aria-label={`Nhóm ${n.ten}`}>
          <div className="cn7-moi-chu">
            <h3 className="cn7-moi-tieu-de">{n.ten}</h3>
            <p className="cn7-moi-cau">
              {n.trangThai === 'cho' ? `${n.tenTruong} muốn cho nhóm xem lịch và giá ${n.soCan} căn của bạn.`
                : n.trangThai === 'dong_y' ? `Cả nhóm đang xem được lịch và giá ${n.soCan} căn của bạn.`
                  : 'Nhóm không xem được căn của bạn.'}
            </p>
            <p className="cn7-phu-chu">Trưởng nhóm: {n.tenTruong}. {n.thanhVien.length ? `Thành viên: ${n.thanhVien.join(', ')}.` : 'Chưa có thành viên khác.'}</p>
            {n.trangThai === 'cho' && <p className="cn7-phu-chu">Đồng ý một lần cho cả nhóm, kể cả người vào sau. Bạn tắt được bất cứ lúc nào.</p>}
          </div>
          {n.trangThai === 'cho' ? (
            <div className="s8-nhom-nut">
              <NutGhi chu="Không đồng ý" lop="hh-btn hh-btn--secondary" onGhi={() => traLoi(n, false)} />
              <NutGhi chu="Đồng ý" lop="hh-btn hh-btn--primary" onGhi={() => traLoi(n, true)} />
            </div>
          ) : n.trangThai === 'dong_y'
            ? <button type="button" className="hh-btn hh-btn--secondary hh-btn--block" onClick={() => datTat(n)}>Tắt chia sẻ cho nhóm</button>
            : <NutGhi chu="Cho nhóm xem" lop="hh-btn hh-btn--secondary hh-btn--block" onGhi={() => traLoi(n, true)} />}
        </article>
      ))}
      {tat && <HoiLai cau={cauHoiTat(tat.ten)} chuLam="Tắt chia sẻ" chuDangLam="Đang tắt…" nhan="Tắt chia sẻ cho nhóm" onLam={() => traLoi(tat, false)} onKhong={() => datTat(null)} />}
    </section>
  );
}
