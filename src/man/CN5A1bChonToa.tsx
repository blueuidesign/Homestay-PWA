// CN5-A1b Ô "Tòa nhà" dạng danh sách xổ xuống (YC3.4 bước 29 đến 33, QT6.3, YC3-H5; Tùng 30/12/2026).
// Bấm vào là hiện đủ danh sách, không bắt gõ. Gõ để lọc là tùy ý; không thấy tòa thì thêm mới ngay trong danh sách.
// Lọc trên danh sách đã đọc, không gọi database. Dùng chung cho form Thêm căn, Sửa căn và căn tự nhập (S6-02).
import { useId, useRef, useState, type CSSProperties } from 'react';
import { KhungXam } from '../chung/dangTai';
import { CAU_CHUA_TAI } from '../chung/matKetNoi';
import { CHU_CHON_TOA, dongThemToaMoi, GHI_CHU_CHON_TOA, locToa, xepToa, type DanhSachToa } from '../lib/toaNha';

const S: Record<string, CSSProperties> = {
  nhom: { display: 'flex', flexDirection: 'column', gap: 6 },
  nhan: { fontSize: 14, lineHeight: '20px', fontWeight: 600, color: 'var(--ink-secondary)' },
  nut: { minHeight: 48, width: '100%', display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, padding: '0 12px', border: '1px solid var(--border-input)', borderRadius: 'var(--radius-md, 12px)', background: 'var(--surface)', font: 'inherit', fontSize: 16, color: 'var(--ink)', textAlign: 'left', cursor: 'pointer' },
  hop: { display: 'flex', flexDirection: 'column', border: '1px solid var(--border)', borderRadius: 'var(--radius-md, 12px)', overflow: 'hidden' },
  tim: { padding: 8, borderBottom: '1px solid var(--border)' },
  ds: { listStyle: 'none', margin: 0, padding: 0, maxHeight: 292, overflowY: 'auto' },
  dong: { minHeight: 48, display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, padding: '6px 12px', border: 0, borderBottom: '1px solid var(--border-subtle, var(--border))', background: 'var(--surface)', font: 'inherit', textAlign: 'left', cursor: 'pointer', width: '100%' },
  chu: { display: 'flex', flexDirection: 'column', minWidth: 0 },
  ten: { fontSize: 14, lineHeight: '20px', fontWeight: 600, color: 'var(--ink)' },
  khuVuc: { fontSize: 13, lineHeight: '18px', color: 'var(--ink-muted)' },
  khongThay: { margin: 0, padding: 12, fontSize: 14, color: 'var(--ink-muted)' },
  them: { minHeight: 48, display: 'flex', alignItems: 'center', padding: '6px 12px', border: 0, borderTop: '1px solid var(--border)', background: 'var(--surface)', font: 'inherit', fontSize: 14, fontWeight: 600, color: 'var(--action)', textAlign: 'left', cursor: 'pointer', width: '100%' },
  phu: { fontSize: 13, lineHeight: '18px', color: 'var(--ink-muted)' },
  loi: { margin: 0, fontSize: 13, lineHeight: '18px', color: 'var(--danger-text)' },
};

