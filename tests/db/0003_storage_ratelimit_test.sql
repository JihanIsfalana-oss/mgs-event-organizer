create schema
if not exists test_harness;
grant usage on schema test_harness to public;
create or replace function test_harness.expect_fail
(stmt text, label text) returns void language plpgsql as $$
begin
  execute stmt;
  raise notice 'FAIL (seharusnya ditolak): %', label;
exception when others then raise notice 'PASS (ditolak %): % | %', sqlstate, label, sqlerrm;
end $$;
create or replace function test_harness.expect_ok
(stmt text, label text) returns void language plpgsql as $$
begin
  execute stmt;
  raise notice 'PASS: %', label;
exception when others then raise notice 'FAIL (seharusnya lolos %): % | %', sqlstate, label, sqlerrm;
end $$;
create or replace function test_harness.expect_count
(sel text, want integer, label text) returns void language plpgsql as $$
declare n integer;
begin
  execute 'select count(*) from ('
  || sel || ') t' into n;
if n = want then raise notice 'PASS (% baris): %', n, label; else raise notice 'FAIL (% baris, diharapkan %): %', n, want, label;
end
if;
exception when others then
if sqlstate = '42501' then raise notice 'PASS (ditolak 42501): % | %', label, sqlerrm;
  else raise notice 'FAIL (error %): % | %', sqlstate, label, sqlerrm;
end
if; end $$;

create or replace function test_harness.expect_rows
(stmt text, want integer, label text) returns void language plpgsql as $$
declare n integer;
begin
  execute stmt;
  get diagnostics n = row_count;
if n = want then raise notice 'PASS (% baris): %', n, label; else raise notice 'FAIL (% baris, diharapkan %): %', n, want, label;
end
if;
exception when others then
if sqlstate = '42501' then raise notice 'PASS (ditolak 42501): % | %', label, sqlerrm;
  else raise notice 'FAIL (error %): % | %', sqlstate, label, sqlerrm;
end
if; end $$;

-- Data dasar (maintainer)
reset role;
insert into auth.users
values
  ('a0000000-0000-0000-0000-000000000001'),
  ('a0000000-0000-0000-0000-000000000002'),
  ('a0000000-0000-0000-0000-000000000003');
insert into public.admin_profiles
  (id, full_name, email, role)
values
  ('a0000000-0000-0000-0000-000000000001', 'SA', 'sa@x', 'super_admin'),
  ('a0000000-0000-0000-0000-000000000002', 'BA1', 'ba1@x', 'basic_admin'),
  ('a0000000-0000-0000-0000-000000000003', 'BA2', 'ba2@x', 'basic_admin');
insert into public.admin_permissions
  (admin_id, permission_id, assigned_by)
select 'a0000000-0000-0000-0000-000000000003', id, 'a0000000-0000-0000-0000-000000000001'
from public.permissions
where permission_key = 'payment.read';
insert into public.venues
  (id, venue_name, address)
values
  ('11111111-1111-1111-1111-111111111111', 'Graha Arda', 'Jl. A');
insert into public.events
  (id,name,slug,start_date,end_date,loading_at,venue_id,category,quota,event_status,registration_deadline)
values
  ('33333333-3333-3333-3333-333333333301', 'Bazaar', 'bz',
   (now() at time zone 'Asia/Jakarta')::date + 30,
   (now() at time zone 'Asia/Jakarta')::date + 32,
   now() + interval '29 days',
   '11111111-1111-1111-1111-111111111111', 'bazaar', 10, 'published',
   now() + interval '20 days');
select set_config('test.reg_id', (select out_registration_id::text
  from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Ani','Ani','ani@x','1','beauty','d','a',null)), false);
select current_setting('test.reg_id') as rid;

select '===== Bucket =====' as info;
select id, public, file_size_limit, allowed_mime_types
from storage.buckets
where id = 'registration-proofs';

select '===== Storage =====' as info;
set role anon;
select test_harness.expect_count($q$select *
from storage.objects$q$, 0, 'anon tidak melihat objek bukti');
reset role;
-- objek contoh (maintainer)
insert into storage.objects
  (bucket_id, name, owner)
values
  ('registration-proofs', current_setting('test.reg_id') || '/11111111-2222-3333-4444-555555555555.pdf', null);
select test_harness.expect_count($q$select *
from storage.objects
where bucket_id = 'registration-proofs'
$q$, 1, 'maintainer melihat 1 objek (referensi)');

select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000003', false);
set role authenticated;
select test_harness.expect_count($q$select *
from storage.objects
where bucket_id = 'registration-proofs'
$q$, 1, 'BA2 (payment.read) melihat bukti');
select test_harness.expect_fail($q$insert
into storage.objects
(bucket_id, name) values
('registration-proofs', '$q$ || current_setting('test.reg_id') || $q$/aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee.pdf')$q$, 'BA2 (tanpa payment.verify) tidak dapat mengunggah');
reset role;

select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000001', false);
set role authenticated;
select test_harness.expect_ok($q$insert
into storage.objects
(bucket_id, name) values
('registration-proofs', '$q$ || current_setting('test.reg_id') || $q$/aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee.pdf')$q$, 'SA mengunggah dengan nama UUID dan folder registrasi valid');
select test_harness.expect_fail($q$insert
into storage.objects
(bucket_id, name) values
('registration-proofs', '$q$ || current_setting('test.reg_id') || $q$/bukti transfer.jpg')$q$, 'nama file asli ditolak (NFR-SEC-UPL-05)');
select test_harness.expect_fail($q$insert
into storage.objects
(bucket_id, name) values
('registration-proofs', '00000000-0000-0000-0000-000000000000/aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee.pdf')$q$, 'folder registrasi tidak dikenal ditolak');
select test_harness.expect_fail($q$insert
into storage.objects
(bucket_id, name) values
('registration-proofs', '$q$ || current_setting('test.reg_id') || $q$/aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee.exe')$q$, 'ekstensi tidak diizinkan ditolak');
select test_harness.expect_fail($q$insert
into storage.objects
(bucket_id, name) values
('avatars', 'x/y.png')$q$, 'bucket lain tidak diizinkan oleh policy');
select test_harness.expect_count($q$select *
from storage.objects$q$, 2, 'SA melihat 2 objek');
select test_harness.expect_rows($q$delete
from storage.objects
where bucket_id = 'registration-proofs'
$q$, 0, 'tidak ada yang dapat menghapus bukti dari klien');
reset role;

select '===== Rate limit =====' as info;
select public.rate_limit_consume('ip:1.2.3.4:inquiry', 2, interval '1 hour'
) as hit1,
       public.rate_limit_consume
('ip:1.2.3.4:inquiry', 2, interval '1 hour') as hit2,
       public.rate_limit_consume
('ip:1.2.3.4:inquiry', 2, interval '1 hour') as hit3_harus_false,
       public.rate_limit_consume
('ip:5.6.7.8:inquiry', 2, interval '1 hour') as kunci_lain_tetap_boleh;
set role anon;
select test_harness.expect_fail($q$select
public.rate_limit_consume
('x', 1, interval '1 hour')$q$, 'anon tidak dapat memanggil rate_limit_consume');
select test_harness.expect_count($q$select *
from public.rate_limit_hits$q$, 0, 'anon tidak dapat membaca rate_limit_hits');
reset role;

select '===== Jadwal =====' as info;
select 'pg_cron tersedia? ' || (exists
(select 1
from pg_available_extensions
where name='pg_cron')
)::text as info;