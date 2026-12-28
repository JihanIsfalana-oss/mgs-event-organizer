-- MG'S Event Organizer — RLS, otorisasi, dan fungsi bisnis (SRS v1.2.9, bagian 7, 8.4, 11.2, 12.4)
-- Prasyarat: 0001_init_schema.sql
-- Catatan: auth.uid() dan role anon/authenticated/service_role disediakan Supabase.

-- ===== Konteks tepercaya =====
-- Maintainer dan server melewati guard anti-eskalasi:
--   - role Supabase: postgres, supabase_admin, service_role
--   - superuser apa pun (nama role superuser berbeda per instalasi lokal;
--     Postgres.app dan Homebrew memakai nama user OS). Superuser sudah bisa
--     melewati semua pengecekan, dan klien aplikasi tidak pernah superuser.
-- Trigger guard harus SECURITY INVOKER agar current_user menunjuk pemanggil sebenarnya.
create or replace function public.is_trusted_context()
returns boolean
language sql
stable
as $$
  select current_user in ('postgres', 'supabase_admin', 'service_role')
      or coalesce((select r.rolsuper from pg_roles r where r.rolname = current_user), false)
$$;

-- ===== Helper otorisasi (SECURITY DEFINER agar tidak rekursi lewat RLS) =====
create or replace function public.is_active_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admin_profiles a
     where a.id = auth.uid() and a.is_active
  )
$$;

create or replace function public.is_super_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admin_profiles a
     where a.id = auth.uid() and a.is_active and a.role = 'super_admin'
  )
$$;