export function CN5A1bChonToa(props: {
  /** Danh sách tòa đã đọc (YC3.4 bước 29). Chưa có thì khung xám (HV1) hoặc Thử lại (HV2). */
  toa: DanhSachToa | undefined;
  loiTai: boolean;
  onTaiLai: () => void;
  toaNhaId: string | null;
  /** YC3.4 bước 32. null là bỏ chọn. */
  onChon: (id: string | null) => void;
  /** YC3.4 bước 33: thêm tòa mới rồi chọn cho căn. Trả câu lỗi để hiện dưới ô, null khi xong. */
  onThemToa: (ten: string) => Promise<string | null>;
  /** Câu lỗi của ô tòa khi lưu căn. */
  loi?: string;
}) {
  const idNhan = useId();
  const [mo, datMo] = useState(false);
  const [chu, datChu] = useState('');
  const [dangThem, datDangThem] = useState(false);
  const [loiMoi, datLoiMoi] = useState<string | null>(null);
  const oTim = useRef<HTMLInputElement>(null);

  const dong = () => { datMo(false); datChu(''); datLoiMoi(null); };
  const chon = (id: string | null) => { props.onChon(id); dong(); };
  const them = async () => {
    const ten = chu.trim();
    if (!ten) { oTim.current?.focus(); return; } // chưa gõ tên: đưa vào ô gõ
    datDangThem(true);
    datLoiMoi(null);
    try {
      const cau = await props.onThemToa(ten);
      if (cau) datLoiMoi(cau); else dong();
    } finally {
      datDangThem(false);
    }
  };

  const daChon = props.toa?.ds.find((t) => t.id === props.toaNhaId);
  const ds = props.toa ? locToa(xepToa(props.toa.ds, props.toa.daDung), chu) : [];
  return (
    <div style={S.nhom} role="group" aria-labelledby={idNhan}>
      <span id={idNhan} style={S.nhan}>Tòa nhà</span>
      {props.toa ? (
        <button type="button" style={S.nut} aria-expanded={mo} aria-label={`Tòa nhà: ${daChon?.ten ?? CHU_CHON_TOA}`}
                onClick={() => (mo ? dong() : datMo(true))}>
          <span style={daChon ? undefined : { color: 'var(--ink-muted)' }}>{daChon?.ten ?? CHU_CHON_TOA}</span>
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round"
               strokeLinejoin="round" aria-hidden="true" style={mo ? { transform: 'rotate(180deg)' } : undefined}><path d="m6 9 6 6 6-6" /></svg>
        </button>
      ) : props.loiTai ? (
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap' }} role="alert">
          <span style={{ ...S.phu, fontSize: 14 }}>{CAU_CHUA_TAI}</span>
          <button type="button" className="hh-btn hh-btn--text hh-btn--inline" onClick={props.onTaiLai}>Thử lại</button>
        </div>
      ) : (
        <KhungXam soDong={1} />
      )}
      {props.loi && <p style={S.loi} role="alert">⚠️ {props.loi}</p>}
      {mo && props.toa && (
        <>
          <div style={S.hop}>
            <div style={S.tim}>
              <input ref={oTim} type="text" className={'hh-input' + (loiMoi ? ' hh-input--loi' : '')} style={{ width: '100%' }}
                     aria-label="Tên tòa nhà" placeholder="Tìm hoặc gõ tên tòa mới" value={chu} autoComplete="off"
                     onChange={(e) => { datChu(e.target.value); datLoiMoi(null); }} aria-invalid={loiMoi ? true : undefined} />
              {loiMoi && <p style={{ ...S.loi, marginTop: 6 }} role="alert">⚠️ {loiMoi}</p>}
            </div>
            {ds.length > 0 ? (
              <ul style={S.ds} aria-label="Danh sách tòa">
                {daChon && !chu.trim() && (
                  <li><button type="button" style={S.dong} onClick={() => chon(null)}><span style={S.khuVuc}>Bỏ chọn tòa nhà</span></button></li>
                )}
                {ds.map((t) => (
                  <li key={t.id}>
                    <button type="button" style={t.id === props.toaNhaId ? { ...S.dong, background: 'var(--action-tint)' } : S.dong}
                            aria-pressed={t.id === props.toaNhaId} onClick={() => chon(t.id)}>
                      <span style={S.chu}>
                        <span style={S.ten}>{t.ten}</span>
                        {t.khuVuc && <span style={S.khuVuc}>{t.khuVuc}</span>}
                      </span>
                      {t.id === props.toaNhaId && <span aria-hidden="true" style={{ color: 'var(--action)' }}>✓</span>}
                    </button>
                  </li>
                ))}
              </ul>
            ) : <p style={S.khongThay}>Không có tòa nào tên như vậy.</p>}
            <button type="button" style={S.them} disabled={dangThem} onClick={() => void them()}>
              {dangThem ? 'Đang thêm…' : dongThemToaMoi(chu)}
            </button>
          </div>
          <span style={S.phu}>{GHI_CHU_CHON_TOA}</span>
        </>
      )}
    </div>
  );
}
