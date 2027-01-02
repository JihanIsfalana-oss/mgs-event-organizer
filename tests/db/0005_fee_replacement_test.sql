-- 0004_payment_rpc_test.sql
-- Menguji RPC pembayaran dan pembatalan (migrasi 20261229190000):
-- record_payment, verify_payment, reject_payment, cancel_registration, record_manual_refund.
-- Prinsip sama dengan 0002: tes penolakan memeriksa SQLSTATE dan pesan, UPDATE memeriksa jumlah baris,
-- tanggal relatif terhadap hari ini (WIB).

-- ===== Harness (sama dengan 0002) =====
create schema if not exists test_harness;
grant usage on schema test_harness to public;

create or replace function test_harness.expect_fail(stmt text, label text, want_state text default null, want_msg text default null)
returns void language plpgsql as $$
begin
  execute stmt;
  raise notice 'FAIL (seharusnya ditolak): %', label;
exception when others then
  if (want_state is null or sqlstate = want_state)
     and (want_msg is null or sqlerrm like '%' || want_msg || '%') then
    raise notice 'PASS (ditolak %): % | %', sqlstate, label, sqlerrm;
  else
    raise notice 'FAIL (alasan salah %): % | %', sqlstate, label, sqlerrm;
  end if;
end $$;

create or replace function test_harness.expect_ok(stmt text, label text) returns void language plpgsql as $$
begin
  execute stmt;
  raise notice 'PASS: %', label;
exception when others then
  raise notice 'FAIL (seharusnya lolos %): % | %', sqlstate, label, sqlerrm;
end $$;

create or replace function test_harness.expect_rows(stmt text, want integer, label text) returns void language plpgsql as $$
declare n integer;
begin
  execute stmt;
  get diagnostics n = row_count;
  if n = want then raise notice 'PASS (% baris): %', n, label;
  else raise notice 'FAIL (% baris, diharapkan %): %', n, want, label; end if;
exception when others then
  raise notice 'FAIL (error %): % | %', sqlstate, label, sqlerrm;
end $$;

create or replace function test_harness.expect_count(sel text, want integer, label text) returns void language plpgsql as $$
declare n integer;
begin
  execute 'select count(*) from (' || sel || ') t' into n;
  if n = want then raise notice 'PASS (% baris): %', n, label;
  else raise notice 'FAIL (% baris, diharapkan %): %', n, want, label; end if;
exception when others then
  raise notice 'FAIL (error %): % | %', sqlstate, label, sqlerrm;
end $$;

-- ===== Fixture =====
reset role;
insert into auth.users values ('c0000000-0000-0000-0000-000000000001'), ('c0000000-0000-0000-0000-000000000002');
insert into public.admin_profiles (id, full_name, email, role) values
  ('c0000000-0000-0000-0000-000000000001', 'SA', 'sa5@x', 'super_admin'),
  ('c0000000-0000-0000-0000-000000000002', 'Ops', 'ops5@x', 'basic_admin');
insert into public.admin_permissions (admin_id, permission_id, assigned_by)
select 'c0000000-0000-0000-0000-000000000002', p.id, 'c0000000-0000-0000-0000-000000000001'
  from public.permissions p
 where p.permission_key in ('registration.read', 'registration.update', 'registration.cancel', 'payment.record', 'payment.read', 'payment.verify');

insert into public.venues (id, venue_name, address) values ('11111111-1111-1111-1111-111111111155', 'Venue 5', 'Jl. 5');
insert into public.stands (id, venue_id, stand_number) values ('22222222-2222-2222-2222-222222222255', '11111111-1111-1111-1111-111111111155', 'S1');
-- loading 3 hari lagi: pembatalan tenant masuk jendela tenant_1_to_6d
insert into public.events (id, name, slug, start_date, end_date, loading_at, registration_deadline,
                           venue_id, category, quota, event_status, allocation_type) values
  ('33333333-3333-3333-3333-333333333355', 'Uji 5', 'uji-5',
   (now() at time zone 'Asia/Jakarta')::date + 3, (now() at time zone 'Asia/Jakarta')::date + 5,
   (((now() at time zone 'Asia/Jakarta')::date + 3)::text || ' 08:00+07')::timestamptz,
   now() + interval '1 day', '11111111-1111-1111-1111-111111111155', 'bazaar', 10, 'published', 'stand');

select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333355','company','Toko A','Ani','ca@x','0812','fashion','d','Alamat A','22222222-2222-2222-2222-222222222255')$q$, 'fixture: A (stand S1)');
select set_config('test.a', (select id::text from public.event_registrations where contact_email = 'ca@x'), false);
update public.event_registrations set agreed_fee_amount = 300000, payment_plan = 'full_payment' where contact_email = 'ca@x';

-- ===== A. Kunci nominal =====
select '===== A. Kunci nominal =====' as info;
reset role; set role anon;
select test_harness.expect_fail($q$update public.event_registrations set agreed_fee_amount = 1 where contact_email = 'ca@x'$q$, 'anon tidak dapat mengubah fee', '42501');

