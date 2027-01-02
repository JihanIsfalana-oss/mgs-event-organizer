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

-- ===== Fixture (sebagai postgres = maintainer) =====
reset role;
select set_config('test.today', (now() at time zone 'Asia/Jakarta')::date::text, false);

insert into auth.users values
  ('a0000000-0000-0000-0000-000000000001'),
  ('a0000000-0000-0000-0000-000000000002'),
  ('a0000000-0000-0000-0000-000000000003'),
  ('a0000000-0000-0000-0000-000000000004'),
  ('a0000000-0000-0000-0000-000000000005'),
  ('a0000000-0000-0000-0000-000000000006'),
  ('a0000000-0000-0000-0000-000000000007');
insert into public.admin_profiles (id, full_name, email, role) values
  ('a0000000-0000-0000-0000-000000000001', 'Super Admin', 'sa@x', 'super_admin'),
  ('a0000000-0000-0000-0000-000000000002', 'Rec', 'rec@x', 'basic_admin'),
  ('a0000000-0000-0000-0000-000000000003', 'Ver', 'ver@x', 'basic_admin'),
  ('a0000000-0000-0000-0000-000000000004', 'Rej', 'rej@x', 'basic_admin'),
  ('a0000000-0000-0000-0000-000000000005', 'Can', 'can@x', 'basic_admin'),
  ('a0000000-0000-0000-0000-000000000006', 'Ref', 'ref@x', 'basic_admin'),
  ('a0000000-0000-0000-0000-000000000007', 'None', 'none@x', 'basic_admin');

-- Satu permission per peran. Admin tanpa permission (None) dipakai untuk tes penolakan.
insert into public.admin_permissions (admin_id, permission_id, assigned_by)
select v.admin_id::uuid, p.id, 'a0000000-0000-0000-0000-000000000001'
  from (values
        ('a0000000-0000-0000-0000-000000000002', 'payment.record'),
    ('a0000000-0000-0000-0000-000000000002', 'payment.read'),
    ('a0000000-0000-0000-0000-000000000003', 'payment.verify'),
    ('a0000000-0000-0000-0000-000000000003', 'payment.read'),
    ('a0000000-0000-0000-0000-000000000004', 'payment.reject'),
    ('a0000000-0000-0000-0000-000000000005', 'registration.cancel'),
    ('a0000000-0000-0000-0000-000000000006', 'payment.refund')
  ) as v(admin_id, perm_key)
  join public.permissions p on p.permission_key = v.perm_key;

insert into public.venues (id, venue_name, address) values
  ('11111111-1111-1111-1111-111111111111', 'Graha Arda', 'Jl. A');
insert into public.stands (id, venue_id, stand_number) values
  ('22222222-2222-2222-2222-222222222201', '11111111-1111-1111-1111-111111111111', 'A1'),
  ('22222222-2222-2222-2222-222222222202', '11111111-1111-1111-1111-111111111111', 'A2');

-- E1: loading 10 hari lagi (jendela tenant_over_7d). E2: loading 3 hari lagi (tenant_1_to_6d).
-- E3: loading hari ini (pembatalan ditolak).
insert into public.events (id, name, slug, start_date, end_date, loading_at, registration_deadline,
                           venue_id, category, quota, event_status, allocation_type) values
  ('33333333-3333-3333-3333-333333333301', 'Uji E1', 'uji-e1',
   current_setting('test.today')::date + 10, current_setting('test.today')::date + 12,
   ((current_setting('test.today')::date + 10)::text || ' 08:00+07')::timestamptz,
   now() + interval '5 days', '11111111-1111-1111-1111-111111111111', 'bazaar', 50, 'published', 'stand'),
  ('33333333-3333-3333-3333-333333333302', 'Uji E2', 'uji-e2',
   current_setting('test.today')::date + 3, current_setting('test.today')::date + 5,
   ((current_setting('test.today')::date + 3)::text || ' 08:00+07')::timestamptz,
   now() + interval '1 day', '11111111-1111-1111-1111-111111111111', 'bazaar', 50, 'published', 'stand'),
  ('33333333-3333-3333-3333-333333333303', 'Uji E3', 'uji-e3',
   current_setting('test.today')::date, current_setting('test.today')::date + 2,
   ((current_setting('test.today')::date)::text || ' 08:00+07')::timestamptz,
   now() + interval '1 day', '11111111-1111-1111-1111-111111111111', 'bazaar', 50, 'published', 'quota');

