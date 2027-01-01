-- MG'S Event Organizer: tahap 2d (ERD v2 E6; SRS FR-TEN-001, butir 32)
-- tenant_type pindah dari event_registrations ke tenants.
-- Prasyarat: 20261229170000. Ada pengecekan data sebelum perubahan.

-- 1. Prasyarat: satu tenant tidak boleh punya tipe berbeda antar registrasi.
do $$
begin
  if exists (
    select 1
      from public.event_registrations r
      join public.event_registrations r2 on r2.tenant_id = r.tenant_id
     where r.tenant_type <> r2.tenant_type
  ) then
    raise exception 'ada tenant dengan tenant_type berbeda antar registrasi, perbaiki data dulu';
  end if;
end
$$;

-- 2. Tambah kolom di tenants, backfill dari registrasi, lalu NOT NULL.
alter table public.tenants add column if not exists tenant_type public.tenant_type;

update public.tenants t
   set tenant_type = x.tenant_type
  from (select distinct on (tenant_id) tenant_id, tenant_type
          from public.event_registrations
         order by tenant_id) x
 where x.tenant_id = t.id
   and t.tenant_type is null;

do $$
begin
  if exists (select 1 from public.tenants where tenant_type is null) then
    raise exception 'ada tenants tanpa tenant_type setelah backfill, perbaiki data dulu';
  end if;
end
$$;

alter table public.tenants alter column tenant_type set not null;

-- 3. Hapus kolom lama setelah backfill.
alter table public.event_registrations drop column if exists tenant_type;

-- 4. create_registration: signature tidak berubah (Edge Function tetap kompatibel).
--    Tipe tenant disimpan di tenants. Pada pendaftaran ulang dengan email sama, tipe tidak diubah.
create or replace function public.create_registration(
  p_event_id uuid, p_tenant_type tenant_type, p_business_name text, p_contact_person text,
  p_contact_email text, p_phone text, p_business_category text, p_business_description text,
  p_address text, p_stand_id uuid default null::uuid)
returns table(out_registration_id uuid, out_registration_code text)
language plpgsql
security definer
set search_path to 'public'
as $function$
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

  -- Tenant master: pakai yang sudah ada dengan email sama, jika belum ada buat baru (SRS butir 32)
  select t.id into v_tenant_id from public.tenants t
   where lower(t.email) = lower(p_contact_email)
   order by t.created_at limit 1;
  if v_tenant_id is null then
    insert into public.tenants (business_name, contact_person, email, phone,
                                business_category, business_description, address, tenant_type)
    values (p_business_name, p_contact_person, p_contact_email, p_phone,
            p_business_category, p_business_description, p_address, p_tenant_type)
    returning id into v_tenant_id;
  end if;

  v_code := 'MGS-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10));

  begin
    insert into public.event_registrations
      (event_id, tenant_id, registration_code, contact_email,
       stand_id, registration_status, stand_allocation_status)
    values
      (p_event_id, v_tenant_id, v_code, p_contact_email,
       p_stand_id, 'awaiting_payment',
       case when p_stand_id is null then null else 'held' end)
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
$function$;

insert into supabase_migrations.schema_migrations (version, name)
  values ('20261229180000', 'tenant_type_2d')
  on conflict (version) do nothing;