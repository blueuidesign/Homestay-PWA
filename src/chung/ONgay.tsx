// Ô chọn ngày dùng chung (BG28; YC5.1 bước 3, 3b; YC7.2 bước 2; YC10.4; YC4.5; YC1.6; YC13): chạm thì mở lịch tháng của app,
// cùng kiểu với CN1 Lịch tháng, thay cho lịch có sẵn của trình duyệt (mỗi máy một kiểu, có máy hiện tháng trước ngày).
// Ô nhập thật (type="date") vẫn nằm dưới, trong suốt: gõ ngày bằng bàn phím và trình đọc màn hình dùng ô đó.
import { useEffect, useId, useRef, useState } from 'react';
import { createPortal } from 'react-dom';
import { cacDemCuaThang, soOTrongDau } from '../lib/gia';
import { tenThang } from '../lib/lich';
import { homNay as homNayVN, laNgay, thuTrongTuan, type Ngay } from '../lib/ngay';
import { Icon, ICON_LICH } from '../man/TabChu';
import { TamDuoi } from './TamDuoi';
import './ONgay.css';

const ICON_TRUOC = <path d="m15 18-6-6 6-6" />;
const ICON_SAU = <path d="m9 18 6-6-6-6" />;
const THU = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
const TEN_THU = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];

/** "T5 31/12/2026". */
export const chuNgayDu = (n: Ngay) => `${TEN_THU[thuTrongTuan(n)]} ${n.slice(8, 10)}/${n.slice(5, 7)}/${n.slice(0, 4)}`;
/** "T5 31/12/26": chữ trên ô, năm hai số để vừa hai ô cạnh nhau ở máy rộng 360 px. */
const chuNgayGon = (n: Ngay) => chuNgayDu(n).replace(/\d\d(\d\d)$/, '$1');

function LichChon(props: { tieuDe: string; giaTri: string; min?: Ngay; tuNgay?: Ngay; homNay: Ngay; onChon: (n: Ngay) => void; onDong: () => void }) {
  const { giaTri, min, homNay } = props;
  const [thangXem, datThang] = useState(() => {
    const n = laNgay(giaTri) ? giaTri : min && min > homNay ? min : homNay;
    return { nam: Number(n.slice(0, 4)), thang: Number(n.slice(5, 7)) };
  });
  const { nam, thang } = thangXem;
  const doi = (d: number) => {
    const t = nam * 12 + thang - 1 + d;
    datThang({ nam: Math.floor(t / 12), thang: (t % 12) + 1 });
  };
  // Esc chỉ đóng lịch, không đóng luôn tấm nằm dưới (form sửa đặt phòng cũng là một tấm).
  const dong = useRef(props.onDong);
  dong.current = props.onDong;
  useEffect(() => {
    const phim = (e: KeyboardEvent) => { if (e.key === 'Escape') { e.stopImmediatePropagation(); dong.current(); } };
    window.addEventListener('keydown', phim, true);
    return () => window.removeEventListener('keydown', phim, true);
  }, []);
  const ngay = cacDemCuaThang(nam, thang);
  const hetTruoc = !!min && ngay[0]! <= min;
  return createPortal(
    <div className="lich-chon">
      <TamDuoi tieuDe={props.tieuDe} onDong={props.onDong}>
        <div className="lich-chon__dau">
          <button type="button" className="lich-chon__chuyen" aria-label="Tháng trước" disabled={hetTruoc} onClick={() => doi(-1)}><Icon co={20}>{ICON_TRUOC}</Icon></button>
          <span className="lich-chon__thang" aria-live="polite">{tenThang(nam, thang)}</span>
          <button type="button" className="lich-chon__chuyen" aria-label="Tháng sau" onClick={() => doi(1)}><Icon co={20}>{ICON_SAU}</Icon></button>
        </div>
        <div className="lich-chon__luoi" role="group" aria-label={tenThang(nam, thang)}>
          {THU.map((t) => <span key={t} className="lich-chon__thu" aria-hidden="true">{t}</span>)}
          {Array.from({ length: soOTrongDau(nam, thang) }, (_, i) => <span key={'t' + i} />)}
          {ngay.map((n) => {
            const lop = ['lich-chon__o'];
            if (n === homNay) lop.push('lich-chon__o--nay');
            if (props.tuNgay && laNgay(giaTri) && n >= props.tuNgay && n < giaTri) lop.push('lich-chon__o--trong-khoang');
            if (n === giaTri) lop.push('lich-chon__o--chon');
            return (
              <button key={n} type="button" className={lop.join(' ')} disabled={!!min && n < min} autoFocus={n === giaTri}
                      aria-pressed={n === giaTri} aria-label={chuNgayDu(n) + (n === homNay ? ', hôm nay' : '')} onClick={() => props.onChon(n)}>
                {Number(n.slice(8))}
              </button>
            );
          })}
        </div>
        {!(min && homNay < min) && (
          <button type="button" className="hh-btn hh-btn--secondary hh-btn--block" onClick={() => props.onChon(homNay)}>Hôm nay</button>
        )}
      </TamDuoi>
    </div>, document.body);
}

export function ONgay(props: {
  nhan: string;
  /** Ẩn nhãn trên màn khi chỗ gọi đã có tiêu đề; trình đọc màn hình vẫn đọc. */
  anNhan?: boolean;
  giaTri: string;
  onDoi: (v: string) => void;
  min?: Ngay;
  /** Ngày bắt đầu của khoảng: lịch tô nhạt từ ngày đó tới ngày đang chọn. */
  tuNgay?: Ngay;
  /** Chữ khi chưa có ngày. */
  trong?: string;
  disabled?: boolean;
  homNay?: Ngay;
}) {
  const id = useId();
  const [mo, datMo] = useState(false);
  const nut = useRef<HTMLButtonElement>(null);
  const moLich = () => { if (!props.disabled) datMo(true); };
  const dong = () => { datMo(false); nut.current?.focus(); };
  return (
    <div className="hh-field">
      {!props.anNhan && <label className="hh-field__label" htmlFor={id} onClick={(e) => { e.preventDefault(); moLich(); }}>{props.nhan}</label>}
      <div className="o-ngay">
        <input id={id} type="date" className="o-ngay__go" aria-label={props.anNhan ? props.nhan : undefined} value={props.giaTri} min={props.min}
               disabled={props.disabled} onChange={(e) => props.onDoi(e.target.value)}
               onKeyDown={(e) => { if (e.key === ' ' || e.key === 'Enter') { e.preventDefault(); moLich(); } }} />
        <button ref={nut} type="button" className="hh-input o-ngay__nut" tabIndex={-1} aria-hidden="true" disabled={props.disabled} onClick={moLich}>
          <span className={'o-ngay__chu' + (laNgay(props.giaTri) ? '' : ' o-ngay__chu--trong')}>
            {laNgay(props.giaTri) ? chuNgayGon(props.giaTri) : props.trong ?? 'Chọn ngày'}
          </span>
          <Icon co={18}>{ICON_LICH}</Icon>
        </button>
      </div>
      {mo && (
        <LichChon tieuDe={props.nhan} giaTri={props.giaTri} min={props.min} tuNgay={props.tuNgay} homNay={props.homNay ?? homNayVN()}
                  onChon={(n) => { props.onDoi(n); dong(); }} onDong={dong} />
      )}
    </div>
  );
}