-- Registrasi lewat fungsi server, dibungkus agar error mentah tidak lolos diam-diam
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','company','Toko A','Ani','r1@x','0812','fashion','d','Alamat A','22222222-2222-2222-2222-222222222201')$q$, 'fixture: R1 (E1, stand A1)');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Budi','Budi','r2@x','0813','handmade','d','Alamat B',null)$q$, 'fixture: R2 (E1, DP)');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333302','individual','Cici','Cici','r3@x','0814','beauty','d','Alamat C','22222222-2222-2222-2222-222222222202')$q$, 'fixture: R3 (E2, stand A2)');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333303','individual','Dedi','Dedi','r4@x','0815','beauty','d','Alamat D',null)$q$, 'fixture: R4 (E3, hari loading)');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Eka','Eka','r5@x','0816','beauty','d','Alamat E',null)$q$, 'fixture: R5 (E1, tanpa nominal)');

select set_config('test.r1', (select id::text from public.event_registrations where contact_email = 'r1@x'), false);
select set_config('test.r2', (select id::text from public.event_registrations where contact_email = 'r2@x'), false);
select set_config('test.r3', (select id::text from public.event_registrations where contact_email = 'r3@x'), false);
select set_config('test.r4', (select id::text from public.event_registrations where contact_email = 'r4@x'), false);
select set_config('test.r5', (select id::text from public.event_registrations where contact_email = 'r5@x'), false);

-- Nominal kesepakatan (FR-PAY-001). R5 sengaja tanpa nominal.
update public.event_registrations set agreed_fee_amount = 400000, payment_plan = 'full_payment' where contact_email = 'r1@x';
update public.event_registrations set agreed_fee_amount = 500000, payment_plan = 'down_payment_then_balance', agreed_down_payment_amount = 200000 where contact_email = 'r2@x';
update public.event_registrations set agreed_fee_amount = 300000, payment_plan = 'full_payment' where contact_email = 'r3@x';
update public.event_registrations set agreed_fee_amount = 300000, payment_plan = 'full_payment' where contact_email = 'r4@x';

select test_harness.expect_count($q$select * from public.events$q$, 3, 'fixture: tiga event ada');
select test_harness.expect_count($q$select * from public.event_registrations$q$, 5, 'fixture: lima registrasi ada');

-- ===== A. Permission dan jalur langsung =====
select '===== A. Permission dan jalur langsung =====' as info;
reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000007', false); set role authenticated;
select test_harness.expect_fail(format($q$select public.record_payment(%L, 100000, 'cash', null)$q$, current_setting('test.r1')),
  'tanpa payment.record: record_payment ditolak', '42501', 'tidak berwenang');

reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000002', false); set role authenticated;
select test_harness.expect_fail(format($q$insert into public.payments (registration_id, amount, payment_method) values (%L, 100000, 'cash')$q$, current_setting('test.r1')),
  'payment.record saja tidak dapat insert pembayaran langsung (RLS)', '42501', 'row-level security');

-- ===== B. record_payment =====
select '===== B. record_payment =====' as info;
select test_harness.expect_fail(format($q$select public.record_payment(%L, 100000, 'cash', null)$q$, current_setting('test.r5')),
  'R5 tanpa nominal kesepakatan ditolak', '23514', 'nominal kesepakatan belum dicatat');
select test_harness.expect_fail(format($q$select public.record_payment(%L, 0, 'cash', null)$q$, current_setting('test.r1')),
  'nominal nol ditolak', '23514', 'harus lebih dari nol');
