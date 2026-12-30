// Mục "Số khách tối đa" của form căn (YC3.4 bước 29, YC3.5, YC10.3 bước 3; Tùng 30/12/2026): hai ô người lớn, trẻ em,
// tên ô nằm ngay trong ô, không bắt buộc. Có số rồi thì tên ô lùi sang phải ("4 người lớn") để vẫn biết ô nào.
import type { CSSProperties } from 'react';

const S: Record<string, CSSProperties> = {
  nhom: { display: 'flex', flexDirection: 'column', gap: 6 },
  nhan: { fontSize: 14, lineHeight: '20px', fontWeight: 600, color: 'var(--ink-secondary)' },
  hang: { display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 },
  khung: { position: 'relative' },
  duoi: { position: 'absolute', right: 12, top: 0, bottom: 0, display: 'flex', alignItems: 'center', fontSize: 14, color: 'var(--ink-muted)', pointerEvents: 'none' },
  loi: { margin: 0, fontSize: 13, lineHeight: '18px', color: 'var(--danger-text)' },
  phu: { fontSize: 13, lineHeight: '18px', color: 'var(--ink-muted)' },
};

function O(props: { ten: string; giaTri: string; onDoi: (v: string) => void; loi?: string }) {
  const co = props.giaTri.trim() !== '';
  return (
    <div style={S.khung}>
      <input type="text" inputMode="numeric" aria-label={`Số ${props.ten.toLowerCase()}`} placeholder={props.ten} autoComplete="off"
             className={'hh-input' + (props.loi ? ' hh-input--loi' : '')} style={{ width: '100%', paddingRight: co ? 84 : undefined }}
             value={props.giaTri} onChange={(e) => props.onDoi(e.target.value)} aria-invalid={props.loi ? true : undefined} />
      {co && <span style={S.duoi} aria-hidden="true">{props.ten.toLowerCase()}</span>}
    </div>
  );
}

export function OSoKhach(props: {
  nguoiLon: string; onDoiNguoiLon: (v: string) => void;
  treEm: string; onDoiTreEm: (v: string) => void;
  loi: { nguoiLon?: string; treEm?: string };
}) {
  const cau = props.loi.nguoiLon ?? props.loi.treEm;
  return (
    <div style={S.nhom} role="group" aria-labelledby="so-khach-nhan">
      <span id="so-khach-nhan" style={S.nhan}>Số khách tối đa</span>
      <div style={S.hang}>
        <O ten="Người lớn" giaTri={props.nguoiLon} onDoi={props.onDoiNguoiLon} loi={props.loi.nguoiLon} />
        <O ten="Trẻ em" giaTri={props.treEm} onDoi={props.onDoiTreEm} loi={props.loi.treEm} />
      </div>
      {cau ? <p style={S.loi} role="alert">⚠️ {cau}</p> : <span style={S.phu}>Không bắt buộc.</span>}
    </div>
  );
}
