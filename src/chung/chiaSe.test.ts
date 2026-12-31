// Test unit HV6 · Trình duyệt thiếu tính năng.
import { afterEach, describe, expect, it, vi } from 'vitest';
import { CAU_DA_SAO_CHEP, CAU_THIEU_TINH_NANG, guiChu } from './chiaSe';

function datNav(v: object) {
  Object.defineProperty(globalThis, 'navigator', { value: v, configurable: true });
}
const gocNav = globalThis.navigator;
afterEach(() => {
  datNav(gocNav);
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
  delete (document as unknown as Record<string, unknown>).execCommand;
});

describe('HV6 · Trình duyệt thiếu tính năng', () => {
  it('HV6-NT2: không có bảng chia sẻ thì sao chép chữ và báo toast', async () => {
    const viet = vi.fn().mockResolvedValue(undefined);
    datNav({ clipboard: { writeText: viet } });
    const toast = vi.fn();
    expect(await guiChu('Căn 1509', toast)).toBe('da-sao-chep');
    expect(viet).toHaveBeenCalledWith('Căn 1509');
    expect(toast).toHaveBeenCalledWith(CAU_DA_SAO_CHEP);
    expect(CAU_DA_SAO_CHEP).toBe('Đã sao chép, dán vào Zalo để gửi');
  });

  it('HV6: có bảng chia sẻ thì dùng nó', async () => {
    const share = vi.fn().mockResolvedValue(undefined);
    datNav({ share });
    expect(await guiChu('x', vi.fn())).toBe('da-chia-se');
    expect(share).toHaveBeenCalled();
  });

  it('HV6: không có cách nào thì báo, không đứng im', async () => {
    datNav({});
    const toast = vi.fn();
    expect(await guiChu('x', toast)).toBe('khong-lam-duoc');
    expect(toast).toHaveBeenCalledWith(CAU_THIEU_TINH_NANG);
  });

  // BG25: trên máy tính trình duyệt nhận lệnh chia sẻ rồi im lặng, người bấm tưởng nút hỏng.
  it('HV6-NT3 BG25: máy tính (chuột) thì sao chép và báo, không gọi bảng chia sẻ của trình duyệt', async () => {
    const share = vi.fn(() => new Promise<void>(() => {}));
    const viet = vi.fn().mockResolvedValue(undefined);
    datNav({ share, clipboard: { writeText: viet } });
    vi.stubGlobal('matchMedia', (q: string) => ({ matches: q === '(hover: hover) and (pointer: fine)' }));
    const toast = vi.fn();
    expect(await guiChu('Lời mời', toast)).toBe('da-sao-chep');
    expect(share).not.toHaveBeenCalled();
    expect(viet).toHaveBeenCalledWith('Lời mời');
    expect(toast).toHaveBeenCalledWith(CAU_DA_SAO_CHEP);
  });

  it('HV6-NT4 BG25: bảng chia sẻ bị hủy ngay lập tức (chưa kịp hiện) thì sao chép và báo', async () => {
    const viet = vi.fn().mockResolvedValue(undefined);
    datNav({ share: () => Promise.reject(new DOMException('x', 'AbortError')), clipboard: { writeText: viet } });
    const toast = vi.fn();
    expect(await guiChu('Lời mời', toast)).toBe('da-sao-chep');
    expect(toast).toHaveBeenCalledWith(CAU_DA_SAO_CHEP);
  });

  it('HV6 BG25: người dùng tự đóng bảng chia sẻ thì không sao chép, không báo', async () => {
    vi.spyOn(Date, 'now').mockReturnValueOnce(1000).mockReturnValueOnce(3000);
    const viet = vi.fn();
    datNav({ share: () => Promise.reject(new DOMException('x', 'AbortError')), clipboard: { writeText: viet } });
    const toast = vi.fn();
    expect(await guiChu('x', toast)).toBe('da-chia-se');
    expect(viet).not.toHaveBeenCalled();
    expect(toast).not.toHaveBeenCalled();
  });

  it('HV6-NT5 BG25: trình duyệt chặn clipboard (như trong Zalo) thì sao chép bằng cách cũ', async () => {
    datNav({ clipboard: { writeText: () => Promise.reject(new DOMException('x', 'NotAllowedError')) } });
    let daChep = '';
    document.execCommand = vi.fn(() => { daChep = (document.activeElement as HTMLTextAreaElement).value; return true; });
    const toast = vi.fn();
    expect(await guiChu('Lời mời', toast)).toBe('da-sao-chep');
    expect(daChep).toBe('Lời mời');
    expect(document.querySelector('textarea')).toBeNull();
    expect(toast).toHaveBeenCalledWith(CAU_DA_SAO_CHEP);
  });
});
