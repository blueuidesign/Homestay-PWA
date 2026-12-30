// CN4 · Thêm đặt phòng (YC5.1): chọn căn, ngày, số đêm, kiểm trùng sớm. PQ7.CHU, QT1.1, QT2.1.
// Trạng thái (YC5 Trạng thái màn): HV1 khung xám tại chỗ khi đọc căn, đặt phòng; HV2 dải mất mạng, vẫn nhập được;
// HV3 nháp trên máy, quay lại từ nền đọc lại đặt phòng và chạy lại dòng kiểm.
// US27 (YC5.2): hàng chip người đặt (CN4NguoiDat), tiền phòng và trạng thái tiền (CN4TienPhong, CN4-01), phần thêm chi
// tiết; nút "Thêm đặt phòng" gọi fn_tao_booking (YC5.3 bước 9), lưu được thì về tab Lịch với toast (bước 10).
// US28 (YC5.3 bước 11 tới 13, QT5.5, QT5.6, HV5): trùng đêm thì dòng kiểm đỏ và đọc lại đặt phòng; lỗi dữ liệu toast đỏ;
// mất mạng hay quá 15 giây thì toast mất mạng, bấm lại gửi cùng mã lần gửi; mất quyền với căn thì câu chung của HV5.
// HV7: hết phiên mà làm mới không được thì giữ nháp, đưa về đăng nhập, đăng nhập xong mở lại đúng form.
// US31 (YC5.6, CN4-02): chế độ sửa cùng bố cục, điền sẵn mọi ô của đặt phòng; người đặt khóa (YC5-H5); dòng kiểm bỏ chính
// đặt phòng đang sửa (QT1.2); đổi căn hay ngày thì tiền điền lại theo bảng giá; nút "Lưu thay đổi" gọi fn_sua_booking,
// gửi kèm thời điểm sửa đã đọc (bước 29). Form sửa không ghi nháp trên máy (nháp là của form thêm).
import { useCallback, useEffect, useMemo, useRef, useState, type CSSProperties } from 'react';
import { KhungXam, NutGhi } from '../chung/dangTai';
import { DaiMatKetNoi, LoiNguoiDung, ManChuaTai } from '../chung/matKetNoi';
import { CAU_KHOI_PHUC, useQuayLaiTuNen } from '../chung/nhap';
import { LoiHetPhien } from '../chung/phien';
import { HoiNgayQua } from '../chung/HoiNgayQua';
import { TamDuoi } from '../chung/TamDuoi';
import { useToast } from '../chung/Toast';
import {
  chipCuaSoDem, chipNguoiDat, chipNguoiDatHienTai, demTrongDauTien, docBanNhapDatPhong, ghiBanNhapDatPhong, kiemNgay, loiTienCoc, loiTienPhong,
  ngayTraTheoSoDem, SO_DEM_TOI_DA, soDemGiua, tenNguoiDatToast, tieuDeSua, tomTatChiTiet, tongGiaDem, trangThaiTienForm,
  xoaBanNhapDatPhong, type ChiTietDatPhong, type ChipDem, type ChipNguoiDat, type GiaDem, type SaleKetNoi, type TrangThaiTienForm,
} from '../lib/datPhong';
import type { DichVuDatPhong } from '../lib/dichVuDatPhong';
import { CAU_MAT_MANG } from '../lib/kiemCan';
import { mauCan, type CanLich, type DatPhongLich } from '../lib/lich';
import { CAU_CHI_GUI_NGAY, CAU_DA_GUI_XIN, CHU_GUI_XIN } from '../lib/doiNgay';
import { homNay as homNayVN, laNgay, type Ngay } from '../lib/ngay';
import { CN4NguoiDat } from './CN4NguoiDat';
import { CN4TienPhong } from './CN4TienPhong';
import { FormSale } from './FormSale';
import { Icon } from './TabChu';
import './CN1LichThang.css';
import './CN4ThemDatPhong.css';

const ICON_DONG = <><path d="M18 6 6 18" /><path d="m6 6 12 12" /></>;
const CHIP_DEM: { gt: ChipDem; chu: string }[] = [
  { gt: 1, chu: '1 đêm' }, { gt: 2, chu: '2 đêm' }, { gt: 3, chu: '3 đêm' }, { gt: 'tuy-chon', chu: 'Tùy chọn' },
];