select test_harness.expect_ok(format($q$select public.record_payment(%L, 400000, 'bank_transfer', 'bukti-r1.pdf')$q$, current_setting('test.r1')),
  'R1 lunas penuh: catat pembayaran');
select test_harness.expect_ok(format($q$select public.record_payment(%L, 200000, 'bank_transfer', null)$q$, current_setting('test.r2')),
  'R2 DP: catat pembayaran');
select test_harness.expect_ok(format($q$select public.record_payment(%L, 300000, 'cash', null)$q$, current_setting('test.r4')),
  'R4: catat pembayaran pertama (akan ditolak)');

reset role;
select set_config('test.pay1', (select id::text from public.payments where registration_id = current_setting('test.r1')::uuid), false);
select set_config('test.pay2', (select id::text from public.payments where registration_id = current_setting('test.r2')::uuid), false);
select set_config('test.pay4a', (select id::text from public.payments where registration_id = current_setting('test.r4')::uuid), false);

-- ===== C. verify_payment dan reject_payment =====
select '===== C. verify_payment dan reject_payment =====' as info;
reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000002', false); set role authenticated;
select test_harness.expect_fail(format($q$select public.verify_payment(%L)$q$, current_setting('test.pay1')),
  'tanpa payment.verify: verify_payment ditolak', '42501', 'tidak berwenang');

reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000003', false); set role authenticated;
select test_harness.expect_ok(format($q$select public.verify_payment(%L)$q$, current_setting('test.pay1')),
  'R1: verifikasi pembayaran lunas');
select test_harness.expect_fail(format($q$select public.verify_payment(%L)$q$, current_setting('test.pay1')),
  'verifikasi ulang ditolak (bukan submitted)', '23514', 'hanya dapat diverifikasi dari status submitted');
select test_harness.expect_ok(format($q$select public.verify_payment(%L)$q$, current_setting('test.pay2')),
  'R2 DP: verifikasi pembayaran');

reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000004', false); set role authenticated;
select test_harness.expect_fail(format($q$select public.reject_payment(%L, '')$q$, current_setting('test.pay4a')),
  'penolakan tanpa alasan ditolak', '23514', 'alasan penolakan wajib diisi');
select test_harness.expect_ok(format($q$select public.reject_payment(%L, 'bukti buram')$q$, current_setting('test.pay4a')),
  'R4: tolak pembayaran dengan alasan');
select test_harness.expect_fail(format($q$select public.reject_payment(%L, 'bukti buram')$q$, current_setting('test.pay4a')),
  'tolak ulang ditolak (bukan submitted)', '23514', 'hanya dapat ditolak dari status submitted');

reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000002', false); set role authenticated;
select test_harness.expect_fail(format($q$select public.reject_payment(%L, 'x')$q$, current_setting('test.pay4a')),
  'tanpa payment.reject: reject_payment ditolak', '42501', 'tidak berwenang');
select test_harness.expect_ok(format($q$select public.record_payment(%L, 300000, 'bank_transfer', 'bukti-r4-2.pdf')$q$, current_setting('test.r4')),
  'R4: catat ulang setelah penolakan');

reset role;
select set_config('test.pay4b', (select id::text from public.payments where registration_id = current_setting('test.r4')::uuid and payment_status = 'submitted'), false);

-- ===== D. Jalur langsung ke payments =====
select '===== D. Jalur langsung ke payments =====' as info;
reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000002', false); set role authenticated;
select test_harness.expect_rows(format($q$update public.payments set payment_status = 'verified' where id = %L$q$, current_setting('test.pay4b')),
  0, 'payment.record tidak dapat mengubah status pembayaran langsung (RLS)');

