// S8 · Đội nhóm của sale (YC14.1, YC14.2, QD30, PQ22.SALE, PQ15.SALE, QD11). Mở từ tab Cá nhân hay từ thông báo của nhóm.
// S8-00 chưa có nhóm, S8-01 tạo và sửa nhóm, S8-02 mời, S8 trưởng nhóm, S8-04 chi tiết thành viên, S8-05 thành viên.
// Số của người khác chỉ hiện khi database trả (chỉ trưởng nhóm). Trạng thái: HV1 khung xám, HV2 Thử lại, HV3 đọc lại, HV8 toast.
import { useCallback, useEffect, useState, type ReactNode } from 'react';
import { CAU_DA_SAO_CHEP, CAU_THIEU_TINH_NANG, guiChu, saoChepChu } from '../chung/chiaSe';
import { KhungXam, NutGhi } from '../chung/dangTai';
import { cauBaoLoi, DaiMatKetNoi, ManChuaTai } from '../chung/matKetNoi';
import { useQuayLaiTuNen } from '../chung/nhap';
import { useToast } from '../chung/Toast';
import { ngayThang } from '../lib/can';
import {
  dongCanNgay, dongSoThanhVien, duongDanLinkNhom, NHAN_NGUON, tinMoiNhom,
  type ChiTietThanhVien, type DichVuNhom, type NguonDeChia, type NhomCuaToi,
} from '../lib/dichVuNhom';
import { vietSoDienThoai } from '../lib/lich';
import { homNay, type Ngay } from '../lib/ngay';
import { vietTien } from '../lib/tien';
import { chuDau, HoiLai, ICON_QUAY_LAI } from './CN704ChiTietSale';
import { Icon, ICON_TOI } from './TabChu';
import './CN1LichThang.css'; // .hh-chip
import './CN8ThongKe.css'; // .hh-stat, .cn8-luoi
import './CN7DanhSachSale.css';
import './S8DoiNhom.css';

const ICON_GOI = <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.8 19.8 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.12 4.18 2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.13.96.36 1.9.7 2.81a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45c.9.34 1.85.57 2.81.7A2 2 0 0 1 22 16.92Z" />;

/** YC14-H3: vì sao căn tự nhập không có trong danh sách chia. */
export const CAU_CHU_DONG_Y = 'Chủ nhà nhận thông báo và phải đồng ý thì cả nhóm mới thấy căn, giá. Chủ nhà tắt được bất cứ lúc nào. Căn tự nhập không chia được.';
export const CAU_HOI_GIAI_TAN = 'Giải tán nhóm? Mọi thành viên không còn thấy căn chung, yêu cầu họ đang chờ ở căn đó chủ nhà không nhận được nữa. Đặt phòng đã chốt vẫn giữ. Không khôi phục được nhóm.';
export const CAU_HOI_ROI = 'Rời nhóm? Bạn không còn thấy căn chung của nhóm, yêu cầu đang chờ ở căn đó bị hủy. Đặt phòng đã chốt vẫn giữ.';
export const CAU_HOI_DOI_LINK_NHOM = 'Đổi link mời? Link cũ không dùng được nữa. Người đã vào nhóm vẫn ở lại.';
export const cauHoiXoa = (ten: string) => `Xóa ${ten} khỏi nhóm? ${ten} không còn thấy căn chung, yêu cầu đang chờ ở căn đó chủ nhà không nhận được nữa. Đặt phòng đã chốt vẫn giữ.`;

const thangCua = (ngay: Ngay): Ngay => `${ngay.slice(0, 7)}-01`;
const soThang = (thang: Ngay) => Number(thang.slice(5, 7));

function Khung(props: { tieuDe: string; onQuayLai: () => void; phai?: ReactNode; chan?: ReactNode; children: ReactNode }) {
  return (
    <div className="man man-chu cn7-phu">
      <DaiMatKetNoi />
      <header className="cn7-dau">
        <button type="button" className="hh-iconbtn man-quay-lai" aria-label="Quay lại" onClick={props.onQuayLai}><Icon co={22}>{ICON_QUAY_LAI}</Icon></button>
        <h1 className="cn7-tieu-de">{props.tieuDe}</h1>
        {props.phai}
      </header>
      <div className="cn7-than">{props.children}</div>
      {props.chan && <div className="s8-chan">{props.chan}</div>}
    </div>
  );
}

