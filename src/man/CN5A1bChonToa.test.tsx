// Test unit ô chọn tòa nhà CN5-A1b (YC3.4 bước 29 đến 33, YC3.4-NT1, NT6).
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { useState } from 'react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import type { ToaNha } from '../lib/toaNha';
import { CN5A1bChonToa } from './CN5A1bChonToa';

afterEach(cleanup);

// DLM: 5 tòa Home247 đặt sẵn (supabase/seed/dlm.sql); Green Bay có khu vực Bãi Cháy.
const DLM: ToaNha[] = [
  { id: 't1', ten: 'ICON40', khuVuc: null, home247: true },
  { id: 't2', ten: 'Sapphire', khuVuc: null, home247: true },
  { id: 't3', ten: 'À La Carte', khuVuc: null, home247: true },
  { id: 't4', ten: 'Green Bay', khuVuc: 'Bãi Cháy', home247: true },
  { id: 't5', ten: 'Mường Thanh', khuVuc: null, home247: true },
];

/** Vẽ ô với form cha giữ tòa đang chọn; mo: bấm mở danh sách luôn. */
function ve(p: { themToa?: (t: string) => Promise<string | null>; chon?: string | null; mo?: boolean } = {}) {
  const onChon = vi.fn();
  const onThemToa = vi.fn(p.themToa ?? (async () => null));
  function Khung() {
    const [id, datId] = useState<string | null>(p.chon ?? null);
    return <CN5A1bChonToa toa={{ ds: DLM, daDung: [] }} loiTai={false} onTaiLai={vi.fn()} toaNhaId={id}
                          onChon={(v) => { onChon(v); datId(v); }} onThemToa={onThemToa} />;
  }
  render(<Khung />);
  if (p.mo !== false) fireEvent.click(o());
  return { onChon, onThemToa };
}

const o = () => screen.getByRole('button', { name: /^Tòa nhà: / });
const danhSach = () => screen.getByRole('list', { name: 'Danh sách tòa' });
const tenTrongDs = () => within(danhSach()).getAllByRole('button').map((b) => b.textContent);
const oTen = () => screen.getByLabelText('Tên tòa nhà');

describe('YC3.4 · CN5-A1b ô chọn tòa nhà', () => {
  it('YC3.4-NT6 bấm ô "Tòa nhà" là xổ đủ danh sách, không phải gõ; bấm lại thì đóng', () => {
    ve({ mo: false });
    expect(o()).toHaveTextContent('Chọn tòa nhà');
    expect(screen.queryByRole('list')).toBeNull();
    fireEvent.click(o());
    expect(o()).toHaveAttribute('aria-expanded', 'true');
    expect(tenTrongDs()).toEqual(['À La Carte', 'Green BayBãi Cháy', 'ICON40', 'Mường Thanh', 'Sapphire']);
    expect(oTen()).not.toHaveFocus(); // không bật bàn phím che danh sách
    expect(screen.getByRole('button', { name: '+ Thêm tòa mới' })).toBeInTheDocument();
    expect(screen.getByText('Chọn tòa có sẵn để sale lọc đúng tòa. Không thấy thì thêm tòa mới.')).toBeInTheDocument();
    fireEvent.click(o());
    expect(screen.queryByRole('list')).toBeNull();
  });

  it('YC3.4-NT1 gõ "green" thì danh sách chỉ còn "Green Bay" và có dòng "+ Thêm tòa mới "green""', () => {
    ve();
    fireEvent.change(oTen(), { target: { value: 'green' } });
    expect(tenTrongDs()).toEqual(['Green BayBãi Cháy']);
    expect(screen.getByRole('button', { name: '+ Thêm tòa mới "green"' })).toBeInTheDocument();
  });

  it('YC3.4 bước 31 lọc không phân biệt hoa thường, dấu', () => {
    ve();
    fireEvent.change(oTen(), { target: { value: 'MUONG' } });
    expect(tenTrongDs()).toEqual(['Mường Thanh']);
  });

  it('YC3.4 bước 32 chọn một tòa thì ô ghi tên tòa, danh sách đóng; mở lại bỏ chọn được', () => {
    const { onChon } = ve();
    fireEvent.click(within(danhSach()).getByRole('button', { name: /Green Bay/ }));
    expect(onChon).toHaveBeenCalledWith('t4');
    expect(o()).toHaveTextContent('Green Bay');
    expect(screen.queryByRole('list')).toBeNull();
    fireEvent.click(o());
    fireEvent.click(screen.getByRole('button', { name: 'Bỏ chọn tòa nhà' }));
    expect(onChon).toHaveBeenLastCalledWith(null);
    expect(o()).toHaveTextContent('Chọn tòa nhà');
  });

  it('YC3.4 bước 33 chưa gõ mà bấm "+ Thêm tòa mới" thì đưa vào ô gõ tên; gõ rồi bấm thì thêm với tên đã bỏ khoảng trắng', async () => {
    const { onThemToa } = ve();
    fireEvent.click(screen.getByRole('button', { name: '+ Thêm tòa mới' }));
    expect(oTen()).toHaveFocus();
    expect(onThemToa).not.toHaveBeenCalled();
    fireEvent.change(oTen(), { target: { value: '  Bim Hạ Long ' } });
    expect(screen.getByText('Không có tòa nào tên như vậy.')).toBeInTheDocument();
    fireEvent.click(screen.getByRole('button', { name: '+ Thêm tòa mới "Bim Hạ Long"' }));
    expect(onThemToa).toHaveBeenCalledWith('Bim Hạ Long');
    await waitFor(() => expect(screen.queryByLabelText('Tên tòa nhà')).toBeNull());
  });

  it('YC3.4 bước 33 câu database từ chối tên tòa hiện dưới ô tên tòa, danh sách vẫn mở (QT5.5)', async () => {
    ve({ themToa: async () => 'Tên tòa từ 1 đến 100 ký tự' });
    fireEvent.change(oTen(), { target: { value: 'x' } });
    fireEvent.click(screen.getByRole('button', { name: '+ Thêm tòa mới "x"' }));
    expect(await screen.findByRole('alert')).toHaveTextContent('Tên tòa từ 1 đến 100 ký tự');
    expect(oTen()).toHaveAttribute('aria-invalid', 'true');
  });
});
