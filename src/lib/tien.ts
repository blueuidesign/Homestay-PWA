// Tiền là số nguyên đồng; cách viết đầy đủ và rút gọn trên màn. QT5.2, glossary.md mục Viết số tiền (QT5-H1 đã trả lời).

/** Số tiền hợp lệ: số nguyên, không phần lẻ, nằm trong giới hạn số nguyên an toàn. QT5.2 */
export function laTienNguyen(x: number): boolean {
  return Number.isSafeInteger(x);
}

/** Viết đầy đủ, ví dụ 1300000 thành "1.300.000đ". QT5.2 */
export function vietTien(soTien: number): string {
  if (!laTienNguyen(soTien)) throw new RangeError(`Tiền phải là số nguyên đồng: ${soTien}`);
  const am = soTien < 0;
  const chu = String(Math.abs(soTien)).replace(/\B(?=(\d{3})+(?!\d))/g, '.');
  return `${am ? '-' : ''}${chu}đ`;
}

/**
 * Viết rút gọn cho ô lịch, ô tháng: "900k", "1,1tr". glossary.md mục Viết số tiền, QT5-H1.
 * Dưới 1.000.000: làm tròn tới nghìn (từ 500đ lên), tròn ra 1.000k thì "1tr".
 * Từ 1.000.000: làm tròn tới chục nghìn, ghi triệu tối đa 2 chữ số sau dấu phẩy, bỏ số 0 thừa.
 */
export function vietTienGon(dong: number): string {
  if (!laTienNguyen(dong) || dong < 0) throw new RangeError(`Tiền phải là số nguyên đồng không âm: ${dong}`);
  if (dong < 1_000_000) {
    const nghin = Math.floor((dong + 500) / 1000);
    if (nghin < 1000) return `${nghin}k`;
    return '1tr';
  }
  const chucNghin = Math.floor((dong + 5000) / 10_000); // số chục nghìn: 1.130.000 là 113
  const nguyen = Math.floor(chucNghin / 100);
  const le = String(chucNghin % 100).padStart(2, '0').replace(/0+$/, '');
  return le ? `${nguyen},${le}tr` : `${nguyen}tr`;
}

/** Khoảng giá một tháng: "800k–1,1tr" (gạch ngang dài); hai đầu viết ra giống nhau thì một số. QT5-H1 */
export function vietKhoangGia(thap: number, cao: number): string {
  const a = vietTienGon(Math.min(thap, cao));
  const b = vietTienGon(Math.max(thap, cao));
  return a === b ? a : `${a}–${b}`;
}

/** YC4.1 bước 1, YC4.4 bước 1: khoảng giá trong một dòng chữ, có khoảng trắng quanh gạch: "500k – 1tr". */
export function vietKhoangGiaDai(thap: number, cao: number): string {
  return vietKhoangGia(thap, cao).replace('–', ' – ');
}

/** YC5.2 bước 7: số trong ô tiền có dấu chấm ngăn nghìn, không có "đ", ví dụ 2200000 thành "2.200.000". QT5.2 */
export function vietSo(soTien: number): string {
  return vietTien(soTien).slice(0, -1);
}

/**
 * YC5.2 bước 7 (ô nhận số nguyên đồng, không nhận số âm, số lẻ): đọc chữ người dùng gõ vào ô tiền.
 * Trả null khi ô trống; undefined khi chữ gõ không nhận (có dấu trừ, dấu phẩy, quá lớn) để ô giữ số cũ.
 * Dấu chấm và khoảng trắng là dấu ngăn nghìn, bỏ qua.
 */
export function docSoTienGo(chu: string): number | null | undefined {
  if (/[-,]/.test(chu)) return undefined;
  const so = chu.replace(/\D/g, '');
  if (!so) return null;
  const n = Number(so);
  return laTienNguyen(n) ? n : undefined;
}

/**
 * YC11.1 bước 5, YC11.1-NT6: số trên đầu cột biểu đồ thống kê, triệu với một số lẻ và dấu chấm: 13400000 thành "13.4tr".
 * glossary.md mục Viết số tiền ("Trên biểu đồ thống kê ghi một số lẻ với dấu chấm"). Làm tròn tới trăm nghìn gần nhất
 * (từ 50.000đ lên); dưới một triệu vẫn ghi triệu ("0.8tr") để các cột cùng một đơn vị.
 */
export function vietTienBieuDo(dong: number): string {
  if (!laTienNguyen(dong) || dong < 0) throw new RangeError(`Tiền phải là số nguyên đồng không âm: ${dong}`);
  const tramNghin = Math.floor((dong + 50_000) / 100_000);
  return `${Math.floor(tramNghin / 10)}.${tramNghin % 10}tr`;
}
