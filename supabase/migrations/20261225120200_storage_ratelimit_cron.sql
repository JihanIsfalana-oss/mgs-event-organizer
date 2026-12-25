-- MG'S Event Organizer — bucket bukti privat, rate limit, dan jadwal auto-cancel
-- Prasyarat: 0001, 0002. Di Supabase, schema storage dan pg_cron tersedia.

-- ===== Bucket bukti (bagian 8.5, NFR-SEC-UPL-01..05) =====
-- Bukti pembayaran dan bukti produk disimpan di bucket privat. Batas 10 MB dan tipe file dibatasi di bucket.
insert into storage.buckets
  (id, name, public, file_size_limit, allowed_mime_types)
values
  ('registration-proofs', 'registration-proofs', false, 10485760,
    array
['image/jpeg', 'image/png', 'application/pdf'])
on conflict
(id) do
update
  set public = false,
      file_size_limit = 10485760,
      allowed_mime_types = excluded.allowed_mime_types;

-- Nama objek: <registration_id>/<uuid>.<ext>. Nama file asli tidak dipakai sebagai identitas (NFR-SEC-UPL-05).
-- Hanya admin ber-payment.read yang membaca; hanya admin ber-payment.verify yang mengunggah.
-- Tidak ada policy UPDATE/DELETE: bukti tidak bisa diubah atau dihapus dari klien.
create policy registration_proofs_select on storage.objects for
select to authenticated
using
(bucket_id = 'registration-proofs' and public.has_permission
('payment.read'));

create policy registration_proofs_insert on storage.objects for
insert to authenticated
  with check (
bucket_id
=
'registration-proofs'
and public.has_permission
('payment.verify')
    and name ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.(jpg|jpeg|png|pdf)$'
    and exists
(
      select 1
from public.event_registrations er
where er.id::text = (storage.foldername(name))
[1]
    )
  );

-- ===== Rate limit (SRS FR-PUB-008, Risiko "Spam pada inquiry publik") =====
-- Dipanggil dari Edge Function (service_role). Tabel tidak dapat diakses klien.
create table public.rate_limit_hits (
  id      bigint generated always as identity primary key,
  key     text not null,
  hit_at  timestamptz not null default now
()
);
create index rate_limit_hits_key_time_idx on public.rate_limit_hits
(key, hit_at);
alter table public.rate_limit_hits enable row level security;
revoke all on public.rate_limit_hits from anon, authenticated;

create or replace function public.rate_limit_consume
(p_key text, p_max integer, p_window interval)
returns boolean
language plpgsql
security definer
set search_path
= public
as $$
declare
  v_count integer;
begin
  -- Serialisasi per kunci agar dua permintaan bersamaan tidak lolos bersama
  perform pg_advisory_xact_lock
(hashtext
(p_key));
select count(*)
into v_count
from public.rate_limit_hits
where key = p_key and hit_at > now() - p_window;
if v_count >= p_max then
return false;
end
if;
  insert into public.rate_limit_hits
  (key)
values
  (p_key);
return true;
end;
$$;

create or replace function public.rate_limit_cleanup
()
returns integer
language plpgsql
security definer
set search_path
= public
as $$
declare
  v_deleted integer;
begin
  delete from public.rate_limit_hits where hit_at < now() - interval
  '1 day';
get diagnostics v_deleted = row_count;
return v_deleted;
end;
$$;

revoke execute on function public.rate_limit_consume
(text, integer, interval) from public, anon, authenticated;
grant  execute on function public.rate_limit_consume
(text, integer, interval) to service_role;
revoke execute on function public.rate_limit_cleanup
() from public, anon, authenticated;
grant  execute on function public.rate_limit_cleanup
() to service_role;

-- ===== Jadwal (pg_cron) =====
-- 01:00 UTC = 08:00 WIB. Auto-cancel H-7 dan pembersihan rate limit.
-- Jika pg_cron belum aktif, jadwal dibuat manual setelah extension diaktifkan di dashboard Supabase.
do $$
begin
  if exists (select 1
  from pg_available_extensions
  where name = 'pg_cron') then
  create schema
  if not exists extensions;
create extension
if not exists pg_cron
with schema extensions;
    perform cron.schedule
('auto-cancel-unpaid-h7', '0 1 * * *',
      $cmd$select public.auto_cancel_unpaid_registrations
();$cmd$);
    perform cron.schedule
('rate-limit-cleanup', '30 1 * * *',
      $cmd$select public.rate_limit_cleanup
();$cmd$);
  else
    raise notice 'pg_cron tidak tersedia; jadwalkan auto_cancel_unpaid_registrations() dan rate_limit_cleanup() secara manual';
end
if;
end;
$$;
