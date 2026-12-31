// Test unit ô chọn ngày dùng chung (BG28; YC5.1 bước 3b, YC7.2 bước 2). Hôm nay cố định 07/10/2026.
import { useState } from 'react';
import { cleanup, fireEvent, render, screen } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { ONgay } from './ONgay';

afterEach(cleanup);

function ve(p: Partial<Parameters<typeof ONgay>[0]> = {}) {
  const onDoi = vi.fn();
  function Khung() {
    const [v, datV] = useState(p.giaTri ?? '2026-10-07');
    return <ONgay nhan="Ngày nhận phòng" homNay="2026-10-07" {...p} giaTri={v} onDoi={(x) => { onDoi(x); datV(x); }} />;
  }
  const { container } = render(<Khung />);
  return { onDoi, nut: container.querySelector<HTMLButtonElement>('.o-ngay__nut')! };
}
const o = (ten: string | RegExp) => screen.getByRole('button', { name: ten });

describe('BG28 · ô chọn ngày của app', () => {
  it('YC5.1 bước 3b BG28 ô ghi ngày kiểu Việt Nam; chạm thì mở lịch tháng, chọn ngày thì đổi ngày và đóng lịch', () => {
    const { onDoi, nut } = ve();
    expect(nut).toHaveTextContent('T4 07/10/2026');
    fireEvent.click(nut);
    expect(screen.getByRole('dialog', { name: 'Ngày nhận phòng' })).toHaveTextContent('Tháng 10/2026');
    expect(o(/hôm nay/)).toHaveAttribute('aria-pressed', 'true');
    fireEvent.click(o('T3 20/10/2026'));
    expect(onDoi).toHaveBeenCalledWith('2026-10-20');
    expect(screen.queryByRole('dialog')).toBeNull();
    expect(nut).toHaveTextContent('T3 20/10/2026');
  });

  it('BG28 chuyển tháng qua năm mới, bấm "Hôm nay" thì về hôm nay', () => {
    const { onDoi, nut } = ve({ giaTri: '2026-12-31' });
    fireEvent.click(nut);
    fireEvent.click(o('Tháng sau'));
    expect(screen.getByRole('dialog')).toHaveTextContent('Tháng 1/2027');
    expect(o('T6 01/01/2027')).toBeEnabled();
    fireEvent.click(o('Tháng trước'));
    expect(o('T5 31/12/2026')).toHaveAttribute('aria-pressed', 'true');
    fireEvent.click(o('Hôm nay'));
    expect(onDoi).toHaveBeenCalledWith('2026-10-07');
  });

  it('YC7-H1 BG28 có ngày sớm nhất thì ngày trước đó và tháng trước không bấm được', () => {
    const { nut } = ve({ giaTri: '', min: '2026-10-07' });
    expect(nut).toHaveTextContent('Chọn ngày');
    fireEvent.click(nut);
    expect(o('T3 06/10/2026')).toBeDisabled();
    expect(o(/07\/10\/2026/)).toBeEnabled();
    expect(o('Tháng trước')).toBeDisabled();
  });

  it('BG28 Esc đóng lịch, không đổi ngày và không đóng tấm nằm dưới; ô khóa thì không mở', () => {
    const tamDuoi = vi.fn();
    window.addEventListener('keydown', tamDuoi);
    const { onDoi, nut } = ve();
    fireEvent.click(nut);
    fireEvent.keyDown(document.body, { key: 'Escape' });
    window.removeEventListener('keydown', tamDuoi);
    expect(screen.queryByRole('dialog')).toBeNull();
    expect(onDoi).not.toHaveBeenCalled();
    expect(tamDuoi).not.toHaveBeenCalled();
    cleanup();
    const khoa = ve({ disabled: true });
    fireEvent.click(khoa.nut);
    fireEvent.click(screen.getByText('Ngày nhận phòng'));
    expect(screen.queryByRole('dialog')).toBeNull();
  });
});
