-- MG'S: tahap 3 (ERD v2 bagian 21; SRS 8.6, 8.4 butir 10-14, FR-PAY-002..004, FR-PAY-007,
--        BR-TEN-CAN-01..04, butir 13 dan 38 dan 42). Hanya menambah fungsi, tidak mengubah tabel atau data.
-- Prasyarat: 20261229180000.
-- Asumsi yang perlu dicatat: registration_status menjadi confirmed saat pembayaran pertama diverifikasi (SRS 8.6 harfiah).

-- 1. record_payment: admin mencatat pembayaran dan bukti (permission payment.record).
create or replace function public.record_payment(
  p_registration_id uuid,
  p_amount numeric,
  p_method public.payment_method,
  p_proof_path text default null
) returns uuid
language plpgsql security definer set search_path = public, pg_temp
as $$
declare
  v_status text;
  v_fee    numeric(14, 2);
  v_id     uuid;
begin
  if not has_permission('payment.record') then
    raise exception 'tidak berwenang' using errcode = 'insufficient_privilege';
  end if;
  if p_amount is null or p_amount <= 0 then
    raise exception 'nominal pembayaran harus lebih dari nol' using errcode = 'check_violation';
  end if;

  select r.registration_status, r.agreed_fee_amount into v_status, v_fee
    from public.event_registrations r
   where r.id = p_registration_id
   for update;
  if not found then
    raise exception 'pendaftaran tidak ditemukan' using errcode = 'no_data_found';
  end if;
  if v_status not in ('awaiting_payment', 'confirmed') then
    raise exception 'pembayaran hanya dapat dicatat untuk registrasi aktif' using errcode = 'check_violation';
  end if;
  if v_fee is null then
    raise exception 'nominal kesepakatan belum dicatat' using errcode = 'check_violation';
  end if;

  insert into public.payments (registration_id, amount, payment_method, payment_status, payment_proof_path)
  values (p_registration_id, p_amount, p_method, 'pending', p_proof_path)
  returning id into v_id;

  update public.payments set payment_status = 'submitted' where id = v_id;
  return v_id;
end
$$;

-- 2. verify_payment: verifikasi pembayaran; mengonfirmasi registrasi dan mengunci stand (SRS 13, butir 13).
create or replace function public.verify_payment(p_payment_id uuid) returns void
language plpgsql security definer set search_path = public, pg_temp
as $$
declare
  v_reg_id     uuid;
  v_pay_status text;
  v_reg_status text;
  v_fee        numeric(14, 2);
  v_stand      uuid;
begin
  if not has_permission('payment.verify') then
    raise exception 'tidak berwenang' using errcode = 'insufficient_privilege';
  end if;

  select p.registration_id, p.payment_status into v_reg_id, v_pay_status
    from public.payments p
   where p.id = p_payment_id
   for update;
  if not found then
    raise exception 'pembayaran tidak ditemukan' using errcode = 'no_data_found';
  end if;
  if v_pay_status <> 'submitted' then
    raise exception 'pembayaran hanya dapat diverifikasi dari status submitted' using errcode = 'check_violation';
  end if;

  select r.registration_status, r.agreed_fee_amount, r.stand_id
    into v_reg_status, v_fee, v_stand
    from public.event_registrations r
   where r.id = v_reg_id
   for update;
  if v_reg_status not in ('awaiting_payment', 'confirmed') then
    raise exception 'registrasi tidak aktif' using errcode = 'check_violation';
  end if;
  if v_fee is null then
    raise exception 'nominal kesepakatan belum dicatat' using errcode = 'check_violation';
  end if;

  update public.payments
     set payment_status = 'verified', verified_by = auth.uid(), verified_at = now(), rejection_reason = null
   where id = p_payment_id;

  update public.event_registrations
     set registration_status = 'confirmed',
         stand_allocation_status = case when v_stand is null then null else 'allocated' end
   where id = v_reg_id;
end
$$;

-- 3. reject_payment: menolak pembayaran dengan alasan wajib (FR-PAY-004).
create or replace function public.reject_payment(p_payment_id uuid, p_reason text) returns void
language plpgsql security definer set search_path = public, pg_temp
as $$
begin
  if not has_permission('payment.reject') then
    raise exception 'tidak berwenang' using errcode = 'insufficient_privilege';
  end if;
  if btrim(coalesce(p_reason, '')) = '' then
    raise exception 'alasan penolakan wajib diisi' using errcode = 'check_violation';
  end if;

  update public.payments
     set payment_status = 'rejected', rejection_reason = p_reason
   where id = p_payment_id and payment_status = 'submitted';
  if not found then
    raise exception 'pembayaran hanya dapat ditolak dari status submitted' using errcode = 'check_violation';
  end if;
end
$$;

-- 4. cancel_registration: pembatalan oleh tenant. Jendela dari selisih hari WIB ke loading.
--    H-7 dan lebih awal: tenant_over_7d, tanpa pengganti (butir 42). H-6 sampai H-1: tenant_1_to_6d, wajib pengganti.
--    H-0 dan setelahnya ditolak.
create or replace function public.cancel_registration(p_registration_id uuid, p_reason text) returns text
language plpgsql security definer set search_path = public, pg_temp
as $$
declare
  v_reg_status text;
  v_stand      uuid;
  v_loading    date;
  v_days       integer;
  v_window     text;