-- Super Admin melewati pengecekan permission (7.3 poin 1, butir 24)
create or replace function public.has_permission(p_key text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.is_super_admin() or exists (
    select 1
      from public.admin_permissions ap
      join public.permissions p on p.id = ap.permission_id
      join public.admin_profiles a on a.id = ap.admin_id
     where ap.admin_id = auth.uid() and a.is_active and p.permission_key = p_key
  )
$$;

create or replace function public.permission_key_of(p_permission_id uuid)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select permission_key from public.permissions where id = p_permission_id
$$;

create or replace function public.admin_role_of(p_admin_id uuid)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role from public.admin_profiles where id = p_admin_id
$$;

create or replace function public.active_super_admin_count()
returns integer
language sql
stable
security definer
set search_path = public
as $$
  select count(*)::integer from public.admin_profiles where role = 'super_admin' and is_active
$$;

-- ===== Guard anti-eskalasi (SECURITY INVOKER) =====
-- 7.3 poin 3–5, 8, 10, 11: Basic Admin tidak boleh mengubah role, mengelola Super Admin,
-- memberi permission ke diri sendiri, atau memberi permission yang tidak dimilikinya.
create or replace function public.guard_admin_profiles()
returns trigger
language plpgsql
as $$
begin
  if public.is_trusted_context() then
    return new;
  end if;
  if not public.is_super_admin() then
    raise exception 'Hanya Super Admin yang dapat mengelola akun admin'
      using errcode = 'insufficient_privilege';
  end if;
  -- Jangan sampai tidak ada Super Admin aktif (7.1)
  if tg_op = 'UPDATE' and old.role = 'super_admin'
     and (new.role <> 'super_admin' or not new.is_active)
     and public.active_super_admin_count() <= 1 then
    raise exception 'Super Admin aktif terakhir tidak dapat dinonaktifkan atau diturunkan'
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

create trigger trg_admin_profiles_guard
  before insert or update on public.admin_profiles
  for each row execute function public.guard_admin_profiles();

create or replace function public.guard_admin_permissions()
returns trigger
language plpgsql
as $$
declare
  v_admin uuid;
  v_perm  uuid;
  v_key   text;
begin
  if public.is_trusted_context() then
    return coalesce(new, old);
  end if;
  if tg_op = 'DELETE' then
    v_admin := old.admin_id;  v_perm := old.permission_id;
  else
    v_admin := new.admin_id;  v_perm := new.permission_id;
  end if;

  if not public.has_permission('permission.manage') then
    raise exception 'Tidak memiliki permission.manage' using errcode = 'insufficient_privilege';
  end if;
  if public.is_super_admin() then
    return coalesce(new, old);
  end if;

  if tg_op = 'INSERT' and new.assigned_by is distinct from auth.uid() then
    raise exception 'assigned_by harus pemberi permission' using errcode = 'insufficient_privilege';
  end if;
  if v_admin = auth.uid() then                                   -- 7.3 poin 3
    raise exception 'Basic Admin tidak dapat mengubah permission dirinya sendiri'
      using errcode = 'insufficient_privilege';
  end if;
  if public.admin_role_of(v_admin) = 'super_admin' then          -- 7.3 poin 5
    raise exception 'Basic Admin tidak dapat mengelola akun Super Admin'
      using errcode = 'insufficient_privilege';
  end if;
  v_key := public.permission_key_of(v_perm);
  if not public.has_permission(v_key) then                       -- 7.3 poin 10
    raise exception 'Hanya dapat memberikan permission yang dimiliki sendiri (%)', v_key
      using errcode = 'insufficient_privilege';
  end if;
  return coalesce(new, old);
end;
$$;

create trigger trg_admin_permissions_guard
  before insert or delete on public.admin_permissions
  for each row execute function public.guard_admin_permissions();

-- Guard pembayaran: status tertentu membutuhkan permission spesifik (matriks 7.2)
create or replace function public.guard_payment_status_change()
returns trigger
language plpgsql
as $$
begin
  if public.is_trusted_context() then
    return new;
  end if;
  if new.payment_status is not distinct from old.payment_status then
    return new;
  end if;
  if new.payment_status in ('submitted', 'verified') and not public.has_permission('payment.verify') then
    raise exception 'Membutuhkan permission payment.verify' using errcode = 'insufficient_privilege';
  end if;
  if new.payment_status = 'rejected' and not public.has_permission('payment.reject') then
    raise exception 'Membutuhkan permission payment.reject' using errcode = 'insufficient_privilege';
  end if;
  if new.payment_status = 'verified' and new.verified_by is distinct from auth.uid() then
    raise exception 'verified_by harus admin yang memverifikasi' using errcode = 'insufficient_privilege';
  end if;
  return new;
end;
$$;

create trigger trg_payments_status_guard
  before update of payment_status on public.payments
  for each row execute function public.guard_payment_status_change();

-- ===== Audit otomatis (FR-AUD-001; 8.4 poin 12) =====
create or replace function public.audit_row_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.activity_logs (actor_id, action, entity_type, entity_id, details)
  values (
    auth.uid(),
    lower(tg_op),
    tg_table_name,
    coalesce(new.id, old.id),
    jsonb_build_object(
      'old', case when tg_op = 'INSERT' then null else to_jsonb(old) end,
      'new', case when tg_op = 'DELETE' then null else to_jsonb(new) end
    )
  );
  return coalesce(new, old);
end;
$$;

create trigger trg_events_audit after insert or update or delete on public.events
  for each row execute function public.audit_row_change();
create trigger trg_admin_profiles_audit after insert or update or delete on public.admin_profiles
  for each row execute function public.audit_row_change();
create trigger trg_admin_permissions_audit after insert or update or delete on public.admin_permissions
  for each row execute function public.audit_row_change();
create trigger trg_event_registrations_audit after insert or update or delete on public.event_registrations
  for each row execute function public.audit_row_change();
create trigger trg_payments_audit after insert or update or delete on public.payments
  for each row execute function public.audit_row_change();
create trigger trg_payment_refunds_audit after insert or update or delete on public.payment_refunds
  for each row execute function public.audit_row_change();
create trigger trg_tenants_audit after insert or update or delete on public.tenants
  for each row execute function public.audit_row_change();
create trigger trg_venues_audit after insert or update or delete on public.venues
  for each row execute function public.audit_row_change();
create trigger trg_stands_audit after insert or update or delete on public.stands
  for each row execute function public.audit_row_change();
create trigger trg_portfolios_audit after insert or update or delete on public.portfolios
  for each row execute function public.audit_row_change();
create trigger trg_company_contents_audit after insert or update or delete on public.company_contents
  for each row execute function public.audit_row_change();

-- ===== Row Level Security =====
alter table public.admin_profiles        enable row level security;
alter table public.permissions           enable row level security;
alter table public.admin_permissions     enable row level security;
alter table public.venues                enable row level security;
alter table public.stands                enable row level security;
alter table public.events                enable row level security;
alter table public.tenants               enable row level security;
alter table public.event_registrations   enable row level security;
alter table public.payments              enable row level security;
alter table public.payment_status_history enable row level security;
alter table public.payment_refunds       enable row level security;
alter table public.inquiries             enable row level security;
alter table public.portfolios            enable row level security;
alter table public.company_contents      enable row level security;
alter table public.activity_logs         enable row level security;

-- admin_profiles: diri sendiri dibaca; pengelolaan hanya admin.manage (Super Admin)
create policy admin_profiles_select on public.admin_profiles for select to authenticated
  using (id = auth.uid() or public.has_permission('admin.manage'));
create policy admin_profiles_insert on public.admin_profiles for insert to authenticated
  with check (public.has_permission('admin.manage'));
create policy admin_profiles_update on public.admin_profiles for update to authenticated
  using (public.has_permission('admin.manage')) with check (public.has_permission('admin.manage'));

-- permissions: katalog dibaca admin aktif; diubah hanya Super Admin
create policy permissions_select on public.permissions for select to authenticated
  using (public.is_active_admin());
create policy permissions_write on public.permissions for all to authenticated
  using (public.is_super_admin()) with check (public.is_super_admin());

-- admin_permissions
create policy admin_permissions_select on public.admin_permissions for select to authenticated
  using (admin_id = auth.uid() or public.has_permission('permission.manage'));
create policy admin_permissions_insert on public.admin_permissions for insert to authenticated
  with check (public.has_permission('permission.manage'));
create policy admin_permissions_delete on public.admin_permissions for delete to authenticated
  using (public.has_permission('permission.manage'));

-- venues: publik melihat venue yang dipakai event yang tampil
create policy venues_select on public.venues for select to anon, authenticated
  using (
    public.has_permission('event.read')
    or exists (select 1 from public.events e
                where e.venue_id = venues.id and e.event_status in ('published', 'closed'))
  );
create policy venues_insert on public.venues for insert to authenticated
  with check (public.has_permission('event.create'));
create policy venues_update on public.venues for update to authenticated
  using (public.has_permission('event.update')) with check (public.has_permission('event.update'));
create policy venues_delete on public.venues for delete to authenticated
  using (public.has_permission('event.delete'));

-- stands: tidak publik
create policy stands_select on public.stands for select to authenticated
  using (public.has_permission('event.read'));
create policy stands_write on public.stands for all to authenticated
  using (public.has_permission('event.update')) with check (public.has_permission('event.update'));

-- events: publik melihat published dan closed (BR-GEN-06); admin sesuai permission
create policy events_select on public.events for select to anon, authenticated
  using (event_status in ('published', 'closed') or public.has_permission('event.read'));
create policy events_insert on public.events for insert to authenticated
  with check (public.has_permission('event.create'));
create policy events_update on public.events for update to authenticated
  using (public.has_permission('event.update')) with check (public.has_permission('event.update'));
create policy events_delete on public.events for delete to authenticated
  using (public.has_permission('event.delete'));

-- tenants: tidak publik; pendaftaran publik lewat create_registration
create policy tenants_select on public.tenants for select to authenticated
  using (public.has_permission('tenant.read'));
create policy tenants_insert on public.tenants for insert to authenticated
  with check (public.has_permission('tenant.create'));
create policy tenants_update on public.tenants for update to authenticated
  using (public.has_permission('tenant.update')) with check (public.has_permission('tenant.update'));
create policy tenants_delete on public.tenants for delete to authenticated
  using (public.has_permission('tenant.delete'));

-- event_registrations: tidak publik; pendaftaran publik lewat fungsi
create policy registrations_select on public.event_registrations for select to authenticated
  using (public.has_permission('registration.read'));
create policy registrations_insert on public.event_registrations for insert to authenticated
  with check (public.has_permission('registration.update'));
create policy registrations_update on public.event_registrations for update to authenticated
  using (public.has_permission('registration.update')) with check (public.has_permission('registration.update'));

-- payments: pencatatan dan verifikasi memakai payment.verify (asumsi, lihat catatan)
create policy payments_select on public.payments for select to authenticated
  using (public.has_permission('payment.read'));
create policy payments_insert on public.payments for insert to authenticated
  with check (public.has_permission('payment.verify'));
create policy payments_update on public.payments for update to authenticated
  using (public.has_permission('payment.verify') or public.has_permission('payment.reject'))
  with check (public.has_permission('payment.verify') or public.has_permission('payment.reject'));

create policy payment_history_select on public.payment_status_history for select to authenticated
  using (public.has_permission('payment.read'));

create policy payment_refunds_select on public.payment_refunds for select to authenticated
  using (public.has_permission('payment.read'));
create policy payment_refunds_insert on public.payment_refunds for insert to authenticated
  with check (public.has_permission('payment.verify'));

-- inquiries: tidak ada insert dari klien; masuk lewat Edge Function (service_role) setelah verifikasi anti-spam
create policy inquiries_select on public.inquiries for select to authenticated
  using (public.has_permission('inquiry.read'));
create policy inquiries_update on public.inquiries for update to authenticated
  using (public.has_permission('inquiry.manage')) with check (public.has_permission('inquiry.manage'));

-- portfolios
create policy portfolios_select on public.portfolios for select to anon, authenticated
  using (is_published or public.has_permission('portfolio.manage'));
create policy portfolios_write on public.portfolios for all to authenticated
  using (public.has_permission('portfolio.manage')) with check (public.has_permission('portfolio.manage'));

-- company_contents: publik membaca; ubah content.manage
create policy company_contents_select on public.company_contents for select to anon, authenticated
  using (true);
create policy company_contents_write on public.company_contents for all to authenticated
  using (public.has_permission('content.manage')) with check (public.has_permission('content.manage'));

-- activity_logs: hanya dibaca audit.read; tulis lewat trigger/fungsi saja
create policy activity_logs_select on public.activity_logs for select to authenticated
  using (public.has_permission('audit.read'));

-- ===== Pendaftaran publik (kuota dan stand dikunci di database; 8.4 poin 8, 10) =====
create or replace function public.create_registration(
  p_event_id          uuid,
  p_tenant_type       public.tenant_type,
  p_business_name     text,
  p_contact_person    text,
  p_contact_email     text,
  p_phone             text,
  p_business_category text,
  p_business_description text,
  p_address           text,
  p_stand_id          uuid default null
)
returns table (out_registration_id uuid, out_registration_code text)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_event      public.events%rowtype;
  v_stand      public.stands%rowtype;
  v_active     integer;
  v_tenant_id  uuid;
  v_reg_id     uuid;
  v_code       text;
  v_constraint text;
begin
  -- Kunci baris event: pendaftaran untuk event yang sama berjalan berurutan
  select * into v_event from public.events where id = p_event_id for update;
  if not found or v_event.event_status <> 'published' then
    raise exception 'Event tidak menerima pendaftaran' using errcode = 'check_violation';
  end if;
  if v_event.registration_deadline is not null and now() > v_event.registration_deadline then
    raise exception 'Batas waktu pendaftaran sudah lewat' using errcode = 'check_violation';
  end if;
  if v_event.quota is not null then
    select count(*) into v_active from public.event_registrations
     where event_id = p_event_id
       and registration_status in ('submitted', 'awaiting_payment', 'confirmed');
    if v_active >= v_event.quota then
      raise exception 'Kuota event sudah penuh' using errcode = 'check_violation';
    end if;
  end if;
  if p_stand_id is not null then
    select * into v_stand from public.stands where id = p_stand_id;
    if not found or v_stand.venue_id <> v_event.venue_id then
      raise exception 'Stand tidak tersedia untuk event ini' using errcode = 'check_violation';
    end if;
  end if;

  insert into public.tenants (business_name, contact_person, email, phone,
                              business_category, business_description, address)
  values (p_business_name, p_contact_person, p_contact_email, p_phone,
          p_business_category, p_business_description, p_address)
  returning id into v_tenant_id;

  v_code := 'MGS-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));

  begin
    insert into public.event_registrations
      (event_id, tenant_id, registration_code, tenant_type, contact_email, stand_id, registration_status)
    values
      (p_event_id, v_tenant_id, v_code, p_tenant_type, p_contact_email, p_stand_id, 'awaiting_payment')
    returning id into v_reg_id;
  exception when unique_violation then
    get stacked diagnostics v_constraint = constraint_name;
    if v_constraint = 'event_registrations_event_email_unique' then
      raise exception 'Email ini sudah terdaftar pada event ini' using errcode = 'unique_violation';
    elsif v_constraint = 'event_registrations_active_stand_unique' then
      raise exception 'Stand sudah dipilih pendaftar lain' using errcode = 'unique_violation';
    else
      raise;
    end if;
  end;

  return query select v_reg_id, v_code;
end;
$$;

-- Cek status publik: hanya bila kode DAN email cocok (FR-REG-004)
create or replace function public.check_registration_status(p_code text, p_email text)
returns table (out_registration_status text, out_event_name text)
language sql
stable
security definer
set search_path = public
as $$
  select er.registration_status, e.name
    from public.event_registrations er
    join public.events e on e.id = er.event_id
   where er.registration_code = p_code
     and lower(er.contact_email) = lower(p_email)
$$;

-- ===== Auto-cancel pendaftaran belum lunas, H-7 (FR-REG-007; BR-TEN-CAN-01) =====
-- Dijadwalkan (mis. pg_cron) setiap hari. Tanggal dihitung dalam kalender WIB.
-- Tagihan = agreed_fee_amount (total, termasuk DP). Hanya pembayaran terverifikasi yang dihitung.
create or replace function public.auto_cancel_unpaid_registrations(p_now timestamptz default now())
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  r        record;
  v_paid   numeric(14, 2);
  v_count  integer := 0;
begin
  for r in
    select er.id, er.agreed_fee_amount, e.loading_at
      from public.event_registrations er
      join public.events e on e.id = er.event_id
     where e.event_status in ('published', 'closed')
       and er.registration_status in ('submitted', 'awaiting_payment')
       and (p_now at time zone 'Asia/Jakarta')::date
           >= (e.loading_at at time zone 'Asia/Jakarta')::date - 7
     for update of er
  loop
    if r.agreed_fee_amount is null then
      -- Catat sekali per 24 jam per registrasi agar log tidak penuh oleh job harian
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
       set registration_status = 'cancelled'
     where id = r.id;

    insert into public.activity_logs (actor_id, action, entity_type, entity_id, details)
    values (null, 'auto_cancel_unpaid', 'event_registrations', r.id,
            jsonb_build_object(
              'reason', 'belum lunas tujuh hari sebelum loading',
              'verified_paid', v_paid,
              'agreed_fee', r.agreed_fee_amount,
              'loading_at', r.loading_at,
              'run_at', p_now));
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

-- ===== Hak akses (default Supabase memberi akses luas; dipersempit di sini) =====
revoke all on all tables in schema public from anon, authenticated;
grant usage on schema public to anon, authenticated;
grant select on public.events, public.venues, public.portfolios, public.company_contents to anon;
grant select, insert, update, delete on all tables in schema public to authenticated;
revoke insert, update, delete on public.activity_logs, public.payment_status_history from authenticated;

grant execute on function
  public.is_trusted_context(), public.is_active_admin(), public.is_super_admin(),
  public.has_permission(text), public.permission_key_of(uuid), public.admin_role_of(uuid),
  public.active_super_admin_count()
  to anon, authenticated;

revoke execute on function public.create_registration from public, anon, authenticated;
grant  execute on function public.create_registration to service_role;

revoke execute on function public.check_registration_status(text, text) from public;
grant  execute on function public.check_registration_status(text, text) to anon, authenticated, service_role;

revoke execute on function public.auto_cancel_unpaid_registrations(timestamptz) from public, anon, authenticated;
grant  execute on function public.auto_cancel_unpaid_registrations(timestamptz) to service_role;
