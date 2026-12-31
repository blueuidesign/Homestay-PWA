// HV3 bước 8, HV3-NT5 (BG31): dải "App có bản mới" ở đầu mọi màn. Kiểm khi quay lại từ nền và mỗi 30 phút khi app đang mở.
// Không tự tải lại: người dùng có thể đang nhập dở. Bấm "Để sau" thì ẩn tới lần kiểm sau.
import { useCallback, useEffect, useRef, useState } from 'react';
import { coBanMoi, fileDangChay } from '../pwa/banMoi';
import { useQuayLaiTuNen } from './nhap';

/** Hai lần kiểm khi quay lại từ nền cách nhau ít nhất 5 phút, để không tốn mạng. */
export const CACH_KIEM_MS = 5 * 60_000;
const DINH_KY_MS = 30 * 60_000;

export function BaoBanMoi(props: { kiem?: () => Promise<boolean>; taiLai?: () => void }) {
  const [co, datCo] = useState(false);
  const lanCuoi = useRef(-Infinity);
  const ham = useRef(props.kiem ?? (() => coBanMoi(fileDangChay())));
  const kiem = useCallback(() => {
    if (document.visibilityState !== 'visible' || Date.now() - lanCuoi.current < CACH_KIEM_MS) return;
    lanCuoi.current = Date.now();
    void ham.current().then((x) => { if (x) datCo(true); });
  }, []);
  useQuayLaiTuNen(kiem);
  useEffect(() => {
    const t = setInterval(kiem, DINH_KY_MS);
    return () => clearInterval(t);
  }, [kiem]);
  if (!co) return null;
  return (
    <div className="ban-moi" role="status">
      <span className="ban-moi__chu">App có bản mới</span>
      <button type="button" className="ban-moi__nut" onClick={() => datCo(false)}>Để sau</button>
      <button type="button" className="ban-moi__nut ban-moi__nut--chinh" onClick={() => (props.taiLai ?? (() => window.location.reload()))()}>Cập nhật</button>
    </div>
  );
}
