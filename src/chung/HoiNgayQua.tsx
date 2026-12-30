// Hỏi lại trước khi ghi đặt phòng có ngày nhận đã qua (YC5.3 bước 9a, YC10.4; Tùng 30/12/2026): vẫn ghi bù được,
// chỉ cần người dùng biết mình đang ghi vào ngày quá khứ.
import type { Ngay } from '../lib/ngay';
import { NutGhi } from './dangTai';
import { TamDuoi } from './TamDuoi';

export function HoiNgayQua(props: { ngayNhan: Ngay; onOk: () => Promise<unknown>; onSuaLai: () => void }) {
  return (
    <TamDuoi tieuDe="Ngày nhận đã qua" onDong={props.onSuaLai} chan={(
      <>
        <button type="button" className="hh-btn hh-btn--secondary" onClick={props.onSuaLai}>Sửa lại ngày</button>
        <NutGhi chu="OK, vẫn lưu" lop="hh-btn hh-btn--primary" onGhi={props.onOk} />
      </>
    )}>
      <p className="tam-chu">Bạn đang ghi đặt phòng vào ngày quá khứ: nhận phòng <b>{props.ngayNhan.split('-').reverse().join('/')}</b>. Bạn có chắc không?</p>
    </TamDuoi>
  );
}