-- KNOWN GAP (tahap 2): verifikasi langsung ke payments tanpa RPC. Update dibatalkan lagi (rollback).
-- Nol baris dicatat sebagai FAIL, karena itu berarti baris tidak terlihat dan tes tidak meaningful.
reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000003', false); set role authenticated;
do $$
declare n integer;
begin
  update public.payments
     set payment_status = 'verified', verified_by = auth.uid(), verified_at = now()
   where id = current_setting('test.pay4b')::uuid;
  get diagnostics n = row_count;
  if n = 0 then
    raise notice 'FAIL (KNOWN GAP tidak dapat diuji: baris tidak terlihat, periksa payment.read)';
  else
    raise notice 'KNOWN GAP (tahap 2): verifikasi langsung ke payments tanpa RPC, baris terdampak=%. Setelah tahap 2, ganti menjadi expect_fail.', n;
  end if;
  raise exception 'rollback_known_gap';
exception when others then
  if sqlerrm <> 'rollback_known_gap' then
    raise notice 'KNOWN GAP (tahap 2) tertutup: % | %', sqlstate, sqlerrm;
  end if;
end
$$;

-- ===== E. cancel_registration =====
select '===== E. cancel_registration =====' as info;
reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000007', false); set role authenticated;
select test_harness.expect_fail(format($q$select public.cancel_registration(%L, 'x')$q$, current_setting('test.r1')),
  'tanpa registration.cancel: cancel_registration ditolak', '42501', 'tidak berwenang');

reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000005', false); set role authenticated;
select test_harness.expect_fail(format($q$select public.cancel_registration(%L, '')$q$, current_setting('test.r1')),
  'pembatalan tanpa alasan ditolak', '23514', 'alasan pembatalan wajib diisi');
select test_harness.expect_fail(format($q$select public.cancel_registration(%L, 'Batal')$q$, current_setting('test.r4')),
  'pembatalan pada hari loading ditolak', '23514', 'pembatalan pada hari loading atau setelahnya');
select test_harness.expect_ok(format($q$select public.cancel_registration(%L, 'Tidak jadi ikut')$q$, current_setting('test.r3')),
  'R3 (loading 3 hari lagi): pembatalan dalam jendela 1 sampai 6 hari');
select test_harness.expect_ok(format($q$select public.cancel_registration(%L, 'Batal')$q$, current_setting('test.r5')),
  'R5 (loading 10 hari lagi): pembatalan tujuh hari atau lebih');
select test_harness.expect_fail(format($q$select public.cancel_registration(%L, 'Batal lagi')$q$, current_setting('test.r5')),
  'pembatalan ulang ditolak', '23514', 'tidak dapat dibatalkan');

-- ===== F. record_manual_refund =====
select '===== F. record_manual_refund =====' as info;
reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000002', false); set role authenticated;
select test_harness.expect_fail(format($q$select public.record_manual_refund(%L, 400000, 'x', now(), null)$q$, current_setting('test.r1')),
  'tanpa payment.refund: refund ditolak', '42501', 'tidak berwenang');

reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000006', false); set role authenticated;
select test_harness.expect_fail(format($q$select public.record_manual_refund(%L, 400000, 'event dibatalkan', now(), null)$q$, current_setting('test.r1')),
  'refund ditolak jika event belum dibatalkan penyelenggara', '23514', 'event yang dibatalkan oleh penyelenggara');

-- Penyelenggara membatalkan E1 (published -> cancelled, transisi yang diizinkan)
reset role;
select test_harness.expect_rows($q$update public.events set event_status = 'cancelled' where id = '33333333-3333-3333-3333-333333333301'$q$, 1, 'E1 dibatalkan penyelenggara');

reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000006', false); set role authenticated;
select test_harness.expect_fail(format($q$select public.record_manual_refund(%L, 500000, 'Batal', now(), null)$q$, current_setting('test.r1')),
  'refund melebihi pembayaran terverifikasi ditolak', '23514', 'melebihi pembayaran');
select test_harness.expect_fail(format($q$select public.record_manual_refund(%L, 0, 'Batal', now(), null)$q$, current_setting('test.r1')),
  'nominal refund nol ditolak', '23514', 'harus lebih dari nol');
