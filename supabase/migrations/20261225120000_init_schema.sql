-- MG'S Event Organizer — skema awal (SRS v1.2.9, bagian 8)
-- Target: PostgreSQL via Supabase. Zona waktu: timestamptz (disimpan UTC, ditampilkan WIB).
-- RLS dan fungsi otorisasi ada di migrasi 0002.

-- ===== Utilitas =====
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ===== Enum (bagian 8.2 poin 13–14) =====
create type public.event_category as enum (
  'bazaar', 'exhibition', 'promotion', 'community_event', 'corporate_event'
);
create type public.tenant_type as enum ('company', 'individual');
create type public.payment_plan as enum ('full_payment', 'down_payment_then_balance');
create type public.payment_method as enum ('bank_transfer', 'cash');

-- ===== Admin dan permission (bagian 8.2 poin 1–3) =====
create table public.admin_profiles (
  id          uuid primary key references auth.users(id) on delete restrict,
  full_name   text not null,
  email       text not null unique,
  role        text not null check (role in ('super_admin', 'basic_admin')),
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create trigger trg_admin_profiles_updated
  before update on public.admin_profiles
  for each row execute function public.set_updated_at();

create table public.permissions (
  id             uuid primary key default gen_random_uuid(),
  permission_key text not null unique,
  description    text,
  created_at     timestamptz not null default now()
);

create table public.admin_permissions (
  id          uuid primary key default gen_random_uuid(),
  admin_id    uuid not null references public.admin_profiles(id) on delete restrict,
  permission_id uuid not null references public.permissions(id) on delete restrict,
  assigned_by uuid references public.admin_profiles(id) on delete restrict,
  created_at  timestamptz not null default now(),
  constraint admin_permissions_unique unique (admin_id, permission_id)
);
create index admin_permissions_permission_idx on public.admin_permissions (permission_id);

-- ===== Venue dan stand (bagian 8.2 poin 5; stand per gedung, dipakai ulang tiap event) =====
create table public.venues (
  id          uuid primary key default gen_random_uuid(),
  venue_name  text not null,
  address     text not null,
  city        text,
  postal_code text,
  notes       text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create trigger trg_venues_updated
  before update on public.venues
  for each row execute function public.set_updated_at();

create table public.stands (
  id           uuid primary key default gen_random_uuid(),
  venue_id     uuid not null references public.venues(id) on delete restrict,
  stand_number text not null,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  constraint stands_venue_number_unique unique (venue_id, stand_number)
);
create trigger trg_stands_updated
  before update on public.stands
  for each row execute function public.set_updated_at();

-- ===== Event (bagian 8.2 poin 4) =====
create table public.events (
  id                    uuid primary key default gen_random_uuid(),
  name                  text not null,
  slug                  text not null unique,
  description           text,
  start_date            timestamptz not null,
  end_date              timestamptz not null,
  registration_deadline timestamptz,
  loading_at            timestamptz not null,
  venue_id              uuid not null references public.venues(id) on delete restrict,
  address_override      text,
  category              public.event_category not null,
  event_status          text not null default 'draft'
                        check (event_status in ('draft', 'published', 'closed', 'cancelled')),
  quota                 integer check (quota is null or quota >= 0),
  cover_image           text,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  constraint events_date_order_check check (end_date >= start_date)
);
create index events_venue_idx on public.events (venue_id);
create trigger trg_events_updated
  before update on public.events
  for each row execute function public.set_updated_at();

-- ===== Tenant (bagian 8.2 poin 6) =====
create table public.tenants (
  id                 uuid primary key default gen_random_uuid(),
  business_name      text not null,
  contact_person     text not null,
  email              text not null,
  phone              text,
  business_category  text check (business_category in
                       ('fashion', 'food_beverage', 'multi_product', 'beauty', 'accessories', 'handmade')),
  business_description text,
  address            text,
  tenant_status      text not null default 'submitted'
                     check (tenant_status in ('submitted', 'approved', 'rejected', 'inactive')),
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);
create trigger trg_tenants_updated
  before update on public.tenants
  for each row execute function public.set_updated_at();

-- ===== Pendaftaran (bagian 8.2 poin 7) =====
create table public.event_registrations (
  id                       uuid primary key default gen_random_uuid(),
  event_id                 uuid not null references public.events(id) on delete restrict,
  tenant_id                uuid not null references public.tenants(id) on delete restrict,
  registration_code        text not null unique,
  tenant_type              public.tenant_type not null,
  contact_email            text not null,
  agreed_fee_amount        numeric(14, 2) check (agreed_fee_amount is null or agreed_fee_amount >= 0),
  payment_plan             public.payment_plan,
  agreed_down_payment_amount numeric(14, 2)
                           check (agreed_down_payment_amount is null or agreed_down_payment_amount >= 0),
  stand_id                 uuid references public.stands(id) on delete restrict,
  registration_status      text not null default 'submitted'
                           check (registration_status in
                             ('submitted', 'awaiting_payment', 'confirmed', 'rejected', 'cancelled')),
  created_at               timestamptz not null default now(),
  updated_at               timestamptz not null default now(),
  constraint registrations_down_payment_order_check check (
    agreed_down_payment_amount is null
    or agreed_fee_amount is null
    or agreed_down_payment_amount <= agreed_fee_amount
  ),
  constraint registrations_full_payment_check check (
    payment_plan is distinct from 'full_payment'
    or agreed_down_payment_amount is null
  )
);
-- BR-REG-03 / FR-REG-006: satu email (tidak peka huruf) per event
create unique index event_registrations_event_email_unique
  on public.event_registrations (event_id, lower(contact_email));
-- Satu stand hanya untuk satu registration aktif per event (FR-TEN-004, 8.4 poin 15)
create unique index event_registrations_active_stand_unique
  on public.event_registrations (event_id, stand_id)
  where stand_id is not null
    and registration_status in ('submitted', 'awaiting_payment', 'confirmed');
create index event_registrations_tenant_idx on public.event_registrations (tenant_id);
create index event_registrations_stand_idx on public.event_registrations (stand_id);
create trigger trg_event_registrations_updated
  before update on public.event_registrations
  for each row execute function public.set_updated_at();

-- ===== Pembayaran (bagian 8.2 poin 8) =====
create table public.payments (
  id                 uuid primary key default gen_random_uuid(),
  registration_id    uuid not null references public.event_registrations(id) on delete restrict,
  amount             numeric(14, 2) not null check (amount > 0),
  payment_method     public.payment_method not null,
  payment_status     text not null default 'pending'
                     check (payment_status in ('pending', 'submitted', 'verified', 'rejected')),
  payment_proof_path text,
  verified_by        uuid references public.admin_profiles(id) on delete restrict,
  verified_at        timestamptz,
  rejection_reason   text,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  constraint payments_rejection_reason_check check (
    payment_status <> 'rejected' or nullif(btrim(rejection_reason), '') is not null
  ),
  constraint payments_verified_by_check check (
    payment_status <> 'verified' or (verified_by is not null and verified_at is not null)
  )
);
create index payments_registration_idx on public.payments (registration_id);
create trigger trg_payments_updated
  before update on public.payments
  for each row execute function public.set_updated_at();

-- Riwayat status pembayaran, terpisah dari activity_logs (FR-PAY-005, butir 25)
create table public.payment_status_history (
  id           uuid primary key default gen_random_uuid(),
  payment_id   uuid not null references public.payments(id) on delete restrict,
  from_status  text,
  to_status    text not null,
  changed_by   uuid references public.admin_profiles(id) on delete restrict,
  reason       text,
  created_at   timestamptz not null default now()
);
create index payment_status_history_payment_idx on public.payment_status_history (payment_id);

-- Pengembalian dana manual (bagian 8.2 poin 17)
create table public.payment_refunds (
  id              uuid primary key default gen_random_uuid(),
  registration_id uuid not null references public.event_registrations(id) on delete restrict,
  amount          numeric(14, 2) not null check (amount > 0),
  reason          text not null,
  recorded_by     uuid not null references public.admin_profiles(id) on delete restrict,
  refunded_at     timestamptz,
  notes           text,
  created_at      timestamptz not null default now()
);
create index payment_refunds_registration_idx on public.payment_refunds (registration_id);

-- ===== Inquiry, portofolio, konten, log (bagian 8.2 poin 9–12) =====
create table public.inquiries (
  id             uuid primary key default gen_random_uuid(),
  name           text not null,
  email          text,
  phone          text,
  subject        text not null,
  message        text not null,
  inquiry_status text not null default 'new'
                 check (inquiry_status in ('new', 'in_progress', 'resolved', 'closed', 'spam')),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  constraint inquiries_contact_check check (
    nullif(btrim(coalesce(email, '')), '') is not null
    or nullif(btrim(coalesce(phone, '')), '') is not null
  )
);
create trigger trg_inquiries_updated
  before update on public.inquiries
  for each row execute function public.set_updated_at();

-- Transisi inquiry_status (keputusan D6): closed dan spam bersifat terminal
create or replace function public.enforce_inquiry_status_transition()
returns trigger
language plpgsql
as $$
begin
  if new.inquiry_status is distinct from old.inquiry_status then
    if not (
         (old.inquiry_status = 'new'         and new.inquiry_status in ('in_progress', 'resolved', 'closed', 'spam'))
      or (old.inquiry_status = 'in_progress' and new.inquiry_status in ('resolved', 'closed', 'spam'))
      or (old.inquiry_status = 'resolved'    and new.inquiry_status = 'in_progress')
    ) then
      raise exception 'Transisi inquiry_status % -> % tidak diizinkan', old.inquiry_status, new.inquiry_status
        using errcode = 'check_violation';
    end if;
  end if;
  return new;
end;
$$;
create trigger trg_inquiries_status_transition
  before update of inquiry_status on public.inquiries
  for each row execute function public.enforce_inquiry_status_transition();

create table public.portfolios (
  id           uuid primary key default gen_random_uuid(),
  title        text not null,
  description  text,
  event_date   timestamptz,
  cover_image  text,
  is_published boolean not null default false,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create trigger trg_portfolios_updated
  before update on public.portfolios
  for each row execute function public.set_updated_at();

create table public.company_contents (
  id            uuid primary key default gen_random_uuid(),
  content_key   text not null unique,
  content_value text,
  updated_by    uuid references public.admin_profiles(id) on delete restrict,
  updated_at    timestamptz not null default now()
);

create table public.activity_logs (
  id          uuid primary key default gen_random_uuid(),
  actor_id    uuid references public.admin_profiles(id) on delete restrict,
  action      text not null,
  entity_type text not null,
  entity_id   uuid,
  details     jsonb,
  created_at  timestamptz not null default now()
);
create index activity_logs_entity_idx on public.activity_logs (entity_type, entity_id);

-- ===== Transisi status (bagian 8.6, ditegakkan di database) =====
create or replace function public.enforce_event_status_transition()
returns trigger
language plpgsql
as $$
begin
  if new.event_status is distinct from old.event_status then
    if not (
         (old.event_status = 'draft'     and new.event_status = 'published')
      or (old.event_status = 'published' and new.event_status in ('closed', 'cancelled'))
      or (old.event_status = 'closed'    and new.event_status in ('cancelled', 'published'))  -- dibuka kembali, butir 15
    ) then
      raise exception 'Transisi event_status % -> % tidak diizinkan', old.event_status, new.event_status
        using errcode = 'check_violation';
    end if;
  end if;
  return new;
end;
$$;
create trigger trg_events_status_transition
  before update of event_status on public.events
  for each row execute function public.enforce_event_status_transition();

create or replace function public.enforce_payment_status_transition()
returns trigger
language plpgsql
as $$
begin
  if new.payment_status is distinct from old.payment_status then
    if not (
         (old.payment_status = 'pending'  and new.payment_status = 'submitted')
      or (old.payment_status = 'submitted' and new.payment_status in ('verified', 'rejected'))
      or (old.payment_status = 'rejected'  and new.payment_status = 'submitted')
    ) then
      raise exception 'Transisi payment_status % -> % tidak diizinkan', old.payment_status, new.payment_status
        using errcode = 'check_violation';
    end if;
  end if;
  return new;
end;
$$;
create trigger trg_payments_status_transition
  before update of payment_status on public.payments
  for each row execute function public.enforce_payment_status_transition();

-- Transisi registration_status: SRS 8.6 menetapkan nilainya tetapi tidak merinci transisinya.
-- ASUMSI (perlu konfirmasi owner): transisi di bawah ini diizinkan.
create or replace function public.enforce_registration_status_transition()
returns trigger
language plpgsql
as $$
begin
  if new.registration_status is distinct from old.registration_status then
    if not (
         (old.registration_status = 'submitted'        and new.registration_status in ('awaiting_payment', 'rejected', 'cancelled'))
      or (old.registration_status = 'awaiting_payment' and new.registration_status in ('confirmed', 'rejected', 'cancelled'))
      or (old.registration_status = 'confirmed'        and new.registration_status = 'cancelled')
    ) then
      raise exception 'Transisi registration_status % -> % tidak diizinkan', old.registration_status, new.registration_status
        using errcode = 'check_violation';
    end if;
  end if;
  return new;
end;
$$;
create trigger trg_event_registrations_status_transition
  before update of registration_status on public.event_registrations
  for each row execute function public.enforce_registration_status_transition();

-- ===== Riwayat pembayaran otomatis (8.4 poin 13) =====
create or replace function public.record_payment_status_history()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    insert into public.payment_status_history (payment_id, from_status, to_status, changed_by, reason)
    values (new.id, null, new.payment_status, auth.uid(), null);
  elsif new.payment_status is distinct from old.payment_status then
    insert into public.payment_status_history (payment_id, from_status, to_status, changed_by, reason)
    values (new.id, old.payment_status, new.payment_status, auth.uid(), new.rejection_reason);
  end if;
  return new;
end;
$$;
create trigger trg_payments_status_history
  after insert or update of payment_status on public.payments
  for each row execute function public.record_payment_status_history();

-- ===== Append-only (8.4 poin 12; riwayat tidak boleh diubah atau dihapus) =====
create or replace function public.prevent_append_only_change()
returns trigger
language plpgsql
as $$
begin
  raise exception '% bersifat append-only', tg_table_name using errcode = 'insufficient_privilege';
end;
$$;
create trigger trg_activity_logs_append_only
  before update or delete on public.activity_logs
  for each row execute function public.prevent_append_only_change();
create trigger trg_payment_status_history_append_only
  before update or delete on public.payment_status_history
  for each row execute function public.prevent_append_only_change();
