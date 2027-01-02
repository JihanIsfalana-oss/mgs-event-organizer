-- MG'S: tahap 4a (SRS butir 45 dan 47; ERD R10). Prasyarat: 20261229200000.
-- 1. Nominal kesepakatan terkunci setelah ada pembayaran terverifikasi.
--    SECURITY DEFINER agar pengecekan pembayaran tidak terhalang RLS (payment.read).
create or replace function public.guard_fee_after_verified()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if (new.agreed_fee_amount is distinct from old.agreed_fee_amount
      or new.agreed_down_payment_amount is distinct from old.agreed_down_payment_amount
      or new.payment_plan is distinct from old.payment_plan)
     and exists (select 1 from public.payments p
                  where p.registration_id = old.id and p.payment_status = 'verified') then
    raise exception 'nominal kesepakatan tidak dapat diubah setelah ada pembayaran terverifikasi'
      using errcode = 'check_violation';
  end if;
  return new;
end
$$;

drop trigger if exists trg_event_registrations_fee_lock on public.event_registrations;
create trigger trg_event_registrations_fee_lock
  before update on public.event_registrations
  for each row execute function public.guard_fee_after_verified();

-- 2. Pengganti (R10): satu pengganti hanya untuk satu registrasi yang dibatalkan.
alter table public.event_registrations add column if not exists replaces_registration_id uuid;

alter table public.event_registrations drop constraint if exists er_replaces_fk;
alter table public.event_registrations add constraint er_replaces_fk
  foreign key (replaces_registration_id) references public.event_registrations (id) on delete restrict;

alter table public.event_registrations drop constraint if exists er_replaces_uq;
alter table public.event_registrations add constraint er_replaces_uq unique (replaces_registration_id);

alter table public.event_registrations drop constraint if exists er_replaces_self_chk;
alter table public.event_registrations add constraint er_replaces_self_chk
  check (replaces_registration_id is null or replaces_registration_id <> id);

-- 3. confirm_replacement: admin mencatat bahwa pengganti (yang dikonfirmasi lewat WA) sudah terdaftar.
create or replace function public.confirm_replacement(p_cancelled_id uuid, p_replacement_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  c record;
  r record;
begin
  if not has_permission('registration.update') then
    raise exception 'tidak berwenang' using errcode = 'insufficient_privilege';
  end if;

  select * into c from public.event_registrations where id = p_cancelled_id for update;
  if not found then
    raise exception 'pendaftaran dibatalkan tidak ditemukan' using errcode = 'no_data_found';
  end if;
  if c.registration_status <> 'cancelled' or not c.replacement_required then
    raise exception 'registrasi tidak memerlukan pengganti' using errcode = 'check_violation';
  end if;

  select * into r from public.event_registrations where id = p_replacement_id for update;
  if not found then
    raise exception 'pengganti tidak ditemukan' using errcode = 'no_data_found';
  end if;
  if r.id = c.id then
    raise exception 'pengganti tidak boleh registrasi yang sama' using errcode = 'check_violation';
  end if;
  if r.event_id <> c.event_id then
    raise exception 'pengganti harus mendaftar pada event yang sama' using errcode = 'check_violation';
  end if;
  if r.registration_status not in ('awaiting_payment', 'confirmed') then
    raise exception 'pengganti harus registrasi yang aktif' using errcode = 'check_violation';
  end if;
  if r.replaces_registration_id is not null then
    raise exception 'pengganti sudah menggantikan registrasi lain' using errcode = 'check_violation';
  end if;

  update public.event_registrations set replaces_registration_id = c.id where id = r.id;
  update public.event_registrations set replacement_required = false where id = c.id;
end
$$;

revoke all on function public.confirm_replacement(uuid, uuid) from public, anon;
grant execute on function public.confirm_replacement(uuid, uuid) to authenticated;

insert into supabase_migrations.schema_migrations (version, name)
  values ('20261229210000', 'fee_replacement')
  on conflict (version) do nothing;