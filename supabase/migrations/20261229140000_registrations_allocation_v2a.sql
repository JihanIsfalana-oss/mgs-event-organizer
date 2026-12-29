alter table public.event_registrations
  add column if not exists stand_allocation_status text
    check (stand_allocation_status in ('held', 'allocated', 'released')),
  add column if not exists cancellation_window text
    check (cancellation_window in ('tenant_over_7d', 'tenant_1_to_6d', 'system_unpaid_h7')),
  add column if not exists cancelled_at timestamptz,
  add column if not exists cancellation_reason text,
  add column if not exists replacement_required boolean not null default false;

alter table public.events
  add column if not exists allocation_type text not null default 'quota'
    check (allocation_type in ('stand', 'quota'));

insert into supabase_migrations.schema_migrations (version, name)
  values ('20261229140000', 'registrations_allocation_v2a')
  on conflict (version) do nothing;