function OSo(props: { nhan: string; chu: string; tien?: boolean }) {
  return (
    <section className={'hh-stat hh-stat--sm ' + (props.tien ? 'hh-stat--action' : 'hh-stat--neutral')} aria-label={props.nhan}>
      <div className="hh-stat__label">{props.nhan}</div>
      <div className="hh-stat__value">{props.chu}</div>
    </section>
  );
}

function Goi(props: { so: string | null }) {
  return props.so ? <a className="hh-btn hh-btn--secondary hh-btn--pill cn7-goi" href={`tel:${props.so}`}><Icon>{ICON_GOI}</Icon>Gọi</a> : null;
}

/** S8-00. */
function ChuaCoNhom(props: { onTao: () => void }) {
  return (
    <>
      <section className="cn7-the" aria-label="Bán theo nhóm">
        <div className="cn7-moi-chu">
          <h2 className="cn7-moi-tieu-de">Bán theo nhóm</h2>
          <p className="cn7-moi-cau">Cả nhóm dùng chung nguồn phòng và thấy ai đang chờ chủ nhà trả lời căn nào, không gửi trùng khách.</p>
        </div>
        <button type="button" className="hh-btn hh-btn--primary hh-btn--block" onClick={props.onTao}>+ Tạo nhóm</button>
      </section>
      <section className="cn7-the" aria-label="Được mời vào nhóm?">
        <div className="cn7-moi-chu">
          <h2 className="s8-phu-de">Được mời vào nhóm?</h2>
          <p className="cn7-moi-cau">Mở link trưởng nhóm gửi trong Zalo, nhóm sẽ hiện ở đây.</p>
        </div>
      </section>
    </>
  );
}

/** S8-01 Tạo nhóm; cùng form cho Sửa nhóm (YC14-H5). */
export function S801TaoNhom(props: {
  dv: DichVuNhom; nhom?: NhomCuaToi; onQuayLai: () => void; onXong: () => void; onGiaiTan?: () => void; onDoiLink?: () => void;
}) {
  const { dv, nhom } = props;
  const hienToast = useToast();
  const [ten, datTen] = useState(nhom?.ten ?? '');
  const [nguon, datNguon] = useState<NguonDeChia[] | undefined>(undefined);
  const [chon, datChon] = useState<Set<string>>(new Set());
  const [loi, datLoi] = useState(false);
  const [thieuTen, datThieuTen] = useState(false);
  const tai = useCallback(async () => {
    datLoi(false);
    try {
      const ds = await dv.nguonDeChia();
      datNguon(ds);
      datChon(new Set(ds.filter((n) => n.trangThai !== null).map((n) => n.chuId)));
    } catch { datLoi(true); }
  }, [dv]);
  useEffect(() => { void tai(); }, [tai]);
  const doi = (id: string) => datChon((c) => { const m = new Set(c); if (!m.delete(id)) m.add(id); return m; });
  const luu = async () => {
    // YC14.1-NT2: tên trống thì báo ở ô, không gửi.
    if (!ten.trim()) { datThieuTen(true); return; }
    try {
      await (nhom ? dv.sua(ten.trim(), [...chon]) : dv.tao(ten.trim(), [...chon]));
      hienToast(nhom ? 'Đã lưu nhóm' : 'Đã tạo nhóm');
      props.onXong();
    } catch (e) { hienToast(cauBaoLoi(e), 'loi'); }
  };
  const tieuDe = nhom ? 'Sửa nhóm' : 'Tạo nhóm';
  return (
    <Khung tieuDe={tieuDe} onQuayLai={props.onQuayLai}
           chan={nguon && <NutGhi chu={nhom ? 'Lưu' : 'Tạo nhóm'} onGhi={luu} />}>
      {!nguon ? (loi ? <ManChuaTai onThuLai={() => void tai()} /> : <KhungXam />) : (
        <>
          <section className="cn7-the" aria-label="Tên nhóm">
            <div className="hh-field">
              <label className="hh-field__label" htmlFor="s8-ten">Tên nhóm *</label>
              <input id="s8-ten" className={'hh-input' + (thieuTen ? ' hh-input--loi' : '')} value={ten} maxLength={60} placeholder="Ví dụ: Sale Bãi Cháy"
                     aria-invalid={thieuTen} onChange={(e) => { datTen(e.target.value); datThieuTen(false); }} />
              {thieuTen ? <span className="s8-loi" role="alert">Chưa nhập tên nhóm</span>
                : <span className="hh-field__hint">Thành viên thấy tên này khi nhận link mời.</span>}
            </div>
          </section>
          <section className="cn7-the" aria-label="Nguồn phòng chia sẻ cho nhóm">
            <h2 className="s8-phu-de">Nguồn phòng chia sẻ cho nhóm</h2>
            {nguon.length === 0 ? <p className="cn7-moi-cau">Bạn chưa có chủ nhà nào cho xem lịch. Vẫn tạo nhóm được, thêm nguồn phòng sau.</p> : (
              <div className="s8-chip">
                {nguon.map((n) => {
                  const bat = chon.has(n.chuId);
                  return (
                    <button key={n.chuId} type="button" aria-pressed={bat} className={'hh-chip s8-nguon' + (bat ? ' s8-nguon--bat' : '')} onClick={() => doi(n.chuId)}>
                      {bat ? '✓ ' : ''}{n.tenChu} · {n.soCan} căn
                    </button>
                  );
                })}
              </div>
            )}
            <p className="cn7-phu-chu">{CAU_CHU_DONG_Y}</p>
          </section>
          {props.onDoiLink && <button type="button" className="hh-btn hh-btn--secondary hh-btn--block" onClick={props.onDoiLink}>Đổi link mời</button>}
          {props.onGiaiTan && <button type="button" className="hh-btn hh-btn--text s8-nguy" onClick={props.onGiaiTan}>Giải tán nhóm</button>}
        </>
      )}
    </Khung>
  );
}

