-- US67 · Tòa nhà ở trang quản trị (YC13.3, QT6.3, PQ21 vai ADMIN). Chỉ thêm, không sửa migration cũ.
-- Đọc tòa vẫn qua policy toa_nha_doc; ghi chỉ qua fn_quan_tri_* (quản trị viên, fn_doi_quan_tri). Không có lệnh xóa tòa riêng.

-- YC13.3 bước 1, NT3: mọi tòa kèm cờ đặt sẵn và số căn (để chọn gộp ở Q4-02). Số căn đếm cả căn đã ẩn, vì gộp chuyển cả chúng.
create or replace function public.fn_quan_tri_ds_toa() returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
begin
  perform public.fn_doi_quan_tri();
  return coalesce((
    select jsonb_agg(jsonb_build_object('id', t.id, 'ten', t.ten, 'khu_vuc', t.khu_vuc,
                                        'home247_dat_san', t.home247_dat_san,
                                        'so_can', (select count(*) from public.can c where c.toa_nha_id = t.id))
                     order by lower(t.ten))
    from public.toa_nha t), '[]'::jsonb);
end $$;
revoke execute on function public.fn_quan_tri_ds_toa() from public, anon;
grant execute on function public.fn_quan_tri_ds_toa() to authenticated;

-- YC13.3 bước 2, 3, NT1, NT2, YC13-H7: thêm (p_id null, cờ đặt sẵn) hay sửa tên, khu vực (giữ cờ). Tên trùng tòa khác thì báo gộp.
create or replace function public.fn_quan_tri_luu_toa(p_id uuid, p_ten text, p_khu_vuc text) returns uuid
language plpgsql volatile security definer set search_path = ''
as $$
declare
  v_ten text := btrim(coalesce(p_ten, ''));
  v_kv text := nullif(btrim(coalesce(p_khu_vuc, '')), '');
  v_id uuid;
begin
  perform public.fn_doi_quan_tri();
  if char_length(v_ten) not between 1 and 100 then raise exception 'Nhập tên tòa' using errcode = 'P0001'; end if;
  if char_length(coalesce(v_kv, '')) > 100 then raise exception 'Khu vực tối đa 100 ký tự' using errcode = 'P0001'; end if;
  if exists (select 1 from public.toa_nha t where lower(btrim(t.ten)) = lower(v_ten) and t.id is distinct from p_id) then
    raise exception 'Đã có tòa tên này, hãy gộp' using errcode = 'P0001';
  end if;

  begin
    if p_id is null then
      insert into public.toa_nha (ten, khu_vuc, home247_dat_san) values (v_ten, v_kv, true) returning id into v_id;
    else
      update public.toa_nha set ten = v_ten, khu_vuc = v_kv where id = p_id returning id into v_id;
      if v_id is null then raise exception 'Tòa này không còn, tải lại trang' using errcode = 'P0001'; end if;
    end if;
  exception when unique_violation then
    raise exception 'Đã có tòa tên này, hãy gộp' using errcode = 'P0001';
  end;
  return v_id;
end $$;
revoke execute on function public.fn_quan_tri_luu_toa(uuid, text, text) from public, anon;
grant execute on function public.fn_quan_tri_luu_toa(uuid, text, text) to authenticated;

-- YC13.3 bước 4, NT5, YC13-H5: một giao dịch chuyển mọi căn của tòa gộp vào (p_bo) sang tòa giữ lại (p_giu), rồi xóa tòa gộp vào.
create or replace function public.fn_quan_tri_gop_toa(p_bo uuid, p_giu uuid) returns void
language plpgsql volatile security definer set search_path = ''
as $$
begin
  perform public.fn_doi_quan_tri();
  if p_bo is null or p_giu is null or p_bo = p_giu then raise exception 'Chọn tòa khác để gộp' using errcode = 'P0001'; end if;
  -- Khóa hai tòa theo thứ tự id để hai lệnh gộp cùng lúc không kẹt nhau.
  perform 1 from public.toa_nha where id in (p_bo, p_giu) order by id for update;
  if (select count(*) from public.toa_nha where id in (p_bo, p_giu)) <> 2 then
    raise exception 'Tòa này không còn, tải lại trang' using errcode = 'P0001';
  end if;
  update public.can set toa_nha_id = p_giu where toa_nha_id = p_bo;
  delete from public.toa_nha where id = p_bo;
end $$;
revoke execute on function public.fn_quan_tri_gop_toa(uuid, uuid) from public, anon;
grant execute on function public.fn_quan_tri_gop_toa(uuid, uuid) to authenticated;
