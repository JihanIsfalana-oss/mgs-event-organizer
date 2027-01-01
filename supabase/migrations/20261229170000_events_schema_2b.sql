-- MG'S Event Organizer: tahap 2b (ERD v2: tanggal event tipe date, kewajiban quota dan deadline, aturan fee v2)
-- Prasyarat: 20261229160000. Pengecekan data tetap dilakukan meskipun tabel saat ini kosong.

-- 1. Prasyarat data.
do $$
begin
  if exists (select 1 from public.events where quota is null or registration_deadline is null) then
    raise exception 'ada events dengan quota atau registration_deadline kosong, perbaiki data dulu';
  end if;
  if exists (
    select 1 from public.event_registrations r
     where not (
          (r.payment_plan is null and r.agreed_fee_amount is null and r.agreed_down_payment_amount is null)
       or (r.payment_plan = 'full_payment' and r.agreed_fee_amount is not null and r.agreed_down_payment_amount is null)
       or (r.payment_plan = 'down_payment_then_balance' and r.agreed_fee_amount is not null
           and r.agreed_down_payment_amount is not null and r.agreed_down_payment_amount < r.agreed_fee_amount)
     )
  ) then
    raise exception 'ada registrasi yang melanggar aturan fee v2, perbaiki data dulu';
  end if;
end
$$;

-- 2. Tanggal event: timestamptz menjadi date (kalender WIB, SRS BR-GEN-09).
alter table public.events
  alter column start_date type date using (start_date at time zone 'Asia/Jakarta')::date,
  alter column end_date type date using (end_date at time zone 'Asia/Jakarta')::date;

-- 3. Kewajiban kolom.
alter table public.events alter column quota set not null;
alter table public.events alter column registration_deadline set not null;

-- 4. Loading tidak boleh melewati tanggal mulai (SRS butir 36: boleh sama).
alter table public.events drop constraint if exists events_loading_chk;
alter table public.events add constraint events_loading_chk
  check ((loading_at at time zone 'Asia/Jakarta')::date <= start_date);

-- 5. Aturan fee v2 menggantikan dua constraint v1.
alter table public.event_registrations drop constraint if exists registrations_down_payment_order_check;
alter table public.event_registrations drop constraint if exists registrations_full_payment_check;
alter table public.event_registrations drop constraint if exists er_fee_plan_chk;
alter table public.event_registrations add constraint er_fee_plan_chk check (
     (payment_plan is null and agreed_fee_amount is null and agreed_down_payment_amount is null)
  or (payment_plan = 'full_payment' and agreed_fee_amount is not null and agreed_down_payment_amount is null)
  or (payment_plan = 'down_payment_then_balance' and agreed_fee_amount is not null
      and agreed_down_payment_amount is not null and agreed_down_payment_amount < agreed_fee_amount)
);

insert into supabase_migrations.schema_migrations (version, name)
  values ('20261229170000', 'events_schema_2b')
  on conflict (version) do nothing;