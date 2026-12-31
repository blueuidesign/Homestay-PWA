// Hàng ba nút lọc "Mã căn", "Trạng thái", "Thêm lọc" trên lịch tuần CN2 (YC2.5 bước 21) và lịch của sale S1 (YC7.1 bước 7a).
// Hai nút đầu xổ danh sách ngay dưới nút; "Thêm lọc" mở tấm từ dưới lên. Chạm là lọc ngay. Tùng 30/12/2026.
import { useEffect, useState } from 'react';
import { TamDuoi } from '../chung/TamDuoi';
import {
  chuNutLoc, dangLoc, LOC_TRONG, mucThemLoc, soThemLoc, type BoLoc, type CanLoc, type MucLoc,
} from '../lib/locLich';
import { Icon } from './TabChu';
import './LocLich.css';

const ICON_XUONG = <path d="m6 9 6 6 6-6" />;
const ICON_LOC = <><path d="M4 6h16" /><path d="M7 12h10" /><path d="M10 18h4" /></>;
type DanhSach = 'can' | 'trangThai' | 'pn' | 'toa' | 'chu';

const doi = (ds: string[], k: string) => (ds.includes(k) ? ds.filter((x) => x !== k) : [...ds, k]);

export function LocLich(props: {
  ds: readonly CanLoc[]; trangThai: readonly MucLoc[]; loc: BoLoc; onDoi: (l: BoLoc) => void;
  /** Số căn đang khớp, ghi ở nút đóng tấm "Thêm lọc". */
  soKhop: number;
}) {
  const { loc } = props;
  const [mo, datMo] = useState<'can' | 'trangThai' | 'them' | null>(null);
  useEffect(() => {
    if (mo !== 'can' && mo !== 'trangThai') return;
    const phim = (e: KeyboardEvent) => { if (e.key === 'Escape') datMo(null); };
    window.addEventListener('keydown', phim);
    return () => window.removeEventListener('keydown', phim);
  }, [mo]);

  const mucCan = props.ds.map((c) => ({ khoa: c.id, chu: c.ten }));
  const them = mucThemLoc(props.ds);
  const bam = (loai: DanhSach, k: string) => props.onDoi({ ...loc, [loai]: doi(loc[loai], k) });

  const nutXo = (loai: 'can' | 'trangThai', ten: string, muc: readonly MucLoc[]) => (
    <button type="button" className={'loc-nut' + (loc[loai].length ? ' loc-nut--on' : '')} aria-expanded={mo === loai}
            aria-label={loc[loai].length ? `${ten}, đang chọn ${loc[loai].length}` : ten} onClick={() => datMo(mo === loai ? null : loai)}>
      <span className="loc-nut-chu">{chuNutLoc(ten, muc, loc[loai])}</span>
      <Icon co={16}>{ICON_XUONG}</Icon>
    </button>
  );
  const danhSach = (loai: 'can' | 'trangThai', ten: string, muc: readonly MucLoc[]) => mo === loai && (
    <>
      <div className="loc-nen" aria-hidden="true" onClick={() => datMo(null)} />
      <div className="loc-xo" role="group" aria-label={ten}>
        <div className="loc-xo-ds">
          {muc.map((m) => {
            const co = loc[loai].includes(m.khoa);
            return (
              <button key={m.khoa} type="button" role="checkbox" aria-checked={co} className="loc-dong" onClick={() => bam(loai, m.khoa)}>
                <span>{m.chu}</span><span className="loc-tich" aria-hidden="true">{co ? '✓' : ''}</span>
              </button>
            );
          })}
        </div>
        {loc[loai].length > 0 && (
          <button type="button" className="loc-dong loc-dong--bo" onClick={() => { props.onDoi({ ...loc, [loai]: [] }); datMo(null); }}>Bỏ chọn</button>
        )}
      </div>
    </>
  );
  const nhom = (loai: 'pn' | 'toa' | 'chu', ten: string, muc: MucLoc[]) => muc.length > 0 && (
    <section className="loc-nhom" role="group" aria-label={ten}>
      <h3 className="loc-nhom-ten">{ten}</h3>
      <div className="loc-chips">
        {muc.map((m) => (
          <button key={m.khoa} type="button" aria-pressed={loc[loai].includes(m.khoa)} onClick={() => bam(loai, m.khoa)}
                  className={'hh-chip loc-chip' + (loc[loai].includes(m.khoa) ? ' loc-chip--on' : '')}>
            {loc[loai].includes(m.khoa) && <span aria-hidden="true">✓</span>}{m.chu}
          </button>
        ))}
      </div>
    </section>
  );
  const coThem = them.pn.length + them.toa.length + them.khach.length + them.chu.length > 0;

  return (
    <div className="loc" role="group" aria-label="Lọc lịch">
      {nutXo('can', 'Mã căn', mucCan)}
      {nutXo('trangThai', 'Trạng thái', props.trangThai)}
      <button type="button" className={'loc-nut' + (soThemLoc(loc) ? ' loc-nut--on' : '')} aria-haspopup="dialog" onClick={() => datMo('them')}>
        {!soThemLoc(loc) && <Icon co={16}>{ICON_LOC}</Icon>}
        <span className="loc-nut-chu">{soThemLoc(loc) ? `Thêm lọc · ${soThemLoc(loc)}` : 'Thêm lọc'}</span>
      </button>
      {danhSach('can', 'Mã căn', mucCan)}
      {danhSach('trangThai', 'Trạng thái', props.trangThai)}
      {mo === 'them' && (
        <TamDuoi tieuDe="Thêm lọc" onDong={() => datMo(null)}
                 chan={<>
                   <button type="button" className="hh-btn hh-btn--secondary" disabled={!soThemLoc(loc)}
                           onClick={() => props.onDoi({ ...loc, pn: [], toa: [], chu: [], khach: null })}>Xóa lọc</button>
                   <button type="button" className="hh-btn hh-btn--primary" onClick={() => datMo(null)}>Xem {props.soKhop} căn</button>
                 </>}>
          {nhom('chu', 'Chủ nhà', them.chu)}
          {nhom('pn', 'Số phòng ngủ', them.pn)}
          {nhom('toa', 'Tòa nhà', them.toa)}
          {them.khach.length > 0 && (
            <section className="loc-nhom" role="group" aria-label="Số khách">
              <h3 className="loc-nhom-ten">Số khách</h3>
              <div className="loc-chips">
                {them.khach.map((n) => (
                  <button key={n} type="button" aria-pressed={loc.khach === n} className={'hh-chip loc-chip' + (loc.khach === n ? ' loc-chip--on' : '')}
                          onClick={() => props.onDoi({ ...loc, khach: loc.khach === n ? null : n })}>
                    {loc.khach === n && <span aria-hidden="true">✓</span>}Từ {n} khách
                  </button>
                ))}
              </div>
            </section>
          )}
          {!coThem && <p className="tam-chu">Các căn chưa ghi số phòng ngủ, tòa nhà hay số khách nên chưa có gì để lọc thêm.</p>}
        </TamDuoi>
      )}
    </div>
  );
}

/** Không căn nào khớp: nói rõ và cho bỏ lọc ngay, không để bảng trống. */
export function KhongCanKhop(props: { loc: BoLoc; onDoi: (l: BoLoc) => void }) {
  if (!dangLoc(props.loc)) return null;
  return (
    <div className="loc-khong" role="status">
      <span>Không có căn nào khớp bộ lọc trong 7 ngày này.</span>
      <button type="button" className="hh-btn hh-btn--text hh-btn--inline" onClick={() => props.onDoi(LOC_TRONG)}>Bỏ lọc</button>
    </div>
  );
}