/** S8-02 Mời vào nhóm. */
export function S802Moi(props: { dv: DichVuNhom; tenNhom: string; onQuayLai: () => void }) {
  const { dv } = props;
  const hienToast = useToast();
  const [link, datLink] = useState<string | undefined>(undefined);
  const [loi, datLoi] = useState(false);
  const tai = useCallback(async () => {
    datLoi(false);
    try { datLink(duongDanLinkNhom(window.location.origin, await dv.layLink())); } catch { datLoi(true); }
  }, [dv]);
  useEffect(() => { void tai(); }, [tai]);
  const bao = (s: string) => hienToast(s, s === CAU_THIEU_TINH_NANG ? 'loi' : undefined);
  return (
    <Khung tieuDe="Mời vào nhóm" onQuayLai={props.onQuayLai}>
      {!link ? (loi ? <ManChuaTai onThuLai={() => void tai()} /> : <KhungXam />) : (
        <>
          <section className="cn7-the" aria-label="Link mời">
            <p className="cn7-moi-cau">Gửi link này cho sale qua Zalo. Sale mở link và bấm "Vào nhóm" là vào. Link dùng được 21 ngày, cho nhiều người.</p>
            <p className="s8-link">{link}</p>
            <button type="button" className="hh-btn hh-btn--primary hh-btn--block" onClick={() => void guiChu(tinMoiNhom(props.tenNhom, link), bao)}>Chia sẻ</button>
            <button type="button" className="hh-btn hh-btn--secondary hh-btn--block" onClick={() => void saoChepChu(link, CAU_DA_SAO_CHEP, bao)}>Sao chép link</button>
          </section>
          <section className="cn7-the" aria-label="Thành viên sẽ">
            <h2 className="cn7-muc">Thành viên sẽ</h2>
            <ul className="cn7-thay">
              <li className="cn7-thay-co">Tìm được căn, thấy giá chủ nhà trong nguồn phòng chung</li>
              <li className="cn7-thay-co">Thấy ai đang chờ chủ nhà căn nào</li>
              <li className="cn7-thay-khong">Không thấy số đặt phòng, tiền chênh của người khác</li>
            </ul>
          </section>
        </>
      )}
    </Khung>
  );
}