/** YC5.3 bước 11: câu database trả khi trùng đêm (QD6). */
export const CAU_TRUNG_DEM = 'Căn đã có đặt phòng trong những đêm này';
/** BG7, QT5.6: database báo lần gửi trước (cùng mã) đã lưu với nội dung khác. */
export function laDaLuuTruoc(cau: string): boolean {
  return cau.startsWith('Lần bấm trước đã lưu rồi');
}
/** YC5 Trạng thái màn, HV5: căn bị ẩn hay chủ nhà mất quyền với căn trong lúc nhập. */
/** YC5-H22: sửa đặt phòng có ngày nhận ở tháng trước. */
/** YC5.1-NT11 (BG23, Tùng 30/12/2026). */
export const cauNgayQua = (ngay: Ngay) => `Ngày nhận ${ngay.slice(8, 10)}/${ngay.slice(5, 7)} đã qua. Bạn đang ghi bù đặt phòng cũ.`;
export const CAU_THANG_CU = 'Đặt phòng này thuộc tháng đã qua. Sửa sẽ làm đổi số liệu của tháng đó.';
export const CAU_LOI_QUYEN = 'Có lỗi xảy ra. Bạn thử lại sau ít phút.';
/** YC5.3 bước 13, HV1-H1: quá 15 giây không có trả lời thì coi như mất mạng. */
export const THOI_GIAN_CHO_LUU_MS = 15000;

class LoiHetGio extends Error {}

function choToiDa<T>(p: Promise<T>, ms: number): Promise<T> {
  return new Promise<T>((xong, hong) => {
    const hen = setTimeout(() => hong(new LoiHetGio('quá giờ')), ms);
    p.then((v) => { clearTimeout(hen); xong(v); }, (e) => { clearTimeout(hen); hong(e); });
  });
}

/** YC5.3 bước 13: lỗi không có mã của database (fetch hỏng, mất mạng, quá giờ) là lỗi mạng. */
function laLoiMang(e: unknown): boolean {
  if (e instanceof LoiHetGio || e instanceof TypeError) return true;
  if (typeof navigator !== 'undefined' && navigator.onLine === false) return true;
  const ma = (e as { code?: unknown } | null)?.code;
  return ma === undefined || ma === null || ma === '';
}

function taoMaLanGui(): string {
  try {
    if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') return crypto.randomUUID();
  } catch { /* máy cũ */ }
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (k) => {
    const r = (Math.random() * 16) | 0;
    return (k === 'x' ? r : (r & 0x3) | 0x8).toString(16);
  });
}

/** YC5.1 bước 1a: đặt phòng chưa hủy các căn của chủ nhà. HV1 khung xám, HV2 lỗi thì Thử lại, HV3 đọc lại khi quay lại. */
function useDatPhong(dv: DichVuDatPhong | undefined, canIds: string[]) {
  const [ds, datDs] = useState<DatPhongLich[] | undefined>(undefined);
  const [loi, datLoi] = useState(false);
  const lan = useRef(0);
  const khoa = canIds.join(',');
  const tai = useCallback(async () => {
    if (!khoa) return;
    const so = ++lan.current;
    datLoi(false);
    try {
      if (!dv) throw new TypeError('chưa nối database');
      const d = await dv.layDatPhong(khoa.split(','));
      if (so === lan.current) datDs(d);
    } catch {
      if (so === lan.current) datLoi(true);
    }
  }, [dv, khoa]);
  useEffect(() => { void tai(); }, [tai]);
  useQuayLaiTuNen(() => { void tai(); });
  useEffect(() => {
    const lai = () => { void tai(); };
    window.addEventListener('online', lai);
    return () => window.removeEventListener('online', lai);
  }, [tai]);
  return { ds, loi, tai };
}