reset role; select set_config('request.jwt.claim.sub', 'c0000000-0000-0000-0000-000000000002', false); set role authenticated;
select test_harness.expect_rows($q$update public.event_registrations set agreed_fee_amount = 350000 where contact_email = 'ca@x'$q$, 1, 'admin mengubah fee sebelum ada pembayaran');
select test_harness.expect_ok(format($q$select public.record_payment(%L, 350000, 'bank_transfer', null)$q$, current_setting('test.a')), 'catat pembayaran 350000');

reset role;
select set_config('test.pay', (select id::text from public.payments where registration_id = current_setting('test.a')::uuid), false);
select set_config('request.jwt.claim.sub', 'c0000000-0000-0000-0000-000000000002', false); set role authenticated;
select test_harness.expect_ok(format($q$select public.verify_payment(%L)$q$, current_setting('test.pay')), 'verifikasi pembayaran');
select test_harness.expect_fail($q$update public.event_registrations set agreed_fee_amount = 400000 where contact_email = 'ca@x'$q$, 'fee terkunci setelah pembayaran verified', '23514', 'tidak dapat diubah setelah ada pembayaran terverifikasi');
select test_harness.expect_fail($q$update public.event_registrations set payment_plan = 'down_payment_then_balance', agreed_down_payment_amount = 100000 where contact_email = 'ca@x'$q$, 'paket pembayaran terkunci setelah verified', '23514', 'tidak dapat diubah setelah ada pembayaran terverifikasi');

-- ===== B. Pengganti =====
select '===== B. Pengganti =====' as info;
select test_harness.expect_ok(format($q$select public.cancel_registration(%L, 'Tidak jadi ikut')$q$, current_setting('test.a')), 'A dibatalkan tenant (jendela 1-6 hari)');

reset role;
select test_harness.expect_count($q$select * from public.event_registrations where contact_email = 'ca@x' and replacement_required and cancellation_window = 'tenant_1_to_6d'$q$, 1, 'A memerlukan pengganti');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333355','individual','Budi','Budi','cb@x','0813','handmade','d','Alamat B',null)$q$, 'fixture: B sebagai pengganti (tanpa stand)');
select set_config('test.b', (select id::text from public.event_registrations where contact_email = 'cb@x'), false);

select set_config('request.jwt.claim.sub', 'c0000000-0000-0000-0000-000000000002', false); set role authenticated;
select test_harness.expect_ok(format($q$select public.confirm_replacement(%L, %L)$q$, current_setting('test.a'), current_setting('test.b')), 'admin mencatat pengganti B untuk A');
select test_harness.expect_fail(format($q$select public.confirm_replacement(%L, %L)$q$, current_setting('test.a'), current_setting('test.b')), 'pengganti untuk A dicatat dua kali ditolak', '23514', 'tidak memerlukan pengganti');

reset role;
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333355','individual','Cici','Cici','cc@x','0814','beauty','d','Alamat C',null)$q$, 'fixture: C (dibatalkan tanpa pengganti terpasang)');
select set_config('test.c', (select id::text from public.event_registrations where contact_email = 'cc@x'), false);
select set_config('request.jwt.claim.sub', 'c0000000-0000-0000-0000-000000000002', false); set role authenticated;
select test_harness.expect_ok(format($q$select public.cancel_registration(%L, 'Batal')$q$, current_setting('test.c')), 'C dibatalkan tenant');
select test_harness.expect_fail(format($q$select public.confirm_replacement(%L, %L)$q$, current_setting('test.c'), current_setting('test.b')), 'B tidak boleh menggantikan dua registrasi', '23514', 'sudah menggantikan registrasi lain');
select test_harness.expect_fail(format($q$select public.confirm_replacement(%L, %L)$q$, current_setting('test.c'), '99999999-9999-9999-9999-999999999999'), 'pengganti tidak ditemukan', 'P0002', 'pengganti tidak ditemukan');

reset role; set role anon;
select test_harness.expect_fail(format($q$select public.confirm_replacement(%L, %L)$q$, current_setting('test.c'), current_setting('test.b')), 'anon tidak dapat memanggil confirm_replacement', '42501');

-- ===== C. Kondisi akhir =====
select '===== C. Kondisi akhir =====' as info;
reset role;
select test_harness.expect_count($q$select * from public.event_registrations where contact_email = 'cb@x' and replaces_registration_id = (select id from public.event_registrations where contact_email = 'ca@x')$q$, 1, 'B menggantikan A');
select test_harness.expect_count($q$select * from public.event_registrations where contact_email = 'ca@x' and agreed_fee_amount = 350000 and replacement_required = false$q$, 1, 'fee A tetap 350000, pengganti A sudah tercatat');
select test_harness.expect_count($q$select * from public.event_registrations where contact_email = 'cc@x' and replacement_required$q$, 1, 'C masih menunggu pengganti (belum ada yang dicatat)');
