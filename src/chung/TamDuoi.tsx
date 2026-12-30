// Tấm trượt từ dưới lên, dùng chung cho hỏi lại trước khi làm, bộ lọc, thêm nhanh (US71 đến US73). Vùng bấm 44 px.
// Chạm nền tối, nút Đóng hay phím Esc thì đóng, không làm gì khác.
import { useEffect, useId, useRef, type ReactNode } from 'react';
import { Icon } from '../man/TabChu';
import './TamDuoi.css';

const ICON_DONG = <><path d="M18 6 6 18" /><path d="m6 6 12 12" /></>;

export function TamDuoi(props: { tieuDe: string; onDong: () => void; children: ReactNode; chan?: ReactNode }) {
  const id = useId();
  const dong = useRef(props.onDong);
  dong.current = props.onDong;
  useEffect(() => {
    const phim = (e: KeyboardEvent) => { if (e.key === 'Escape') dong.current(); };
    window.addEventListener('keydown', phim);
    return () => window.removeEventListener('keydown', phim);
  }, []);
  return (
    <>
      <div className="tam-nen" onClick={props.onDong} aria-hidden="true" />
      <div className="tam" role="dialog" aria-modal="true" aria-labelledby={id}>
        <div className="tam-dau">
          <h2 id={id} className="tam-ten">{props.tieuDe}</h2>
          <button type="button" className="hh-iconbtn" aria-label="Đóng" onClick={props.onDong}><Icon co={20}>{ICON_DONG}</Icon></button>
        </div>
        <div className="tam-than">{props.children}</div>
        {props.chan && <div className="tam-chan">{props.chan}</div>}
      </div>
    </>
  );
}