begin
  if not has_permission('registration.cancel') then
    raise exception 'tidak berwenang' using errcode = 'insufficient_privilege';
  end if;
  if btrim(coalesce(p_reason, '')) = '' then
    raise exception 'alasan pembatalan wajib diisi' using errcode = 'check_violation';
  end if;

  select r.registration_status, r.stand_id, (e.loading_at at time zone 'Asia/Jakarta')::date
    into v_reg_status, v_stand, v_loading
    from public.event_registrations r
    join public.events e on e.id = r.event_id
   where r.id = p_registration_id
   for update of r;
  if not found then
    raise exception 'pendaftaran tidak ditemukan' using errcode = 'no_data_found';
  end if;
  if v_reg_status not in ('awaiting_payment', 'confirmed') then
    raise exception 'registrasi tidak dapat dibatalkan' using errcode = 'check_violation';
  end if;

  v_days := v_loading - (now() at time zone 'Asia/Jakarta')::date;
  if v_days >= 7 then
    v_window := 'tenant_over_7d';
  elsif v_days between 1 and 6 then
    v_window := 'tenant_1_to_6d';
  else
    raise exception 'pembatalan pada hari loading atau setelahnya tidak diizinkan' using errcode = 'check_violation';
  end if;

  update public.event_registrations
     set registration_status = 'cancelled',
         cancelled_at = now(),
         cancellation_window = v_window,
         cancellation_reason = p_reason,
         replacement_required = (v_window = 'tenant_1_to_6d'),
         stand_allocation_status = case when v_stand is null then null else 'released' end
   where id = p_registration_id;

  return v_window;
end
$$;

-- 5. record_manual_refund: hanya untuk event yang dibatalkan penyelenggara (BR-TEN-CAN-04).
--    Total refund tidak boleh melebihi pembayaran terverifikasi.
create or replace function public.record_manual_refund(
  p_registration_id uuid,
  p_amount numeric,
  p_reason text,
  p_refunded_at timestamptz,
  p_notes text default null
) returns uuid
language plpgsql security definer set search_path = public, pg_temp
as $$
declare
  v_event_status text;
  v_verified     numeric;
  v_refunded     numeric;
  v_id           uuid;
begin
  if not has_permission('payment.refund') then
    raise exception 'tidak berwenang' using errcode = 'insufficient_privilege';
  end if;
  if p_amount is null or p_amount <= 0 then
    raise exception 'nominal refund harus lebih dari nol' using errcode = 'check_violation';
  end if;
  if btrim(coalesce(p_reason, '')) = '' then
    raise exception 'alasan refund wajib diisi' using errcode = 'check_violation';
  end if;

  select e.event_status into v_event_status
    from public.event_registrations r
    join public.events e on e.id = r.event_id
   where r.id = p_registration_id
   for update of r;
  if not found then
    raise exception 'pendaftaran tidak ditemukan' using errcode = 'no_data_found';
  end if;
  if v_event_status <> 'cancelled' then
    raise exception 'refund hanya dapat dicatat untuk event yang dibatalkan oleh penyelenggara'
      using errcode = 'check_violation';
  end if;

  select coalesce(sum(p.amount), 0) into v_verified
    from public.payments p
   where p.registration_id = p_registration_id and p.payment_status = 'verified';
  select coalesce(sum(f.amount), 0) into v_refunded
    from public.payment_refunds f
   where f.registration_id = p_registration_id;
  if v_refunded + p_amount > v_verified then
    raise exception 'total refund melebihi pembayaran yang telah diverifikasi' using errcode = 'check_violation';
  end if;

  insert into public.payment_refunds (registration_id, amount, reason, recorded_by, refunded_at, notes)
  values (p_registration_id, p_amount, p_reason, auth.uid(), p_refunded_at, p_notes)
  returning id into v_id;
  return v_id;
end
$$;

-- 6. Hak akses: default PUBLIC dicabut, hanya authenticated yang boleh memanggil.
revoke all on function public.record_payment(uuid, numeric, public.payment_method, text) from public, anon;
revoke all on function public.verify_payment(uuid) from public, anon;
revoke all on function public.reject_payment(uuid, text) from public, anon;
revoke all on function public.cancel_registration(uuid, text) from public, anon;
revoke all on function public.record_manual_refund(uuid, numeric, text, timestamptz, text) from public, anon;

grant execute on function public.record_payment(uuid, numeric, public.payment_method, text) to authenticated;
grant execute on function public.verify_payment(uuid) to authenticated;
grant execute on function public.reject_payment(uuid, text) to authenticated;
grant execute on function public.cancel_registration(uuid, text) to authenticated;
grant execute on function public.record_manual_refund(uuid, numeric, text, timestamptz, text) to authenticated;

insert into supabase_migrations.schema_migrations (version, name)
  values ('20261229190000', 'payment_rpc')
  on conflict (version) do nothing;