/** S8-04 Chi tiết thành viên, chỉ trưởng nhóm. */
export function S804ThanhVien(props: { dv: DichVuNhom; saleId: string; tenTam: string; thang: Ngay; onQuayLai: () => void; onDaXoa: () => void }) {
  const { dv, saleId, thang } = props;
  const hienToast = useToast();
  const [ct, datCt] = useState<ChiTietThanhVien | undefined>(undefined);
  const [loi, datLoi] = useState(false);
  const [hoi, datHoi] = useState(false);
  const tai = useCallback(async () => {
    datLoi(false);
    try { datCt(await dv.chiTiet(saleId, thang)); } catch { datLoi(true); }
  }, [dv, saleId, thang]);
  useEffect(() => { void tai(); }, [tai]);
  useQuayLaiTuNen(() => { void tai(); });
  const xoa = async () => {
    try {
      await dv.xoaThanhVien(saleId);
      hienToast(`Đã xóa ${ct?.ten ?? props.tenTam} khỏi nhóm`);
      props.onDaXoa();
    } catch (e) { hienToast(cauBaoLoi(e), 'loi'); }
  };
  return (
    <>
      <Khung tieuDe={ct?.ten ?? props.tenTam} onQuayLai={props.onQuayLai}>
        {!ct ? (loi ? <ManChuaTai onThuLai={() => void tai()} /> : <KhungXam />) : (
          <>
            <section className="cn7-the" aria-label={ct.ten}>
              <div className="cn7-nguoi">
                <span className="cn7-tron" aria-hidden="true">{chuDau(ct.ten)}</span>
                <div className="cn7-nguoi-chu">
                  <span className="cn7-ten">{ct.ten}</span>
                  <span className="cn7-phu-chu">{[ct.soDienThoai && vietSoDienThoai(ct.soDienThoai), `vào nhóm ${ngayThang(ct.vaoNgay)}`].filter(Boolean).join(' · ')}</span>
                </div>
                <Goi so={ct.soDienThoai} />
              </div>
            </section>
            <div className="cn8-luoi">
              <OSo nhan={`Đặt phòng tháng ${soThang(thang)}`} chu={String(ct.so)} />
              <OSo nhan="Tiền chênh" chu={vietTien(ct.chenh)} tien />
            </div>
            <section className="cn7-nhom" aria-label="Đang làm">
              <h2 className="cn7-muc">Đang làm</h2>
              {ct.dangLam.length === 0 ? <p className="cn7-phu-chu cn7-cau-them">Chưa có yêu cầu hay đặt phòng sắp tới ở căn chung.</p> : (
                <ul className="cn7-ds">
                  {ct.dangLam.map((d) => (
                    <li key={d.id} className="cn7-dong s8-tinh">
                      <span className="cn7-nguoi-chu">
                        <span className="cn7-ten">{dongCanNgay(d)}</span>
                        <span className="cn7-phu-chu">{d.loai === 'cho' ? 'Đã gửi yêu cầu, chờ chủ nhà' : 'Đã đặt'}</span>
                      </span>
                      <span className={'s8-nhan ' + (d.loai === 'cho' ? 's8-nhan--cho' : 's8-nhan--xong')}>{d.loai === 'cho' ? 'Chờ chủ' : 'Đã chốt'}</span>
                    </li>
                  ))}
                </ul>
              )}
            </section>
            <button type="button" className="hh-btn hh-btn--secondary hh-btn--block s8-nguy" onClick={() => datHoi(true)}>Xóa khỏi nhóm</button>
          </>
        )}
      </Khung>
      {hoi && <HoiLai cau={cauHoiXoa(ct?.ten ?? props.tenTam)} chuLam="Xóa khỏi nhóm" chuDangLam="Đang xóa…" nhan="Xóa khỏi nhóm" onLam={xoa} onKhong={() => datHoi(false)} />}
    </>
  );
}

