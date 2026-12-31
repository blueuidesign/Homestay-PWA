// Hai ô "Ngày nhận", "Ngày trả" cạnh nhau (BG30): Chi tiết căn S3 (YC7.4 bước 3a) và Gửi cho khách S5 (YC8.1 bước 2a).
// Đổi ngày nhận thì giữ số đêm; không trước hôm nay (YC7-H1); quá 31 đêm thì báo và giữ ngày cũ.
import { CAU_TOI_DA_DEM, doiNgayNhan, doiNgayTra, TOI_DA_DEM, type KhoangO } from '../lib/chiTietCanSale';
import { congNgay, soDem, type Ngay } from '../lib/ngay';
import { ONgay } from './ONgay';
import { useToast } from './Toast';

export function HaiNgay(props: { khoang: KhoangO; homNay: Ngay; onDoi: (k: KhoangO) => void }) {
  const { khoang, homNay } = props;
  const hienToast = useToast();
  const doi = (k: KhoangO) => {
    if (soDem(k.tu, k.den) > TOI_DA_DEM) hienToast(CAU_TOI_DA_DEM, 'loi');
    else props.onDoi(k);
  };
  return (
    <div className="hai-ngay">
      <ONgay nhan="Ngày nhận" giaTri={khoang.tu} min={homNay} homNay={homNay} onDoi={(n) => doi(doiNgayNhan(khoang, n, homNay))} />
      <ONgay nhan="Ngày trả" giaTri={khoang.den} min={congNgay(khoang.tu, 1)} tuNgay={khoang.tu} homNay={homNay}
             onDoi={(n) => doi(doiNgayTra(khoang, n))} />
    </div>
  );
}
