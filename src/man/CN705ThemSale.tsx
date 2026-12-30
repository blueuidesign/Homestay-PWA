// CN7-05 · Thêm sale thủ công (YC6.2 bước 4, Luật kiểm, YC6-H11, PQ17.CHU). Hai ô và lệnh ghi ở FormSale.
// Trạng thái: HV1 nút ghi khóa khi đang lưu, HV2 mất mạng thì toast và giữ chữ đã gõ, QT5.5 câu database hiện dưới ô.
import { DaiMatKetNoi } from '../chung/matKetNoi';
import { FormSale } from './FormSale';
import { Icon } from './TabChu';
import './CN7DanhSachSale.css';

const ICON_QUAY_LAI = <path d="m15 18-6-6 6-6" />;

export function CN705ThemSale(props: {
  themSaleTay?: (ten: string, so: string) => Promise<string>;
  onQuayLai: () => void;
  /** YC6.2 bước 4: lưu xong thì về CN7, dòng mới ở nhóm "Chưa kết nối". */
  onDaLuu: (ten: string) => void;
}) {
  return (
    <div className="man cn7-phu">
      <DaiMatKetNoi />
      <header className="cn7-dau">
        <button type="button" className="hh-iconbtn man-quay-lai" aria-label="Quay lại" onClick={props.onQuayLai}><Icon co={22}>{ICON_QUAY_LAI}</Icon></button>
        <h1 className="cn7-tieu-de">Thêm sale</h1>
      </header>
      <div className="cn7-than cn7-than--form">
        <FormSale themSaleTay={props.themSaleTay} onDaLuu={(ten) => props.onDaLuu(ten)} lopChan="man-chan"
                  goiY="Sale nằm ở nhóm Chưa kết nối cho tới khi mở link mời. Bạn vẫn gửi lịch cho sale qua số điện thoại này được." />
      </div>
    </div>
  );
}
