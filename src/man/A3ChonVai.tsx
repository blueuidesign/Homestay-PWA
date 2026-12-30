// A3, A3-00 · Chọn vai (YC1.1 bước 3 đến 5, QD5). Vai chỉ chọn màn mở đầu; ghi bằng fn_chon_vai.
import { useState, type ReactNode } from 'react';
import { cauBaoLoi } from '../chung/matKetNoi';
import type { Vai } from '../lib/dieuHuong';
import { Icon } from './TabChu';

const THE: { vai: Vai; ten: string; mo: string }[] = [
  { vai: 'chu_nha', ten: 'Tôi là chủ nhà', mo: 'Ghi lịch phòng, đặt giá, mời sale xem lịch.' },
  { vai: 'sale', ten: 'Tôi là sale', mo: 'Tìm phòng trống, gửi ảnh và giá cho khách.' },
];

/** Chủ nhà: ngôi nhà. Sale: bắt tay (Tùng 30/12/2026: đổi icon, icon do Claude chọn). */
const HINH: Record<Vai, ReactNode> = {
  chu_nha: <><path d="M15 21v-8a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1v8" /><path d="M3 10a2 2 0 0 1 .709-1.528l7-5.999a2 2 0 0 1 2.582 0l7 5.999A2 2 0 0 1 21 10v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" /></>,
  sale: <><path d="m11 17 2 2a1 1 0 1 0 3-3" /><path d="m14 14 2.5 2.5a1 1 0 1 0 3-3l-3.88-3.88a3 3 0 0 0-4.24 0l-.88.88a1 1 0 1 1-3-3l2.81-2.81a5.79 5.79 0 0 1 7.06-.87l.47.28a2 2 0 0 0 1.42.25L21 4" /><path d="m21 3 1 11h-2" /><path d="M3 3 2 14l6.5 6.5a1 1 0 1 0 3-3" /><path d="M3 4h8" /></>,
};

export function A3ChonVai(props: { onChon: (vai: Vai) => Promise<void> }) {
  const [chon, datChon] = useState<Vai | null>(null);
  const [dangGui, datDangGui] = useState(false);
  const [loi, datLoi] = useState<string | null>(null);

  const tiepTuc = async () => {
    if (!chon || dangGui) return;
    datDangGui(true);
    datLoi(null);
    try {
      await props.onChon(chon);
    } catch (e) {
      datLoi(cauBaoLoi(e));
      datDangGui(false);
    }
  };

  return (
    <main className="man man-a3">
      <div className="a3-than">
        <h1 className="a3-hoi" id="a3-hoi">Bạn dùng app để làm gì?</h1>
        <div className="a3-ds" role="radiogroup" aria-labelledby="a3-hoi">
          {THE.map((t) => {
            const dangChon = chon === t.vai;
            return (
              <button key={t.vai} type="button" role="radio" aria-checked={dangChon}
                      className={dangChon ? 'a3-the a3-the--chon' : 'a3-the'}
                      onClick={() => { datChon(t.vai); datLoi(null); }}>
                <span className="a3-dau-chon" aria-hidden="true">✓</span>
                <span className="a3-icon"><Icon co={30}>{HINH[t.vai]}</Icon></span>
                <span className="a3-ten">{t.ten}</span>
                <span className="a3-mo">{t.mo}</span>
              </button>
            );
          })}
        </div>
        {loi && <p className="cau-loi" role="alert">{loi}</p>}
        <button type="button" className="hh-btn hh-btn--primary hh-btn--block" disabled={!chon || dangGui}
                onClick={() => void tiepTuc()}>
          Tiếp tục
        </button>
        {!chon && <p className="dong-mo a3-nhac">Chọn một mục để tiếp tục</p>}
      </div>
    </main>
  );
}
