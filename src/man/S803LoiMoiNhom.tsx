// S8-03 · Lời mời vào nhóm: màn của link /n/<mã> khi đã đăng nhập (YC14.1 bước 5, 6, YC14.1-NT5, PQ22.LINK, QD30, HV5).
// Nói rõ trước khi bấm: trưởng nhóm thấy số đặt phòng, tiền chênh, số điện thoại. "Từ chối" không ghi gì.
import { useCallback, useEffect, useState } from 'react';
import { KhungXam, NutGhi } from '../chung/dangTai';
import { cauBaoLoi, ManChuaTai } from '../chung/matKetNoi';
import { useToast } from '../chung/Toast';
import { dongLoiMoi, type DichVuNhom, type LoiMoiNhom } from '../lib/dichVuNhom';
import { chuDau } from './CN704ChiTietSale';
import './CN7DanhSachSale.css';
import './A8LoiMoiXemLich.css';

export function ManLinkNhom(props: { ma: string; dv: DichVuNhom | null | undefined; onVeLich: () => void; onDaVao: (tenNhom: string) => void }) {
  const { dv, ma } = props;
  const hienToast = useToast();
  const [m, datM] = useState<LoiMoiNhom | undefined>(undefined);
  const [loi, datLoi] = useState(false);
  const tai = useCallback(async () => {
    if (!dv) { datLoi(true); return; }
    datLoi(false);
    try { datM(await dv.xemLoiMoi(ma)); } catch { datLoi(true); }
  }, [dv, ma]);
  useEffect(() => { void tai(); }, [tai]);
  const khung = (than: React.ReactNode, chan?: React.ReactNode) => (
    <main className="man a8">
      <header className="a8-dau"><h1 className="a8-tieu-de">Lời mời vào nhóm</h1></header>
      <div className="a8-than">{than}</div>
      {chan && <div className="a8-chan">{chan}</div>}
    </main>
  );
  const bao = (dam: string, cau: string) => khung(
    <>
      <section className="a8-the a8-sale" role="alert"><b className="a8-ten-nho">{dam}</b><span className="a8-cau">{cau}</span></section>
      <button type="button" className="hh-btn hh-btn--secondary hh-btn--block" onClick={props.onVeLich}>Về Lịch</button>
    </>,
  );
  if (!m) return khung(loi ? <ManChuaTai onThuLai={() => void tai()} /> : <KhungXam />);
  if (m.trangThai !== 'hop_le') return bao('Link mời không dùng được', 'Link đã hết hạn, đã đổi, hoặc nhóm đã giải tán. Nhờ trưởng nhóm gửi link mới.');
  if (m.saiVai) return bao('Tài khoản này là chủ nhà', 'Đội nhóm chỉ dành cho sale. Dùng tài khoản sale để vào nhóm.');
  if (m.daVao) return bao(`Bạn đang ở nhóm ${m.ten}`, 'Xem nhóm ở tab Cá nhân, mục Đội nhóm.');
  if (m.nhomKhac) return bao('Bạn đang ở một nhóm khác', `Mỗi sale chỉ ở một nhóm. Rời nhóm cũ ở tab Cá nhân, mục Đội nhóm, rồi mở lại link để vào ${m.ten}.`);
  const vao = async () => {
    try {
      await dv!.vao(ma);
      props.onDaVao(m.ten);
    } catch (e) { hienToast(cauBaoLoi(e), 'loi'); await tai(); }
  };
  return khung(
    <>
      <section className="a8-the a8-sale" aria-label="Nhóm mời bạn">
        <span className="a8-tron" aria-hidden="true">{chuDau(m.tenTruong)}</span>
        <b className="a8-ten">{m.ten}</b>
        <span className="a8-so">{m.tenTruong} mời bạn vào nhóm</span>
        <span className="a8-so">{dongLoiMoi(m)}</span>
      </section>
      <section className="a8-the" aria-label="Khi vào nhóm">
        <h2 className="a8-muc">Khi vào nhóm</h2>
        <ul className="cn7-thay">
          <li className="cn7-thay-co">{m.soCan > 0 ? `Bạn tìm được ${m.soCan} căn chung của nhóm` : 'Bạn tìm được căn chung khi chủ nhà đồng ý'}</li>
          <li className="cn7-thay-co">Trưởng nhóm thấy số điện thoại, số đặt phòng và tiền chênh của bạn ở căn chung, từ lúc bạn vào nhóm</li>
          <li className="cn7-thay-co">Cả nhóm thấy bạn đang chờ chủ nhà căn nào, ngày nào</li>
          <li className="cn7-thay-co">Chủ nhà của căn chung thấy tên bạn</li>
          <li className="cn7-thay-khong">Không ai thấy tên, số điện thoại khách của bạn</li>
        </ul>
        <span className="a8-phu">Nguồn phòng riêng của bạn vẫn là của bạn. Rời nhóm được bất cứ lúc nào.</span>
      </section>
    </>,
    <>
      <NutGhi chu="Vào nhóm" chuDangGhi="Đang vào…" onGhi={vao} />
      <button type="button" className="hh-btn hh-btn--secondary hh-btn--block" onClick={props.onVeLich}>Từ chối</button>
    </>,
  );
}
