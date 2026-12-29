// YC13.3 · Q4 Mục "Tòa nhà" (danh sách tòa, cờ), Q4-01 thêm hoặc sửa tòa, Q4-02 gộp tòa (bấm "Gộp" hai lần).
// Luật kiểm, quyền và gộp một lệnh chạy ở database (fn_quan_tri_*_toa, QT6.3, PQ21 vai ADMIN). Màn hiện nguyên câu báo (QT5.5).
// Không có lệnh xóa tòa riêng: tòa trùng thì gộp (YC13.3). Trạng thái màn HV1, HV2.
import { useCallback, useEffect, useState } from 'react';
import { KhungXam, NutGhi } from '../chung/dangTai';
import { cauBaoLoi } from '../chung/matKetNoi';
import { useToast } from '../chung/Toast';
import type { DichVuQuanTri, ToaNhaQt } from '../lib/dichVuQuanTri';
import { O } from './khung';

/** YC13.3 bước 1: "Home247 đặt sẵn · Bãi Cháy · 12 căn" hay "Người dùng thêm · 1 căn". */
export function dongPhuToa(t: ToaNhaQt): string {
  return [t.datSan ? 'Home247 đặt sẵn' : 'Người dùng thêm', t.khuVuc, `${t.soCan} căn`].filter(Boolean).join(' · ');
}

type Mo = { loai: 'sua'; toa: ToaNhaQt | null } | { loai: 'gop'; toa: ToaNhaQt };

export function Q4ToaNha(props: { dichVu: DichVuQuanTri; onLoi: (e: unknown) => void }) {
  const { dichVu: dv, onLoi } = props;
  const [ds, datDs] = useState<ToaNhaQt[] | undefined>();
  const [loiTai, datLoiTai] = useState<string | undefined>();
  const [mo, datMo] = useState<Mo | null>(null);

  const tai = useCallback(async () => {
    try { datDs(await dv.dsToa()); datLoiTai(undefined); } catch (e) { onLoi(e); datLoiTai(cauBaoLoi(e)); }
  }, [dv, onLoi]);
  useEffect(() => { void tai(); }, [tai]);
  const xong = () => { datMo(null); void tai(); };

  if (mo?.loai === 'sua') {
    return <Q401Form toa={mo.toa} dichVu={dv} onLoi={onLoi} onXong={xong} onHuy={() => datMo(null)}
                     onGop={mo.toa ? () => datMo({ loai: 'gop', toa: mo.toa! }) : undefined} />;
  }
  if (mo?.loai === 'gop') {
    return <Q402Gop toa={mo.toa} ds={ds ?? []} dichVu={dv} onLoi={onLoi} onXong={xong} onHuy={() => datMo({ loai: 'sua', toa: mo.toa })} />;
  }

  return (
    <section data-man="Q4" className="qt-muc">
      {ds === undefined ? (loiTai
        ? <div className="qt-loi-tai"><p>{loiTai}</p><button type="button" className="hh-btn hh-btn--secondary" onClick={() => void tai()}>Thử lại</button></div>
        : <KhungXam />)
        : ds.length === 0 ? <p className="qt-trong">Chưa có tòa nào.</p>
        : (
          <ul className="qt-ds">
            {ds.map((t) => (
              <li key={t.id}>
                <button type="button" className="qt-dong qt-dong--nut" onClick={() => datMo({ loai: 'sua', toa: t })}>
                  <span className="qt-dong__chu">
                    <span className="qt-dong__ten">{t.ten}</span>
                    <span className="qt-dong__phu">{dongPhuToa(t)}</span>
                  </span>
                </button>
              </li>
            ))}
          </ul>
        )}
      <button type="button" className="hh-btn hh-btn--secondary hh-btn--block" onClick={() => datMo({ loai: 'sua', toa: null })}>
        Thêm tòa
      </button>
    </section>
  );
}

