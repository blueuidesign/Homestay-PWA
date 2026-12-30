// Các màn sale mở cho căn của chính mình (YC10.1 bước 7, 7a, 11; QD5: sale có căn riêng thì có mọi quyền của chủ với căn đó).
// Dùng lại màn của chủ nhà: CN5-A1 thêm căn (YC3.2), CN5-02 sửa căn (YC3.5, YC3.6), CN6 giá (YC4), CN4 đặt phòng (YC5.1 đến 5.3),
// CN3-02 chi tiết đặt phòng (YC5.5), CN4-02 sửa đặt phòng (YC5.6), xóa (YC5.7). Quyền do database tự kiểm theo người giữ căn.
// Tùng 30/12/2026: "liệt kê xem còn chức năng nào còn "sẽ có ở bản sau" thì code luôn đi".
import { useCallback, useEffect, useState } from 'react';
import { useToast } from '../chung/Toast';
import { tenCanGiuaCau } from '../lib/can';
import { CAU_DA_LUU_SUA } from '../lib/datPhong';
import type { DichVuCan } from '../lib/dichVuCan';
import { CN302ChiTietDatPhong } from './CN302ChiTietDatPhong';
import { CN4SuaDatPhong, CN4ThemDatPhong } from './CN4ThemDatPhong';
import { CN502SuaCan } from './CN502SuaCan';
import { CN5A1ThemCan } from './CN5A1ThemCan';
import { CN6GiaCan } from './CN6GiaCan';

export type Viec =
  | { viec: 'them' }
  | { viec: 'thong-tin' | 'gia' | 'dat-phong'; canId: string; ten: string }
  | { viec: 'xem-dat-phong' | 'sua-dat-phong'; canId: string; ten: string; id: string };

export function ViecCanCuaToi(props: {
  viec: Viec; dv: DichVuCan; onDoi: (v: Viec) => void;
  /** Đóng: về màn đang mở phía dưới (S6-07 hay tab Căn), màn đó đọc lại. */
  onDong: () => void;
  /** Căn không còn (vừa xóa): về tab Căn. */
  onVeTabCan: () => void;
  onVeLich: () => void;
}) {
  const { viec: v, dv, onDong } = props;
  const hienToast = useToast();
  // Danh sách căn của sale: hàng chip ở form đặt phòng, căn đích khi sao chép giá.
  const [ds, datDs] = useState<{ id: string; maCan: string }[] | undefined>(undefined);
  const tai = useCallback(() => dv.layCanCuaToi().then((d) => datDs(d.map((c) => ({ id: c.id, maCan: c.maCan }))), () => undefined), [dv]);
  useEffect(() => { void tai(); }, [tai]);
  const layToa = dv.layToa ? () => dv.layToa!() : undefined;
  const themToa = dv.themToa ? (ten: string) => dv.themToa!(ten) : undefined;

  if (v.viec === 'them') {
    return (
      <CN5A1ThemCan taoCan={dv.taoCan ? (c) => dv.taoCan!(c) : undefined} taiAnh={dv.taiAnh} layToa={layToa} themToa={themToa}
                    onQuayLai={onDong} onXong={(ma) => { hienToast(`Đã thêm phòng ${ma}`); props.onVeTabCan(); }} />
    );
  }
  const maCan = ds?.find((c) => c.id === v.canId)?.maCan ?? null;
  // Căn đang xem đứng đầu hàng chip của form.
  const dsForm = ds && [...ds].sort((a, b) => Number(b.id === v.canId) - Number(a.id === v.canId));
  switch (v.viec) {
    case 'thong-tin':
      return (
        <CN502SuaCan key={v.canId} canId={v.canId} tieuDeTam={v.ten}
                     layCan={dv.layCan ? (id) => dv.layCan!(id) : undefined} suaCan={dv.suaCan ? (id, s) => dv.suaCan!(id, s) : undefined}
                     taiAnh={dv.taiAnh} layToa={layToa} themToa={themToa}
                     onQuayLai={onDong} onChonGia={() => props.onDoi({ ...v, viec: 'gia' })} onVeLich={props.onVeLich}
                     onDaLuu={(ma) => { hienToast(`Đã lưu ${tenCanGiuaCau(ma)}`); onDong(); }}
                     xoaCan={dv.xoaCan ? (id) => dv.xoaCan!(id) : undefined} onDaXoa={props.onVeTabCan} />
      );
    case 'gia':
      return (
        <CN6GiaCan key={v.canId} canId={v.canId} maCan={maCan} dv={dv.gia} dsCan={ds}
                   onQuayLai={onDong} onThongTin={() => props.onDoi({ ...v, viec: 'thong-tin' })} />
      );
    case 'dat-phong':
      return (
        <CN4ThemDatPhong key={v.canId} ds={dsForm} dv={dv.datPhong} canIdBanDau={v.canId} khongThemSale onDong={onDong}
                         onDaLuu={(b) => { hienToast(`Đã thêm đặt phòng ${b.nguoiDat} · ${b.maCan}`); onDong(); }} />
      );
    case 'xem-dat-phong':
      return (
        <CN302ChiTietDatPhong key={v.id} id={v.id} dv={dv.datPhong} onQuayLai={onDong} onKhongCon={onDong} onDaXoa={onDong}
                              onSua={() => props.onDoi({ ...v, viec: 'sua-dat-phong' })} />
      );
    case 'sua-dat-phong': {
      const ve = () => props.onDoi({ ...v, viec: 'xem-dat-phong' });
      return (
        <CN4SuaDatPhong key={v.id} id={v.id} ds={dsForm} dv={dv.datPhong} onDong={ve} onKhongCon={onDong}
                        onDaLuu={() => { hienToast(CAU_DA_LUU_SUA); ve(); }} />
      );
    }
  }
}