/** S8 (trưởng nhóm) và S8-05 (thành viên). */
export function NoiDungNhom(props: { n: NhomCuaToi; onMoi?: () => void; onThanhVien?: (id: string, ten: string) => void; onSua?: () => void; onRoi?: () => void }) {
  const { n } = props;
  const thang = soThang(n.thang);
  const canChung = n.nguon.filter((x) => x.trangThai === 'dong_y');
  return (
    <>
      {!n.laTruong && (
        <section className="cn7-the" aria-label="Trưởng nhóm">
          <div className="cn7-nguoi">
            <span className="cn7-tron" aria-hidden="true">{chuDau(n.truong.ten)}</span>
            <div className="cn7-nguoi-chu">
              <span className="cn7-ten">Trưởng nhóm: {n.truong.ten}</span>
              {n.truong.daXoa && <span className="cn7-da-xoa">Đã xoá tài khoản. Nhóm không còn căn chung, bạn có thể rời nhóm.</span>}
              {n.truong.soDienThoai && <span className="cn7-phu-chu">{vietSoDienThoai(n.truong.soDienThoai)}</span>}
            </div>
            <Goi so={n.truong.soDienThoai} />
          </div>
        </section>
      )}
      <div className="cn8-luoi">
        {n.laTruong ? (
          <><OSo nhan={`Đặt phòng nhóm tháng ${thang}`} chu={String(n.nhomSo ?? 0)} /><OSo nhan="Tiền chênh nhóm" chu={vietTien(n.nhomChenh ?? 0)} tien /></>
        ) : (
          <><OSo nhan={`Đặt phòng của bạn tháng ${thang}`} chu={String(n.toiSo)} /><OSo nhan="Tiền chênh của bạn" chu={vietTien(n.toiChenh)} tien /></>
        )}
      </div>
      <p className="cn7-phu-chu cn7-cau-them">Chỉ tính căn chung của nhóm, từ lúc vào nhóm.</p>
      <section className="cn7-nhom" aria-label={`Chờ chủ nhà trả lời · ${n.choChu.length}`}>
        <h2 className="cn7-muc">Chờ chủ nhà trả lời · {n.choChu.length}</h2>
        {n.choChu.length === 0 ? <p className="cn7-phu-chu cn7-cau-them">Chưa có ai đang chờ chủ nhà.</p> : (
          <ul className="cn7-ds">
            {n.choChu.map((d) => (
              <li key={d.id} className="cn7-dong s8-tinh">
                <span className="cn7-tron" aria-hidden="true">{chuDau(d.tenSale)}</span>
                <span className="cn7-nguoi-chu">
                  <span className="cn7-ten">{dongCanNgay(d)}</span>
                  <span className="cn7-phu-chu">{d.laToi ? 'Bạn' : d.tenSale} · chờ chủ nhà trả lời</span>
                </span>
                <span className="s8-nhan s8-nhan--cho">Chờ chủ</span>
              </li>
            ))}
          </ul>
        )}
      </section>
      <section className="cn7-nhom" aria-label={`Thành viên · ${n.thanhVien.length}`}>
        <div className="s8-muc-dong">
          <h2 className="cn7-muc">Thành viên · {n.thanhVien.length}</h2>
          {props.onMoi && <button type="button" className="hh-btn hh-btn--text" onClick={props.onMoi}>+ Mời</button>}
        </div>
        <ul className="cn7-ds">
          {n.thanhVien.map((t) => {
            const trong = (
              <>
                <span className="cn7-tron" aria-hidden="true">{chuDau(t.ten)}</span>
                <span className="cn7-nguoi-chu">
                  <span className="cn7-ten">{t.ten}{t.laToi ? ' (bạn)' : ''}</span>
                  {/* YC14.2-NT4: thành viên không thấy số của ai trong danh sách này. */}
                  {(n.laTruong && dongSoThanhVien(t)) && <span className="cn7-phu-chu">{dongSoThanhVien(t)}</span>}
                </span>
                {t.laTruong && <span className="s8-nhan s8-nhan--xong">Trưởng nhóm</span>}
              </>
            );
            return (
              <li key={t.saleId}>
                {props.onThanhVien && !t.laToi
                  ? <button type="button" className="cn7-dong" onClick={() => props.onThanhVien!(t.saleId, t.ten)}>{trong}<Icon>{ICON_TOI}</Icon></button>
                  : <div className="cn7-dong s8-tinh">{trong}</div>}
              </li>
            );
          })}
        </ul>
      </section>
      <section className="cn7-nhom" aria-label="Nguồn phòng chung">
        <h2 className="cn7-muc">Nguồn phòng chung · {canChung.reduce((a, x) => a + x.soCan, 0)} căn</h2>
        {n.nguon.length === 0 ? <p className="cn7-phu-chu cn7-cau-them">{n.laTruong ? 'Chưa chia nguồn phòng nào. Bấm "Sửa nhóm" để chọn chủ nhà.' : 'Nhóm chưa có căn chung.'}</p> : (
          <ul className="cn7-ds">
            {n.nguon.map((x) => (
              <li key={x.chuId} className="cn7-dong s8-tinh">
                <span className="cn7-nguoi-chu"><span className="cn7-ten">{x.tenChu}</span><span className="cn7-phu-chu">{x.soCan} căn</span></span>
                <span className={'s8-nhan ' + (x.trangThai === 'dong_y' ? 's8-nhan--xong' : x.trangThai === 'cho' ? 's8-nhan--cho' : '')}>{NHAN_NGUON[x.trangThai]}</span>
              </li>
            ))}
          </ul>
        )}
      </section>
      {props.onSua && <button type="button" className="hh-btn hh-btn--secondary hh-btn--block" onClick={props.onSua}>Sửa nhóm</button>}
      {props.onRoi && <button type="button" className="hh-btn hh-btn--secondary hh-btn--block s8-nguy" onClick={props.onRoi}>Rời nhóm</button>}
    </>
  );
}