// YC13.3 bước 2, 3: Q4-01. Thêm thì cờ "Home247 đặt sẵn"; sửa giữ cờ (database lo).
function Q401Form(props: {
  toa: ToaNhaQt | null; dichVu: DichVuQuanTri; onLoi: (e: unknown) => void; onXong: () => void; onHuy: () => void; onGop?: () => void;
}) {
  const [ten, datTen] = useState(props.toa?.ten ?? '');
  const [khuVuc, datKhuVuc] = useState(props.toa?.khuVuc ?? '');
  const [loi, datLoi] = useState<string | undefined>();
  const toast = useToast();
  const luu = async () => {
    datLoi(undefined);
    try { await props.dichVu.luuToa({ id: props.toa?.id ?? null, ten, khuVuc }); toast('Đã lưu tòa'); props.onXong(); }
    catch (e) { props.onLoi(e); datLoi(cauBaoLoi(e)); }
  };
  return (
    <section data-man="Q4-01" className="qt-muc">
      <h2 className="qt-muc__tieu-de">{props.toa ? 'Sửa tòa' : 'Thêm tòa'}</h2>
      {props.toa && <p className="qt-trong">{dongPhuToa(props.toa)}</p>}
      <O nhan="Tên tòa" giaTri={ten} onDoi={datTen} viDu="ICON40" />
      <O nhan="Khu vực" giaTri={khuVuc} onDoi={datKhuVuc} viDu="Bãi Cháy" />
      {loi && <p className="cau-loi" role="alert">{loi}</p>}
      <NutGhi chu="Lưu" disabled={!ten.trim()} onGhi={luu} />
      {props.onGop && (
        <button type="button" className="hh-btn hh-btn--secondary hh-btn--block" onClick={props.onGop}>Gộp vào tòa khác</button>
      )}
      <button type="button" className="hh-btn hh-btn--text hh-btn--block" onClick={props.onHuy}>Quay lại</button>
    </section>
  );
}

// YC13.3 bước 4, YC13-H5: Q4-02. Chọn tòa giữ lại, bấm "Gộp" hai lần; tòa đang mở (tòa gộp vào) rời danh sách.
function Q402Gop(props: {
  toa: ToaNhaQt; ds: ToaNhaQt[]; dichVu: DichVuQuanTri; onLoi: (e: unknown) => void; onXong: () => void; onHuy: () => void;
}) {
  const [giu, datGiu] = useState<string | null>(null);
  const [choGop, datChoGop] = useState(false);
  const [dangGop, datDangGop] = useState(false);
  const [loi, datLoi] = useState<string | undefined>();
  const toast = useToast();
  const khac = props.ds.filter((t) => t.id !== props.toa.id);
  const toaGiu = khac.find((t) => t.id === giu);
  const gop = async () => {
    if (!giu) return;
    if (!choGop) { datChoGop(true); return; }
    datLoi(undefined);
    datDangGop(true);
    try { await props.dichVu.gopToa(props.toa.id, giu); toast(`Đã gộp vào ${toaGiu?.ten ?? 'tòa đã chọn'}`); props.onXong(); }
    catch (e) { props.onLoi(e); datLoi(cauBaoLoi(e)); datChoGop(false); }
    finally { datDangGop(false); }
  };
  return (
    <section data-man="Q4-02" className="qt-muc">
      <h2 className="qt-muc__tieu-de">Gộp "{props.toa.ten}" vào tòa khác</h2>
      <fieldset className="qt-chon-toa">
        <legend className="qt-trong">Chọn tòa giữ lại</legend>
        <div className="qt-chon-toa__ds">
        {khac.map((t) => (
          <label key={t.id} className="qt-chon-toa__dong">
            <input type="radio" name="toa-giu" value={t.id} checked={giu === t.id}
                   onChange={() => { datGiu(t.id); datChoGop(false); }} />
            <span className="qt-dong__chu">
              <span className="qt-dong__ten">{t.ten}</span>
              <span className="qt-dong__phu">{dongPhuToa(t)}</span>
            </span>
          </label>
        ))}
        </div>
      </fieldset>
      {toaGiu && (
        <p className="qt-trong" aria-live="polite">
          {props.toa.soCan} căn của "{props.toa.ten}" sẽ chuyển sang {toaGiu.ten}, rồi "{props.toa.ten}" bị xóa khỏi danh sách.
        </p>
      )}
      {loi && <p className="cau-loi" role="alert">{loi}</p>}
      <button type="button" disabled={!giu || dangGop}
              className={'hh-btn hh-btn--block ' + (choGop ? 'hh-btn--primary qt-nut-do' : 'hh-btn--secondary')}
              onClick={() => void gop()}>
        {dangGop ? 'Đang gộp…' : choGop ? 'Bấm lần nữa để gộp' : 'Gộp'}
      </button>
      <button type="button" className="hh-btn hh-btn--text hh-btn--block" onClick={props.onHuy}>Quay lại</button>
    </section>
  );
}
