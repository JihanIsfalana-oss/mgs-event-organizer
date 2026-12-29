create table public.company_personnel (
  id            uuid primary key default gen_random_uuid(),
  full_name     text not null check (btrim(full_name) <> ''),
  job_title     text not null check (btrim(job_title) <> ''),
  phone         text check (phone is null or phone ~ '^\+?[0-9]{8,15}$'),
  phone_consent boolean not null default false,
  is_public     boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  constraint company_personnel_phone_consent_chk check (phone is null or phone_consent)
);

alter table public.company_personnel enable row level security;

revoke all on public.company_personnel from anon, authenticated;
grant select, insert, update, delete on public.company_personnel to authenticated;

create policy company_personnel_write on public.company_personnel
  for all to authenticated
  using (public.has_permission('content.manage'))
  with check (public.has_permission('content.manage'));

create or replace view public.public_company_personnel as
select id, full_name, job_title,
       case when phone_consent then phone end as phone
  from public.company_personnel
 where is_public;

grant select on public.public_company_personnel to anon;

insert into supabase_migrations.schema_migrations (version, name)
  values ('20261229130000', 'company_personnel')
  on conflict (version) do nothing;