// Test unit HV3-NT5 · báo app có bản mới (BG31).
import { act, cleanup, fireEvent, render, screen } from '@testing-library/react';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { coBanMoi, fileChinh } from '../pwa/banMoi';
import { BaoBanMoi, CACH_KIEM_MS } from './BaoBanMoi';

const html = (ma: string) => `<script type="module" crossorigin src="/assets/index-${ma}.js"></script>`;
const tra = (s: string, ok = true) => vi.fn(async () => ({ ok, text: async () => s })) as unknown as typeof fetch;

describe('HV3-NT5 · so bản app', () => {
  it('HV3-NT5 file chạy chính khác thì có bản mới; giống, lỗi mạng, trang lạ hay chạy dev thì không', async () => {
    const cu = fileChinh(html('Cu_1-a'));
    expect(cu).toBe('/assets/index-Cu_1-a.js');
    expect(await coBanMoi(cu, tra(html('Moi2')))).toBe(true);
    expect(await coBanMoi(cu, tra(html('Cu_1-a')))).toBe(false);
    expect(await coBanMoi(cu, tra('<p>bảo trì</p>'))).toBe(false);
    expect(await coBanMoi(cu, tra(html('Moi2'), false))).toBe(false);
    expect(await coBanMoi(cu, (async () => { throw new TypeError('mạng'); }) as typeof fetch)).toBe(false);
    expect(await coBanMoi(null, tra(html('Moi2')))).toBe(false);
  });
});

describe('HV3-NT5 · dải báo', () => {
  beforeEach(() => { vi.useFakeTimers(); });
  afterEach(() => { cleanup(); vi.useRealTimers(); });
  const quayLai = () => act(async () => { document.dispatchEvent(new Event('visibilitychange')); });

  it('HV3-NT5 quay lại từ nền mà có bản mới thì hiện dải; "Cập nhật" tải lại; "Để sau" ẩn tới lần kiểm sau', async () => {
    const kiem = vi.fn(async () => true);
    const taiLai = vi.fn();
    render(<BaoBanMoi kiem={kiem} taiLai={taiLai} />);
    expect(screen.queryByText('App có bản mới')).toBeNull();
    await quayLai();
    expect(screen.getByText('App có bản mới')).toBeInTheDocument();
    expect(taiLai).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole('button', { name: 'Cập nhật' }));
    expect(taiLai).toHaveBeenCalledTimes(1);
    fireEvent.click(screen.getByRole('button', { name: 'Để sau' }));
    expect(screen.queryByText('App có bản mới')).toBeNull();
    await quayLai();
    expect(kiem).toHaveBeenCalledTimes(1); // chưa đủ 5 phút
    vi.advanceTimersByTime(CACH_KIEM_MS);
    await quayLai();
    expect(screen.getByText('App có bản mới')).toBeInTheDocument();
  });

  it('HV3-NT5 app mở liên tục 30 phút thì tự kiểm một lần', async () => {
    const kiem = vi.fn(async () => true);
    render(<BaoBanMoi kiem={kiem} />);
    await act(async () => { await vi.advanceTimersByTimeAsync(30 * 60_000); });
    expect(screen.getByText('App có bản mới')).toBeInTheDocument();
  });
});
