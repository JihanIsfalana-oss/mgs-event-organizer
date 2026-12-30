-- Migrasi 20261229150000: menyelaraskan aturan bisnis prod dengan keputusan Rev 3 (SRS 1.3.0 butir 29, 34, 37).
-- Aditif dan idempoten. Tidak mengubah tipe kolom dan tidak menghapus data.
-- Prasyarat: migrasi 20261225120000, 20261225120100, 20261225120200, 20261229120000, 20261229130000, 20261229140000.

-- 1. Kode registrasi harus sesuai format (SRS butir 37). Berhenti jika ada data yang melanggar.
do $$
begin
  if exists (select 1 from public.event_registrations
              where registration_code !~ '^MGS-[A-Z0-9]{10}$') then
    raise exception 'ada registration_code yang tidak sesuai format MGS-XXXXXXXXXX, perbaiki data dulu';
  end if;
end
$$;

alter table public.event_registrations
  drop constraint if exists event_registrations_code_format_chk;
alter table public.event_registrations
  add constraint event_registrations_code_format_chk
  check (registration_code ~ '^MGS-[A-Z0-9]{10}$');

-- 2. Transisi status registrasi (SRS 8.6, disetujui butir 34).
create or replace function public.enforce_registration_transition()
returns trigger
language plpgsql
as $$
begin
  if new.registration_status is not distinct from old.registration_status then
    return new;
  end if;
  if (old.registration_status, new.registration_status) in (
       ('submitted', 'awaiting_payment'), ('submitted', 'rejected'), ('submitted', 'cancelled'),
       ('awaiting_payment', 'confirmed'), ('awaiting_payment', 'rejected'), ('awaiting_payment', 'cancelled'),
       ('confirmed', 'cancelled')) then
    return new;
  end if;
  raise exception 'transisi registration_status % ke % tidak diizinkan',
    old.registration_status, new.registration_status
    using errcode = 'check_violation';
end;
$$;

drop trigger if exists trg_registrations_transition on public.event_registrations;
create trigger trg_registrations_transition
  before update of registration_status on public.event_registrations
  for each row execute function public.enforce_registration_transition();

-- 3. Pembatalan H-7 (SRS butir 29): pelunasan penuh wajib, termasuk registrasi confirmed yang baru DP.
--    Perubahan terhadap v1: status confirmed ikut diperiksa, serta stand dilepas dan jejak pembatalan diisi.
--    Registrasi tanpa nilai tagihan tetap dilewati dan dicatat (keputusan terbuka, lihat dokumen).
create or replace function public.auto_cancel_unpaid_registrations(p_now timestamptz default now())
returns integer
language plpgsql
security definer
set search_path to 'public'
as $$
declare
  r        record;
  v_paid   numeric(14, 2);
  v_count  integer := 0;
begin
  for r in
    select er.id, er.agreed_fee_amount, er.stand_id, e.loading_at
      from public.event_registrations er
      join public.events e on e.id = er.event_id
     where e.event_status in ('published', 'closed')
       and er.registration_status in ('submitted', 'awaiting_payment', 'confirmed')
       and (p_now at time zone 'Asia/Jakarta')::date
           >= (e.loading_at at time zone 'Asia/Jakarta')::date - 7
     for update of er
  loop
    if r.agreed_fee_amount is null then
      if not exists (
           select 1 from public.activity_logs l
            where l.action = 'auto_cancel_skipped' and l.entity_id = r.id
              and l.created_at > p_now - interval '24 hours') then
        insert into public.activity_logs (actor_id, action, entity_type, entity_id, details)
        values (null, 'auto_cancel_skipped', 'event_registrations', r.id,
                jsonb_build_object('reason', 'nilai tagihan belum tercatat', 'run_at', p_now));
      end if;
      continue;
    end if;

    select coalesce(sum(p.amount), 0) into v_paid
      from public.payments p
     where p.registration_id = r.id and p.payment_status = 'verified';

    if v_paid >= r.agreed_fee_amount then
      continue;
    end if;

    update public.event_registrations
       set registration_status = 'cancelled',
           cancelled_at = p_now,
           cancellation_window = 'system_unpaid_h7',
           cancellation_reason = 'belum lunas penuh pada H-7 sebelum loading',
           stand_allocation_status = case when r.stand_id is null then null else 'released' end
     where id = r.id;

    insert into public.activity_logs (actor_id, action, entity_type, entity_id, details)
    values (null, 'auto_cancel_unpaid', 'event_registrations', r.id,
            jsonb_build_object(
              'reason', 'belum lunas penuh pada H-7 sebelum loading',
              'verified_paid', v_paid,
              'agreed_fee', r.agreed_fee_amount,
              'loading_at', r.loading_at,
              'run_at', p_now));

    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

insert into supabase_migrations.schema_migrations (version, name)
  values ('20261229150000', 'business_rules_v2')
  on conflict (version) do nothing;
