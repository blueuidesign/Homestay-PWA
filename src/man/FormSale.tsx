// Hai ô tên, số điện thoại của một sale thêm tay (YC6.2 bước 4, Luật kiểm, YC6-H11, PQ17.CHU). Dùng cho màn CN7-05 và tấm
// "Thêm sale mới" ngay trong form đặt phòng CN4 (YC5.2 bước 5a). Ghi qua fn_them_sale_tay; database là chỗ chặn thật.
import { useId, useState } from 'react';
import { NutGhi } from '../chung/dangTai';
import { cauBaoLoi, LoiNguoiDung } from '../chung/matKetNoi';
import { useToast } from '../chung/Toast';
import { chuanSo, kiemFormSale, oCuaCauSale, type LoiSale } from '../lib/kiemSale';

export function FormSale(props: {
  themSaleTay?: (ten: string, so: string) => Promise<string>;
  goiY: string;
  onDaLuu: (ten: string, so: string) => void;
  lopChan?: string;
}) {
  const [ten, datTen] = useState('');
  const [so, datSo] = useState('');
  const [loi, datLoi] = useState<LoiSale>({});
  const hienToast = useToast();
  const idTen = useId();
  const idSo = useId();

  const luu = async () => {
    const l = kiemFormSale({ ten, so });
    datLoi(l);
    if (l.ten || l.so) return;
    if (!props.themSaleTay) { hienToast(cauBaoLoi(new Error('chưa nối')), 'loi'); return; }
    const tenGon = ten.trim();
    try {
      await props.themSaleTay(tenGon, chuanSo(so));
      props.onDaLuu(tenGon, chuanSo(so));
    } catch (e) {
      const o = e instanceof LoiNguoiDung ? oCuaCauSale(e.message) : null;
      if (o) datLoi({ [o]: e instanceof Error ? e.message : '' });
      else hienToast(cauBaoLoi(e), 'loi');
    }
  };

  return (
    <>
      <div className="hh-field">
        <label className="hh-field__label" htmlFor={idTen}>Tên sale *</label>
        <input id={idTen} type="text" className={'hh-input' + (loi.ten ? ' hh-input--loi' : '')} value={ten} autoComplete="off"
               aria-invalid={loi.ten ? true : undefined} aria-describedby={loi.ten ? idTen + '-loi' : undefined}
               onChange={(e) => datTen(e.target.value)} />
        {loi.ten && <span className="hh-field__loi" id={idTen + '-loi'}>{loi.ten}</span>}
      </div>
      <div className="hh-field">
        <label className="hh-field__label" htmlFor={idSo}>Số điện thoại *</label>
        <input id={idSo} type="text" className={'hh-input' + (loi.so ? ' hh-input--loi' : '')} inputMode="tel" value={so} autoComplete="off"
               aria-invalid={loi.so ? true : undefined} aria-describedby={loi.so ? idSo + '-loi' : undefined}
               onChange={(e) => datSo(e.target.value)} />
        {loi.so && <span className="hh-field__loi" id={idSo + '-loi'}>{loi.so}</span>}
      </div>
      <p className="hh-field__hint">{props.goiY}</p>
      <div className={props.lopChan}>
        <NutGhi chu="Lưu sale" chuDangGhi="Đang lưu…" onGhi={luu} />
      </div>
    </>
  );
}