export function CN4ThemDatPhong(props: {
  /** Căn có lịch, chưa ẩn của chủ nhà, theo thứ tự ở tab Lịch; undefined khi đang đọc. */
  ds: CanLich[] | undefined;
  dv: DichVuDatPhong | undefined;
  /** YC5.1 bước 1b: căn và ngày nhận khi mở từ dòng căn trống ở chi tiết ngày CN3. */
  canIdBanDau?: string;
  ngayBanDau?: Ngay;
  /** Hôm nay theo giờ Việt Nam; test truyền ngày cố định. */
  homNay?: Ngay;
  onDong: () => void;
  /** YC5.2 bước 5a, YC6.2 bước 4: thêm sale ngay trong form. */
  themSaleTay?: (ten: string, so: string) => Promise<string>;
  /** YC10.1-NT13: sale ghi đặt phòng cho căn của mình thì không có danh sách sale riêng, nên không có "+ Sale mới". */
  khongThemSale?: boolean;
  /** YC5.3 bước 10: lưu được; ManChu về tab Lịch với toast "Đã thêm đặt phòng <người đặt> · <căn>". */
  onDaLuu?: (v: { nguoiDat: string; maCan: string; canId: string; ngayNhan: Ngay }) => void;
  /** HV7 bước 2: làm mới phiên không được; nháp đã ghi, App đưa về đăng nhập rồi quay lại đúng địa chỉ này. */
  onHetPhien?: () => void;
  /** YC5.6 bước 24: đặt phòng đang sửa (CN4-02); không có là form thêm. */
  sua?: ChiTietDatPhong;
}) {
  const hienToast = useToast();
  const homNay = props.homNay ?? homNayVN();
  const sua = props.sua;
  // HV3 bước 3: mở lại form (không kèm căn, ngày từ CN3) có nháp thì điền lại. Mở từ CN3 thì theo căn, ngày đã chọn.
  const [dau] = useState(() => {
    // YC5.6 bước 24: form sửa điền sẵn căn, ngày của đặt phòng; không đọc nháp.
    if (sua) {
      const n = soDemGiua(sua.ngayNhan, sua.ngayTra);
      return { canId: sua.canId, ngayNhan: sua.ngayNhan, ngayTra: sua.ngayTra, tuyChon: chipCuaSoDem(n) === 'tuy-chon', clientId: '', khoiPhuc: false };
    }
    const tuCN3 = !!props.canIdBanDau && !!props.ngayBanDau && laNgay(props.ngayBanDau);
    // HV7 bước 2: mở lại đúng địa chỉ từ CN3 sau khi đăng nhập lại thì nháp cùng căn, cùng ngày nhận vẫn được dùng.
    const docNhap = docBanNhapDatPhong();
    // YC5.1-NT9 (BG22): mở kèm căn đang lọc ở lịch thì nháp của căn khác không được đè lên căn đó.
    const nhap = !tuCN3 ? (!props.canIdBanDau || docNhap?.canId === props.canIdBanDau ? docNhap : null)
      : docNhap && docNhap.canId === props.canIdBanDau && docNhap.ngayNhan === props.ngayBanDau ? docNhap : null;
    if (nhap) return { ...nhap, khoiPhuc: true };
    return {
      canId: props.canIdBanDau ?? '',
      ngayNhan: tuCN3 ? props.ngayBanDau! : '',
      ngayTra: tuCN3 ? ngayTraTheoSoDem(props.ngayBanDau!, 1) : '',
      tuyChon: false, clientId: taoMaLanGui(), khoiPhuc: false,
    };
  });
  const [canId, datCanId] = useState(dau.canId);
  const [ngayNhan, datNgayNhan] = useState<string>(dau.ngayNhan);
  const [ngayTra, datNgayTra] = useState<string>(dau.ngayTra);
  const [tuyChon, datTuyChon] = useState(dau.tuyChon);
  const [moTra, datMoTra] = useState(dau.tuyChon);
  const [clientId, datClientId] = useState(dau.clientId || taoMaLanGui());
  // YC5.3 bước 11: database từ chối vì trùng đêm; dòng kiểm đỏ tới khi đổi căn hay ngày.
  const [loiTrung, datLoiTrung] = useState(false);
  const daSua = useRef(dau.khoiPhuc);
  // YC5.1 bước 2 (Tùng 30/12/2026): ngày người dùng tự chọn (hay chạm ở lịch, hay của nháp, của đơn đang sửa) thì đổi căn không đụng tới.
  const daChonNgay = useRef(!!dau.ngayNhan);

  const canIds = (props.ds ?? []).map((c) => c.id);
  const { ds: datPhong, loi, tai } = useDatPhong(props.dv, canIds);

  // YC5.1 bước 1a: căn chọn sẵn là căn đầu tiên; căn trong nháp hay đường dẫn không còn (đã ẩn) thì cũng về căn đầu.
  const canDau = props.ds?.[0]?.id ?? '';
  const canHopLe = !!props.ds?.some((c) => c.id === canId);
  useEffect(() => { if (props.ds && !canHopLe && canDau) datCanId(canDau); }, [props.ds, canHopLe, canDau]);

  // YC5.1 bước 1a, YC5.1-NT4: ngày nhận điền sẵn là đêm trống đầu tiên của căn từ hôm nay, số đêm 1.
  // Chưa đọc được đặt phòng (HV2) thì điền hôm nay; dòng kiểm báo chưa tải được.
  useEffect(() => {
    if (ngayNhan || !canHopLe || (datPhong === undefined && !loi)) return;
    const nhan = datPhong ? demTrongDauTien(datPhong, canId, homNay) : homNay;
    datNgayNhan(nhan);
    datNgayTra(ngayTraTheoSoDem(nhan, 1));
  }, [ngayNhan, canHopLe, datPhong, loi, canId, homNay]);

  // HV3 bước 1: lưu nháp mỗi lần người dùng sửa.
  useEffect(() => {
    if (sua || !daSua.current || !canId || !laNgay(ngayNhan) || !laNgay(ngayTra)) return;
    ghiBanNhapDatPhong({ canId, ngayNhan, ngayTra, tuyChon, clientId });
  }, [sua, canId, ngayNhan, ngayTra, tuyChon, clientId]);

  const soDem = laNgay(ngayNhan) && laNgay(ngayTra) ? soDemGiua(ngayNhan, ngayTra) : null;
  const chipSang: ChipDem = tuyChon ? 'tuy-chon' : chipCuaSoDem(soDem);

  // YC5.1 bước 2, YC5.1-NT7, NT8: chưa tự chọn ngày thì đổi căn dời ngày nhận về chỗ trống gần nhất của căn mới, giữ số đêm;
  // đã tự chọn thì giữ ngày, dòng kiểm tự chạy lại.
  const chonCan = (id: string) => {
    daSua.current = true;
    datLoiTrung(false);
    datCanId(id);
    if (daChonNgay.current || !datPhong) return;
    const n = soDem && soDem > 0 ? soDem : 1;
    const nhan = demTrongDauTien(datPhong, id, homNay, n);
    datNgayNhan(nhan);
    datNgayTra(ngayTraTheoSoDem(nhan, n));
  };
  // YC5.1 bước 3: chip số đêm đặt ngày trả; "Tùy chọn" mở ô ngày trả.
  const chonDem = (c: ChipDem) => {
    daSua.current = true;
    datLoiTrung(false);
    if (c === 'tuy-chon') { datTuyChon(true); datMoTra(true); return; }
    datTuyChon(false);
    datMoTra(false);
    if (laNgay(ngayNhan)) datNgayTra(ngayTraTheoSoDem(ngayNhan, c));
  };
  // YC5.1 bước 3b: đổi ngày nhận giữ số đêm đang chọn, dời ngày trả theo.
  const doiNhan = (v: string) => {
    daSua.current = true;
    daChonNgay.current = true;
    datLoiTrung(false);
    datNgayNhan(v);
    if (laNgay(v)) datNgayTra(ngayTraTheoSoDem(v, soDem && soDem > 0 ? soDem : 1));
  };
  // YC5.1 bước 3: đổi ngày trả bằng tay thì chip tương ứng tự sáng.
  const doiTra = (v: string) => { daSua.current = true; daChonNgay.current = true; datLoiTrung(false); datTuyChon(false); datNgayTra(v); };
  // HV3 bước 5: bỏ form thì xóa nháp.
  const dong = () => { if (!sua) xoaBanNhapDatPhong(); props.onDong(); };

  // QT1.2, YC5.6 bước 25: dòng kiểm không tính chính đặt phòng đang sửa.
  const datPhongKhac = useMemo(() => (sua && datPhong ? datPhong.filter((b) => b.id !== sua.id) : datPhong), [sua, datPhong]);
  const kiem = canHopLe && datPhongKhac ? kiemNgay(datPhongKhac, canId, ngayNhan, ngayTra) : null;

  // ===== YC5.2 · người đặt =====
  // Bước 5: sale đang kết nối và tên khách lẻ đã nhập, đọc một lần khi mở form. Lỗi thì chỉ còn "+ Sale mới", "Khách lẻ".
  const [nguoi, datNguoi] = useState<{ sale: SaleKetNoi[]; tenKhach: string[] } | undefined>(undefined);
  useEffect(() => {
    if (sua) return; // YC5-H5: form sửa không đổi người đặt.
    const lay = props.dv?.layNguoiDat;
    if (!lay) { datNguoi({ sale: [], tenKhach: [] }); return; }
    let huy = false;
    lay.call(props.dv).then((v) => { if (!huy) datNguoi(v); }, () => { if (!huy) datNguoi({ sale: [], tenKhach: [] }); });
    return () => { huy = true; };
  }, [props.dv, sua]);
  // YC5.6 bước 24, YC5-H5: form sửa chỉ có chip người đặt hiện tại, đã chọn.
  const chipSua = useMemo(() => (sua ? chipNguoiDatHienTai(sua) : null), [sua]);
  const chips = chipSua ? [chipSua]
    : nguoi && chipNguoiDat(nguoi.sale, nguoi.tenKhach).filter((c) => !props.khongThemSale || c.loai !== 'sale-moi');
  // Bước 5: chưa chip nào được chọn.
  const [chon, datChon] = useState<string | null>(chipSua?.khoa ?? null);
  const [tenKhach, datTenKhach] = useState(sua?.saleId ? '' : sua?.tenKhach ?? '');
  const [sdtKhach, datSdtKhach] = useState(sua?.saleId ? '' : sua?.sdtKhach ?? '');
  const chipChon = chips?.find((c) => c.khoa === chon);
  const [moThemSale, datMoThemSale] = useState(false);
  // YC5.2 bước 5a, YC5.2-NT14: sale vừa thêm chưa có tài khoản nên chưa đứng tên đặt phòng được (fn_tao_booking đòi sale đang
  // kết nối). Tên, số của sale ghi ở phần tên khách của chủ nhà để vẫn biết ai đặt; các ô khác của form giữ nguyên.
  const daThemSale = (ten: string, so: string) => {
    datNguoi((n) => ({ sale: n?.sale ?? [], tenKhach: [ten, ...(n?.tenKhach ?? [])] }));
    datChon(`khach:${ten}`);
    datTenKhach(ten);
    datSdtKhach(so);
    datMoThemSale(false);
    hienToast(`Đã thêm ${ten}`);
  };
  const laKhachLe = chipChon?.loai === 'le' || chipChon?.loai === 'khach';
  const chonNguoi = (c: ChipNguoiDat) => {
    if (c.loai === 'sale-moi') { datMoThemSale(true); return; } // YC5.2 bước 5a
    datChon(c.khoa);
    if (c.loai === 'le') datTenKhach(''); // bước 6: khách lẻ không tên
    if (c.loai === 'khach') datTenKhach(c.ten); // bước 6b: ô tên điền sẵn tên đã dùng
  };

  // ===== YC5.2 · tiền phòng (bước 7 tới 7d, QT4.1) =====
  const [giaDem, datGiaDem] = useState<GiaDem[] | undefined>(undefined);
  const [tien, datTien] = useState<number | null>(sua?.tienPhong ?? null);
  // YC5.6 bước 24, 25: mở form sửa thì giữ tiền phòng đã lưu; đổi căn hay ngày thì điền lại theo bảng giá (bước 7c).
  const khoaGiaDau = useRef(sua ? `${sua.canId}|${sua.ngayNhan}|${sua.ngayTra}` : null);
  const demHopLe = canHopLe && soDem !== null && soDem >= 1 && soDem <= SO_DEM_TOI_DA;
  useEffect(() => {
    const lay = props.dv?.layGiaDem;
    if (!demHopLe || !lay) { datGiaDem([]); return; }
    let huy = false;
    datGiaDem(undefined);
    // Bước 7, 7c: điền sẵn tổng giá chủ nhà các đêm; đổi căn hay ngày thì điền lại, bỏ số đã gõ.
    lay.call(props.dv, canId, ngayNhan, ngayTra).then(
      (g) => {
        if (huy) return;
        datGiaDem(g);
        if (khoaGiaDau.current !== `${canId}|${ngayNhan}|${ngayTra}`) datTien(tongGiaDem(g));
        khoaGiaDau.current = null;
      },
      () => { if (!huy) datGiaDem([]); },
    );
    return () => { huy = true; };
  }, [props.dv, demHopLe, canId, ngayNhan, ngayTra]);

  // ===== YC5.2 · trạng thái tiền (bước 8a, 8b; giả định GD19, GD20) =====
  const [trangThai, datTrangThai] = useState<TrangThaiTienForm>(sua ? trangThaiTienForm(sua.trangThaiTien) : 'chua_coc');
  const [coc, datCoc] = useState<number | null>(sua?.trangThaiTien === 'da_coc' ? sua.tienCoc : null);
  const doiTrangThai = (v: TrangThaiTienForm) => { datTrangThai(v); if (v !== 'da_coc_con_thu') datCoc(null); };

  // ===== YC5.2 · thêm chi tiết (bước 8c, YC5.2-NT10, NT11) =====
  const [moChiTiet, datMoChiTiet] = useState(false);
  const [daMoChiTiet, datDaMoChiTiet] = useState(false);
  const [soKhach, datSoKhach] = useState(sua?.soKhach ?? 1);
  const [gio, datGio] = useState({ gioNhan: sua?.gioNhan ?? '14:00', gioTra: sua?.gioTra ?? '12:00' });
  const [ghiChu, datGhiChu] = useState(sua?.ghiChu ?? '');
  useEffect(() => {
    if (sua) return; // YC5.6 bước 24: giờ của đặt phòng đã lưu
    const lay = props.dv?.layGioMacDinh;
    if (!lay) return;
    let huy = false;
    lay.call(props.dv).then((g) => { if (!huy) datGio(g); }, () => { /* giữ 14:00, 12:00 */ });
    return () => { huy = true; };
  }, [props.dv, sua]);
  const doiChiTiet = () => { datMoChiTiet((m) => !m); datDaMoChiTiet(true); };

  // YC5.2-NT3, NT7, NT8, YC5.1 bước 4: chưa đủ thì nút không bấm được.
  const loiTien = giaDem === undefined ? null : loiTienPhong(tien);
  const loiCoc = loiTienCoc(trangThai, coc, tien);
  const coLenh = sua ? !!props.dv?.suaDatPhong : !!props.dv?.taoDatPhong;
  const coTheLuu = coLenh && !loiTrung && kiem?.loai === 'khong-trung' && !!chipChon && chipChon.loai !== 'sale-moi'
    && giaDem !== undefined && !loiTienPhong(tien) && !loiCoc;

  // YC5-H23: đơn của sale còn tài khoản mà đổi ngày thì gửi lời xin, không lưu thẳng.
  const phaiXin = !!sua?.saleId && !sua.saleDaXoa && !!props.dv?.xinDoiNgay && (ngayNhan !== sua.ngayNhan || ngayTra !== sua.ngayTra);

  // YC5.3 bước 9 tới 12: lưu; database từ chối thì ở lại form, toast đỏ là câu database trả về (QT5.5).
  const luu = async () => {
    const tao = props.dv?.taoDatPhong;
    const lenhSua = props.dv?.suaDatPhong;
    if ((sua ? !lenhSua : !tao) || !coTheLuu || !chipChon || tien === null) return;
    const sale = chipChon.loai === 'sale' ? chipChon : null;
    const chung = {
      canId, ngayNhan, ngayTra, tienPhong: tien,
      tenKhach: laKhachLe ? tenKhach.trim() || null : null,
      sdtKhach: laKhachLe ? sdtKhach.trim() || null : null,
      trangThaiTien: trangThai, tienCoc: trangThai === 'da_coc_con_thu' ? coc : null,
      ghiChu: ghiChu.trim() || null,
    };
    try {
      if (sua && phaiXin) {
        await choToiDa(props.dv!.xinDoiNgay!(sua.id, ngayNhan, ngayTra, tien), THOI_GIAN_CHO_LUU_MS);
        hienToast(CAU_DA_GUI_XIN);
        props.onDong();
        return;
      }
      if (sua && lenhSua) {
        // YC5.6 bước 26, 28, 29: gửi kèm thời điểm sửa đã đọc; bấm lại sau mất mạng gửi đúng lệnh cũ.
        const coChiTiet = daMoChiTiet || sua.soKhach !== null;
        await choToiDa(lenhSua.call(props.dv, {
          ...chung, id: sua.id, suaLuc: sua.suaLuc ?? null,
          soKhach: coChiTiet ? soKhach : null, gioNhan: gio.gioNhan, gioTra: gio.gioTra,
        }), THOI_GIAN_CHO_LUU_MS);
      } else if (tao) {
        // YC5.3 bước 13, QT5.6: bấm lại sau mất mạng gửi cùng mã lần gửi (clientId giữ suốt form).
        await choToiDa(tao.call(props.dv, {
          ...chung, clientId, saleId: sale?.id ?? null,
          soKhach: daMoChiTiet ? soKhach : null,
          gioNhan: daMoChiTiet ? gio.gioNhan : null, gioTra: daMoChiTiet ? gio.gioTra : null,
        }), THOI_GIAN_CHO_LUU_MS);
      }
    } catch (e) {
      if (e instanceof LoiHetPhien) {
        // HV7 bước 2, HV7-NT2: giữ nội dung đang nhập (HV3) cùng mã lần gửi, rồi đưa về đăng nhập.
        if (!sua) ghiBanNhapDatPhong({ canId, ngayNhan, ngayTra, tuyChon, clientId });
        props.onHetPhien?.();
        return;
      }
      if (e instanceof LoiNguoiDung && e.message === CAU_TRUNG_DEM) {
        // Bước 11: ở lại form, dòng kiểm đỏ; đọc lại đặt phòng để dòng kiểm ở bước 4 đúng với dữ liệu mới.
        datLoiTrung(true);
        void tai();
      } else if (e instanceof LoiNguoiDung && laDaLuuTruoc(e.message)) {
        // BG7, QT5.6: lần bấm trước đã lưu, nội dung vừa sửa thì chưa. Đọc lại lịch; lần bấm sau là một đặt phòng khác.
        hienToast(e.message, 'loi');
        datClientId(taoMaLanGui());
        void tai();
      } else if (e instanceof LoiNguoiDung) {
        hienToast(e.message, 'loi'); // bước 12, QT5.5: nguyên câu database trả về
      } else if (laLoiMang(e)) {
        hienToast(CAU_MAT_MANG, 'loi'); // bước 13, HV8-NT4
      } else {
        hienToast(CAU_LOI_QUYEN, 'loi'); // YC5 Trạng thái màn, HV5: mất quyền với căn
        void tai();
      }
      return;
    }
    if (!sua) xoaBanNhapDatPhong(); // HV3 bước 5
    props.onDaLuu?.({
      nguoiDat: tenNguoiDatToast({ sale: sale?.chu ?? null, tenKhach: laKhachLe ? tenKhach : null }),
      maCan: props.ds?.find((c) => c.id === canId)?.maCan ?? '', canId, ngayNhan,
    });
  };

  // YC5.3 bước 9a, YC5.3-NT8: ngày nhận đã qua vẫn ghi bù được, nhưng hỏi lại. Form sửa chỉ hỏi khi đổi ngày.
  const [hoiNgayQua, datHoiNgayQua] = useState(false);
  const ngayQua = laNgay(ngayNhan) && ngayNhan < homNay && (!sua || ngayNhan !== sua.ngayNhan);
  const bamLuu = async () => { if (ngayQua) datHoiNgayQua(true); else await luu(); };

  let dongKiem;
  if (loiTrung) dongKiem = <p className="cn4-kiem cn4-kiem--do" role="alert">{CAU_TRUNG_DEM}</p>;
  else if (loi) dongKiem = <ManChuaTai onThuLai={() => void tai()} />;
  else if (!kiem) dongKiem = <KhungXam soDong={1} />;
  else if (kiem.loai === 'khong-trung') dongKiem = <p className="cn4-kiem">{kiem.chu}</p>;
  else if (kiem.loai !== 'chua-du') dongKiem = <p className="cn4-kiem cn4-kiem--do" role="alert">{kiem.chu}</p>;

  return (
    <div className="man cn4">
      <header className="cn4-dau">
        <h1 className="cn4-tieu-de">{sua ? tieuDeSua(sua) : 'Thêm đặt phòng'}</h1>
        <button type="button" className="cn4-dong" aria-label="Đóng" onClick={dong}><Icon co={24}>{ICON_DONG}</Icon></button>
      </header>
      <DaiMatKetNoi />
      <div className="cn4-than">
        {dau.khoiPhuc && <p className="cn4-khoi-phuc" role="status">{CAU_KHOI_PHUC}</p>}
        {sua && sua.ngayNhan.slice(0, 7) < homNay.slice(0, 7) && <p className="cn4-khoi-phuc" role="note">{CAU_THANG_CU}</p>}

        <div className="cn4-muc">
          <span className="cn4-nhan" id="cn4-phong">Phòng</span>
          {props.ds === undefined ? <KhungXam soDong={1} /> : (
            <div className="cn4-chips" role="group" aria-labelledby="cn4-phong">
              {props.ds.map((c, i) => (
                <button key={c.id} type="button" aria-pressed={c.id === canId} style={{ '--mau-can': mauCan(i) } as CSSProperties}
                        className={'hh-chip cn1-chip' + (c.id === canId ? ' hh-chip--on' : '')} onClick={() => chonCan(c.id)}>
                  <span className="hh-chip__dot" aria-hidden="true" />{c.maCan}
                </button>
              ))}
            </div>
          )}
        </div>

        <div className="cn4-muc">
          <span className="cn4-nhan">Ngày ở</span>
          <div className="cn4-dem" role="group" aria-label="Số đêm">
            {CHIP_DEM.map((c) => (
              <button key={c.chu} type="button" role="checkbox" aria-checked={chipSang === c.gt}
                      className={'hh-check' + (chipSang === c.gt ? ' hh-check--on' : '')} onClick={() => chonDem(c.gt)}>
                <span className="hh-check__box" aria-hidden="true" /><span>{c.chu}</span>
              </button>
            ))}
          </div>

          <div className="cn4-ngay">
            <label className="hh-field">
              <span className="hh-field__label">Ngày nhận phòng</span>
              <input type="date" className="hh-input" value={ngayNhan} onChange={(e) => doiNhan(e.target.value)} />
            </label>
            <label className="hh-field">
              <span className="hh-field__label">Ngày trả phòng</span>
              <input type="date" className="hh-input" value={ngayTra} disabled={!moTra}
                     min={laNgay(ngayNhan) ? ngayTraTheoSoDem(ngayNhan, 1) : undefined} onChange={(e) => doiTra(e.target.value)} />
            </label>
          </div>
          {/* YC5.1 bước 4: báo sớm; chặn thật ở database (QD6). */}
          <div className="cn4-dong-kiem">{dongKiem}</div>
          {/* YC5.1-NT11 (BG23): báo ngay khi ngày nhận đã qua; lúc lưu vẫn hỏi lại (YC5.3-NT8). */}
          {ngayQua && <p className="cn4-ngay-qua" role="note">{cauNgayQua(ngayNhan)}</p>}
        </div>

        <CN4NguoiDat chips={chips} chon={chon} onChon={chonNguoi} ten={tenKhach} sdt={sdtKhach}
                     onTen={datTenKhach} onSdt={datSdtKhach} khoa={!!sua} />

        <CN4TienPhong tien={tien} loiTien={loiTien} giaDem={giaDem} onTien={datTien}
                      trangThai={trangThai} onTrangThai={doiTrangThai} coc={coc} loiCoc={loiCoc} onCoc={datCoc} />

        <div className="cn4-chi-tiet">
          <div className="cn4-chi-tiet__dau">
            <button type="button" className="hh-btn hh-btn--text" aria-expanded={moChiTiet} onClick={doiChiTiet}>Thêm chi tiết</button>
            {!moChiTiet && <span className="cn4-tom-tat">{tomTatChiTiet(soKhach, gio.gioNhan, gio.gioTra, ghiChu)}</span>}
          </div>
          {moChiTiet && (
            <>
              <div className="cn4-so-khach" role="group" aria-label="Số khách">
                <span className="cn4-nhan">Số khách</span>
                <button type="button" className="hh-btn hh-btn--secondary" aria-label="Bớt một khách" disabled={soKhach <= 1}
                        onClick={() => datSoKhach((n) => Math.max(1, n - 1))}>−</button>
                <output aria-label="Số khách">{soKhach}</output>
                <button type="button" className="hh-btn hh-btn--secondary" aria-label="Thêm một khách" disabled={soKhach >= 99}
                        onClick={() => datSoKhach((n) => Math.min(99, n + 1))}>+</button>
              </div>
              <div className="cn4-gio">
                <label className="hh-field">
                  <span className="hh-field__label">Giờ nhận</span>
                  <input type="time" className="hh-input" value={gio.gioNhan} onChange={(e) => datGio((g) => ({ ...g, gioNhan: e.target.value }))} />
                </label>
                <label className="hh-field">
                  <span className="hh-field__label">Giờ trả</span>
                  <input type="time" className="hh-input" value={gio.gioTra} onChange={(e) => datGio((g) => ({ ...g, gioTra: e.target.value }))} />
                </label>
              </div>
              <label className="hh-field">
                <span className="hh-field__label">Ghi chú</span>
                <textarea className="hh-input" rows={3} maxLength={500} value={ghiChu} onChange={(e) => datGhiChu(e.target.value)} />
              </label>
            </>
          )}
        </div>
      </div>

      <div className="cn4-thanh-duoi">
        {/* YC5.2-NT3, NT7, NT8, YC5.1 bước 4: chưa chọn người đặt, thiếu tiền phòng, cọc quá tiền, trùng đêm thì không bấm được. */}
        {phaiXin && <p className="cn4-khoi-phuc" role="note">{CAU_CHI_GUI_NGAY}</p>}
        <NutGhi chu={phaiXin ? CHU_GUI_XIN : sua ? 'Lưu thay đổi' : 'Thêm đặt phòng'} disabled={!coTheLuu} onGhi={bamLuu} />
      </div>
      {hoiNgayQua && <HoiNgayQua ngayNhan={ngayNhan} onSuaLai={() => datHoiNgayQua(false)}
                                 onOk={async () => { await luu(); datHoiNgayQua(false); }} />}
      {moThemSale && (
        <TamDuoi tieuDe="Thêm sale mới" onDong={() => datMoThemSale(false)}>
          <FormSale themSaleTay={props.themSaleTay} onDaLuu={daThemSale}
                    goiY="Sale này chưa kết nối nên chưa nhận được thông báo. Đặt phòng ghi tên và số của sale; gửi link mời ở tab Sale để sale xem được lịch." />
        </TamDuoi>
      )}
    </div>
  );
}

