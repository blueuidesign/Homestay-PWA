// HV3 bước 8 (BG31): app đang mở lâu không tự biết đã có bản mới. So tên file chạy chính (có mã băm) của trang đang mở với
// trang mới nhất trên máy chủ. Chỉ đọc trang "/" của chính app, không gửi gì. Không đọc được thì coi như chưa có bản mới.
const FILE_CHINH = /\/assets\/index-[\w-]+\.js/;

/** Tên file chạy chính trong một đoạn HTML; null khi chạy dev hay trang không phải của app. */
export const fileChinh = (html: string): string | null => FILE_CHINH.exec(html)?.[0] ?? null;

export const fileDangChay = (doc: Document = document): string | null =>
  Array.from(doc.querySelectorAll('script[src]')).map((s) => fileChinh(s.getAttribute('src') ?? '')).find((f) => f) ?? null;

export async function coBanMoi(dangChay: string | null, tai: typeof fetch = fetch): Promise<boolean> {
  if (!dangChay) return false;
  try {
    const res = await tai('/', { cache: 'no-store' });
    if (!res.ok) return false;
    const moi = fileChinh(await res.text());
    return moi !== null && moi !== dangChay;
  } catch {
    return false;
  }
}