type Man = { ten: 'nhom' } | { ten: 'tao' } | { ten: 'sua' } | { ten: 'moi' } | { ten: 'thanh-vien'; id: string; tenTam: string };

export function S8DoiNhom(props: { dv?: DichVuNhom; homNay?: Ngay; onQuayLai: () => void }) {
  const { dv } = props;
  const thang = thangCua(props.homNay ?? homNay());
  const hienToast = useToast();
  const [nhom, datNhom] = useState<NhomCuaToi | null | undefined>(undefined);
  const [loi, datLoi] = useState(false);
  const [man, datMan] = useState<Man>({ ten: 'nhom' });
  const [hoi, datHoi] = useState<'roi' | 'giai-tan' | 'doi-link' | null>(null);
  const tai = useCallback(async () => {
    if (!dv) { datLoi(true); return; }
    datLoi(false);
    try { datNhom(await dv.doc(thang)); } catch { datLoi(true); }
  }, [dv, thang]);
  useEffect(() => { void tai(); }, [tai]);
  useQuayLaiTuNen(() => { void tai(); });
  const ve = () => { datMan({ ten: 'nhom' }); void tai(); };
  const lam = (viec: () => Promise<unknown>, xong: string) => async () => {
    try {
      await viec();
      hienToast(xong);
      datHoi(null);
      ve();
    } catch (e) { hienToast(cauBaoLoi(e), 'loi'); }
  };

  const hop = dv && hoi && (
    hoi === 'roi' ? <HoiLai cau={CAU_HOI_ROI} chuLam="Rời nhóm" chuDangLam="Đang rời…" nhan="Rời nhóm" onLam={lam(() => dv.roi(), 'Đã rời nhóm')} onKhong={() => datHoi(null)} />
      : hoi === 'giai-tan' ? <HoiLai cau={CAU_HOI_GIAI_TAN} chuLam="Giải tán" chuDangLam="Đang giải tán…" nhan="Giải tán nhóm" onLam={lam(() => dv.giaiTan(), 'Đã giải tán nhóm')} onKhong={() => datHoi(null)} />
        : <HoiLai cau={CAU_HOI_DOI_LINK_NHOM} chuLam="Đổi link" chuDangLam="Đang đổi…" nhan="Đổi link mời" onLam={lam(() => dv.doiLink(), 'Đã đổi link mời')} onKhong={() => datHoi(null)} />
  );

  if (dv && man.ten === 'tao') return <S801TaoNhom dv={dv} onQuayLai={ve} onXong={() => { datNhom(undefined); void tai(); datMan({ ten: 'moi' }); }} />;
  if (dv && nhom && man.ten === 'sua') {
    return <>
      <S801TaoNhom dv={dv} nhom={nhom} onQuayLai={ve} onXong={ve} onGiaiTan={() => datHoi('giai-tan')} onDoiLink={() => datHoi('doi-link')} />
      {hop}
    </>;
  }
  if (dv && nhom && man.ten === 'moi') return <S802Moi dv={dv} tenNhom={nhom.ten} onQuayLai={ve} />;
  if (dv && nhom && man.ten === 'thanh-vien') return <S804ThanhVien dv={dv} saleId={man.id} tenTam={man.tenTam} thang={thang} onQuayLai={ve} onDaXoa={ve} />;
  return (
    <>
      <Khung tieuDe={nhom?.ten ?? 'Đội nhóm'} onQuayLai={props.onQuayLai}>
        {nhom === undefined ? (loi ? <ManChuaTai onThuLai={() => void tai()} /> : <KhungXam />)
          : nhom === null ? <ChuaCoNhom onTao={() => datMan({ ten: 'tao' })} />
            : nhom.laTruong
              ? <NoiDungNhom n={nhom} onMoi={() => datMan({ ten: 'moi' })} onThanhVien={(id, ten) => datMan({ ten: 'thanh-vien', id, tenTam: ten })} onSua={() => datMan({ ten: 'sua' })} />
              : <NoiDungNhom n={nhom} onRoi={() => datHoi('roi')} />}
      </Khung>
      {hop}
    </>
  );
}