/**
 * CN4-02 · Sửa đặt phòng (YC5.6 bước 24, PQ7.CHU): đọc chi tiết qua fn_chi_tiet_dat_phong rồi mở CN4 ở chế độ sửa.
 * HV1 khung xám khi đọc, HV2 chưa đọc được thì Thử lại, HV5 đặt phòng không còn (hay đã hủy) thì về màn trước với toast.
 */
export function CN4SuaDatPhong(props: Omit<Parameters<typeof CN4ThemDatPhong>[0], 'sua' | 'canIdBanDau' | 'ngayBanDau'> & {
  id: string;
  onKhongCon: () => void;
}) {
  const { id, onKhongCon, ...con } = props;
  const hienToast = useToast();
  const [ct, datCt] = useState<ChiTietDatPhong | null | undefined>(undefined);
  const [loi, datLoi] = useState(false);
  const tai = useCallback(async () => {
    const lay = props.dv?.layChiTiet;
    if (!lay) return;
    datLoi(false);
    try {
      datCt(await lay.call(props.dv, id));
    } catch {
      datLoi(true);
    }
  }, [props.dv, id]);
  useEffect(() => { void tai(); }, [tai]);
  useEffect(() => {
    if (ct === null || ct?.daHuy) { hienToast(CAU_KHONG_CON_SUA, 'loi'); onKhongCon(); }
  }, [ct, hienToast, onKhongCon]);

  if (!ct || ct.daHuy) {
    return (
      <div className="man cn4">
        <header className="cn4-dau">
          <h1 className="cn4-tieu-de">Sửa đặt phòng</h1>
          <button type="button" className="cn4-dong" aria-label="Đóng" onClick={props.onDong}><Icon co={24}>{ICON_DONG}</Icon></button>
        </header>
        <DaiMatKetNoi />
        <div className="cn4-than">{loi ? <ManChuaTai onThuLai={() => void tai()} /> : <KhungXam />}</div>
      </div>
    );
  }
  return <CN4ThemDatPhong {...con} sua={ct} />;
}

/** YC5 Trạng thái màn, HV5: mở sửa đặt phòng vừa bị xóa hay hủy ở máy khác. */
export const CAU_KHONG_CON_SUA = 'Đặt phòng này không còn';