select test_harness.expect_fail(format($q$select public.record_manual_refund(%L, 400000, '', now(), null)$q$, current_setting('test.r1')),
  'refund tanpa alasan ditolak', '23514', 'alasan refund wajib diisi');
select test_harness.expect_ok(format($q$select public.record_manual_refund(%L, 400000, 'Event dibatalkan penyelenggara', now(), null)$q$, current_setting('test.r1')),
  'R1: refund penuh 400000 setelah event dibatalkan');
select test_harness.expect_fail(format($q$select public.record_manual_refund(%L, 1, 'Batal', now(), null)$q$, current_setting('test.r1')),
  'refund setelah total tercapai ditolak', '23514', 'melebihi pembayaran');
select test_harness.expect_fail(format($q$select public.record_manual_refund(%L, 100, 'Batal', now(), null)$q$, current_setting('test.r5')),
  'R5 tanpa pembayaran terverifikasi: refund ditolak', '23514', 'melebihi pembayaran');
select test_harness.expect_ok(format($q$select public.record_manual_refund(%L, 200000, 'Event dibatalkan penyelenggara', now(), null)$q$, current_setting('test.r2')),
  'R2 DP: refund 200000 setelah event dibatalkan');

-- ===== G. Kondisi akhir (kontrol positif, sebagai postgres) =====
select '===== G. Kondisi akhir =====' as info;
reset role;
select test_harness.expect_count(format($q$select * from public.payment_status_history where payment_id = %L$q$, current_setting('test.pay1')),
  3, 'riwayat R1: pending, submitted, verified');
select test_harness.expect_count(format($q$select * from public.payments where id = %L and payment_status = 'verified' and verified_by = 'a0000000-0000-0000-0000-000000000003'$q$, current_setting('test.pay1')),
  1, 'pay1 terverifikasi oleh VER');
select test_harness.expect_count(format($q$select * from public.event_registrations where id = %L and registration_status = 'confirmed' and stand_allocation_status = 'allocated'$q$, current_setting('test.r1')),
  1, 'R1 confirmed dan stand A1 allocated');
select test_harness.expect_count(format($q$select * from public.event_registrations where id = %L and registration_status = 'confirmed'$q$, current_setting('test.r2')),
  1, 'R2 confirmed (mengikuti asumsi SRS 8.6 harfiah, lihat catatan)');
select test_harness.expect_count(format($q$select * from public.event_registrations where id = %L and registration_status = 'cancelled' and cancellation_window = 'tenant_1_to_6d' and replacement_required and stand_allocation_status = 'released'$q$, current_setting('test.r3')),
  1, 'R3 cancelled: tenant_1_to_6d, wajib pengganti, stand A2 released');
select test_harness.expect_count(format($q$select * from public.event_registrations where id = %L and registration_status = 'cancelled' and cancellation_window = 'tenant_over_7d' and replacement_required = false$q$, current_setting('test.r5')),
  1, 'R5 cancelled: tenant_over_7d, tanpa pengganti');
select test_harness.expect_count(format($q$select * from public.event_registrations where id = %L and registration_status = 'awaiting_payment'$q$, current_setting('test.r4')),
  1, 'R4 tetap awaiting_payment setelah penolakan');
select test_harness.expect_count(format($q$select * from public.payments where id = %L and payment_status = 'rejected'$q$, current_setting('test.pay4a')),
  1, 'pembayaran pertama R4 berstatus rejected');
select test_harness.expect_count(format($q$select * from public.payments where id = %L and payment_status = 'submitted'$q$, current_setting('test.pay4b')),
  1, 'pembayaran kedua R4 tetap submitted (KNOWN GAP dibatalkan)');
select test_harness.expect_count(format($q$select * from public.payment_refunds where registration_id = %L$q$, current_setting('test.r1')),
  1, 'refund R1 tercatat satu kali');
select test_harness.expect_count(format($q$select * from public.payment_refunds where registration_id = %L$q$, current_setting('test.r2')),
  1, 'refund R2 tercatat satu kali');