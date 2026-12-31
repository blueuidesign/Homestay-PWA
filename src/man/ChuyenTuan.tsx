// Thanh chuyển 7 ngày của sale, dùng chung cho S1 Lịch phòng (YC7.1 bước 6) và S4 Lịch tuần kết quả tìm (YC7.3).
// Hai nút có chữ "Trước", "Sau" như CN2 Lịch tuần của chủ nhà; khung xoay ngang hẹp thì chỉ còn mũi tên.
import { Icon } from './TabChu';

const ICON_TRUOC = <path d="m15 18-6-6 6-6" />;
const ICON_SAU = <path d="m9 18 6-6-6-6" />;

export function ChuyenTuan({ chu, onDoiNgay }: { chu: string; onDoiNgay: (soNgay: number) => void }) {
  return (
    <div className="s1-khoang">
      <button type="button" className="s1-chuyen" aria-label="7 ngày trước" title="7 ngày trước" onClick={() => onDoiNgay(-7)}>
        <Icon co={20}>{ICON_TRUOC}</Icon><span aria-hidden="true">Trước</span>
      </button>
      <span className="s1-khoang-chu">{chu}</span>
      <button type="button" className="s1-chuyen s1-chuyen--sau" aria-label="7 ngày sau" title="7 ngày sau" onClick={() => onDoiNgay(7)}>
        <span aria-hidden="true">Sau</span><Icon co={20}>{ICON_SAU}</Icon>
      </button>
    </div>
  );
}
