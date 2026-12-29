insert into public.permissions (permission_key, description) values
  ('payment.record', 'mencatat pembayaran dan bukti'),
  ('payment.refund', 'mencatat refund manual'),
  ('registration.create', 'membuat pendaftaran manual oleh admin'),
  ('registration.cancel', 'membatalkan pendaftaran'),
  ('venue.manage', 'mengelola data venue'),
  ('stand.manage', 'mengelola stand per venue')
on conflict (permission_key) do nothing;

insert into supabase_migrations.schema_migrations (version, name)
  values ('20261229120000', 'permissions_v2')
  on conflict (version) do nothing;