-- 0002_rls_test.sql (diperbaiki)
-- Prinsip: tes penolakan memeriksa SQLSTATE dan pesan, UPDATE memeriksa jumlah baris,
-- tidak ada error mentah yang lolos, dan semua tanggal relatif terhadap now() agar tidak kadaluarsa.

-- ===== Harness =====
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

create or replace function test_harness.expect_value(stmt text, want integer, label text) returns void language plpgsql as $$
declare n integer;
begin
  execute stmt into n;
  if n = want then raise notice 'PASS (%): %', n, label;
  else raise notice 'FAIL (% diharapkan %): %', n, want, label; end if;
exception when others then
  raise notice 'FAIL (error %): % | %', sqlstate, label, sqlerrm;
end $$;

-- ===== Data dasar (sebagai postgres = maintainer) =====
reset role;
-- Tanggal loading relatif: L = besok + 11 hari. Semua tes memakai L, bukan tanggal tetap.
select set_config('test.L', ((now() at time zone 'Asia/Jakarta')::date + 12)::text, false);

insert into auth.users values
  ('a0000000-0000-0000-0000-000000000001'),
  ('a0000000-0000-0000-0000-000000000002'),
  ('a0000000-0000-0000-0000-000000000003');
insert into public.admin_profiles (id, full_name, email, role) values
  ('a0000000-0000-0000-0000-000000000001', 'Super Admin', 'sa@x', 'super_admin'),
  ('a0000000-0000-0000-0000-000000000002', 'Basic 1', 'ba1@x', 'basic_admin'),
  ('a0000000-0000-0000-0000-000000000003', 'Basic 2', 'ba2@x', 'basic_admin');
insert into public.admin_permissions (admin_id, permission_id, assigned_by)
select 'a0000000-0000-0000-0000-000000000002', id, 'a0000000-0000-0000-0000-000000000001'
  from public.permissions where permission_key in ('event.read', 'dashboard.read');

insert into public.venues (id, venue_name, address) values
  ('11111111-1111-1111-1111-111111111111', 'Graha Arda', 'Jl. A'),
  ('11111111-1111-1111-1111-111111111112', 'Wisma Tugu', 'Jl. B');
insert into public.stands (id, venue_id, stand_number) values
  ('22222222-2222-2222-2222-222222222201', '11111111-1111-1111-1111-111111111111', 'A1'),
  ('22222222-2222-2222-2222-222222222202', '11111111-1111-1111-1111-111111111111', 'A2'),
  ('22222222-2222-2222-2222-222222222203', '11111111-1111-1111-1111-111111111112', 'B1');

-- bz-jan: published, loading = start (boleh sama, butir 36), deadline 7 hari dari sekarang.
-- bz-draft: draft, dipublikasikan di bagian D.
insert into public.events (id, name, slug, start_date, end_date, loading_at, registration_deadline,
                           venue_id, category, quota, event_status) values
  ('33333333-3333-3333-3333-333333333301', 'Bazaar Januari', 'bz-jan',
   current_setting('test.L')::date, current_setting('test.L')::date + 2,
   ((current_setting('test.L')::date)::text || ' 08:00+07')::timestamptz,
   now() + interval '7 days',
   '11111111-1111-1111-1111-111111111111', 'bazaar', 10, 'published'),
  ('33333333-3333-3333-3333-333333333302', 'Bazaar Draft', 'bz-draft',
   current_setting('test.L')::date + 20, current_setting('test.L')::date + 22,
   ((current_setting('test.L')::date + 20)::text || ' 08:00+07')::timestamptz,
   now() + interval '30 days',
   '11111111-1111-1111-1111-111111111111', 'bazaar', 10, 'draft');

-- Pendaftaran lewat fungsi (server), dibungkus agar error mentah tidak lolos diam-diam
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','company','Toko A','Ani','a@x','0812','fashion','desc','Alamat A','22222222-2222-2222-2222-222222222201')$q$, 'fixture: registrasi a@x');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Budi','Budi','b@x','0813','handmade','desc','Alamat B',null)$q$, 'fixture: registrasi b@x');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Cici','Cici','c@x','0814','beauty','desc','Alamat C','22222222-2222-2222-2222-222222222202')$q$, 'fixture: registrasi c@x');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Dedi','Dedi','d@x','0815','beauty','desc','Alamat D',null)$q$, 'fixture: registrasi d@x');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Eka','Eka','e@x','0816','beauty','desc','Alamat E',null)$q$, 'fixture: registrasi e@x');

select set_config('test.rid_a', (select id::text from public.event_registrations where contact_email = 'a@x'), false);
select set_config('test.code_a', (select registration_code from public.event_registrations where contact_email = 'a@x'), false);

-- Negosiasi tagihan (diisi admin setelah WA, FR-PAY-001)
update public.event_registrations set agreed_fee_amount = 1000000, payment_plan = 'down_payment_then_balance', agreed_down_payment_amount = 500000 where contact_email = 'a@x';
update public.event_registrations set agreed_fee_amount = null where contact_email = 'b@x';
update public.event_registrations set agreed_fee_amount = 300000, payment_plan = 'full_payment' where contact_email in ('c@x','d@x');
update public.event_registrations set agreed_fee_amount = 300000, payment_plan = 'full_payment' where contact_email = 'e@x';

-- Pembayaran terverifikasi (maintainer)
insert into public.payments (registration_id, amount, payment_method, payment_status, verified_by, verified_at)
select id, 200000, 'bank_transfer', 'pending', null, null from public.event_registrations where contact_email = 'a@x';
update public.payments set payment_status = 'submitted' where payment_status = 'pending';
update public.payments set payment_status = 'verified', verified_by = 'a0000000-0000-0000-0000-000000000001', verified_at = now() where payment_status = 'submitted';
insert into public.payments (registration_id, amount, payment_method, payment_status, verified_by, verified_at)
select id, 300000, 'cash', 'pending', null, null from public.event_registrations where contact_email = 'e@x';
update public.payments set payment_status = 'submitted' where registration_id in (select id from public.event_registrations where contact_email = 'e@x');
update public.payments set payment_status = 'verified', verified_by = 'a0000000-0000-0000-0000-000000000001', verified_at = now() where registration_id in (select id from public.event_registrations where contact_email = 'e@x');

-- Kontrol positif: fixture harus terbentuk sebelum tes apa pun
select test_harness.expect_count($q$select * from public.event_registrations$q$, 5, 'fixture: lima registrasi ada');
select test_harness.expect_count($q$select * from public.events$q$, 2, 'fixture: dua event ada');

-- ===== A. Anon (publik) =====
select '===== A. Anon (publik) =====' as info;
set role anon;
select test_harness.expect_count($q$select * from public.events$q$, 1, 'anon hanya melihat event published/closed');
select test_harness.expect_fail($q$select * from public.event_registrations$q$, 'anon tidak melihat pendaftaran', '42501');
select test_harness.expect_fail($q$select * from public.tenants$q$, 'anon tidak melihat tenant', '42501');
select test_harness.expect_fail($q$select * from public.stands$q$, 'anon tidak melihat stand', '42501');
select test_harness.expect_fail($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','X','X','x@x','1','beauty','d','a',null)$q$, 'anon tidak boleh memanggil create_registration langsung', '42501');
select test_harness.expect_fail($q$insert into public.inquiries (name, subject, message, email) values ('X','s','m','x@x')$q$, 'anon tidak boleh insert inquiry langsung', '42501');
select test_harness.expect_count($q$select * from public.check_registration_status('XXXX', 'a@x')$q$, 0, 'cek status: kode salah -> kosong');
select test_harness.expect_count('select * from public.check_registration_status(''' || current_setting('test.code_a') || ''', ''salah@x'')', 0, 'cek status: email salah -> kosong');
select test_harness.expect_count('select * from public.check_registration_status(''' || current_setting('test.code_a') || ''', ''A@X'')', 1, 'cek status: kode + email benar (tidak peka huruf)');

-- ===== B. Basic Admin 1 (event.read, dashboard.read) =====
select '===== B. Basic Admin 1 =====' as info;
reset role;
select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000002', false);
set role authenticated;
select test_harness.expect_count($q$select * from public.events$q$, 2, 'BA1 melihat semua event (event.read)');
select test_harness.expect_count($q$select * from public.event_registrations$q$, 0, 'BA1 tidak melihat pendaftaran (tanpa registration.read)');
select test_harness.expect_rows($q$update public.events set name = 'Hack' where slug = 'bz-jan'$q$, 0, 'BA1 tidak dapat mengubah event (tanpa event.update)');
select test_harness.expect_fail($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000002', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='admin.manage'$q$, 'BA1 tidak dapat memberi permission tanpa permission.manage', '42501', 'Tidak memiliki permission.manage');
select test_harness.expect_fail($q$insert into public.activity_logs (action, entity_type) values ('fake','events')$q$, 'BA1 tidak dapat menulis activity_logs langsung', '42501');
select test_harness.expect_fail('insert into public.payments (registration_id, amount, payment_method) values (''' || current_setting('test.rid_a') || ''', 1000, ''cash'')', 'BA1 tidak dapat mencatat pembayaran (tanpa payment.verify)', '42501');
select test_harness.expect_rows($q$update public.admin_profiles set role = 'super_admin' where id = 'a0000000-0000-0000-0000-000000000002'$q$, 0, 'BA1 tidak dapat menaikkan role dirinya');
select test_harness.expect_rows($q$update public.admin_profiles set is_active = false where id = 'a0000000-0000-0000-0000-000000000001'$q$, 0, 'BA1 tidak dapat menonaktifkan Super Admin');

-- ===== C. Anti-eskalasi (BA1 diberi permission.manage oleh maintainer) =====
select '===== C. Anti-eskalasi =====' as info;
reset role;
insert into public.admin_permissions (admin_id, permission_id, assigned_by)
select 'a0000000-0000-0000-0000-000000000002', id, 'a0000000-0000-0000-0000-000000000001' from public.permissions where permission_key = 'permission.manage';
set role authenticated;
select test_harness.expect_fail($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000002', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='tenant.read'$q$, 'BA1 tidak dapat memberi permission ke diri sendiri (7.3 poin 3)', '42501', 'mengubah permission dirinya');
select test_harness.expect_fail($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000003', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='payment.verify'$q$, 'BA1 tidak dapat memberi permission yang tidak dimilikinya (7.3 poin 10)', '42501', 'Hanya dapat memberikan permission');
select test_harness.expect_ok($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000003', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='dashboard.read'$q$, 'BA1 memberi permission yang dimilikinya (dashboard.read) ke BA2');
select test_harness.expect_fail($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000003', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='admin.manage'$q$, 'BA1 tidak dapat memberi admin.manage (tidak dimiliki)', '42501', 'Hanya dapat memberikan permission');
select test_harness.expect_fail($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000001', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='dashboard.read'$q$, 'BA1 tidak dapat mengelola akun Super Admin (7.3 poin 5)', '42501', 'Super Admin');

-- ===== D. Super Admin =====
select '===== D. Super Admin =====' as info;
reset role;
select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000001', false);
set role authenticated;
select test_harness.expect_rows($q$update public.events set event_status = 'closed' where slug = 'bz-jan'$q$, 1, 'SA: published -> closed');
select test_harness.expect_rows($q$update public.events set event_status = 'published' where slug = 'bz-jan'$q$, 1, 'SA: closed -> published (buka kembali, butir 15)');
select test_harness.expect_fail($q$update public.events set event_status = 'draft' where slug = 'bz-jan'$q$, 'SA: published -> draft ditolak transisi', '23514', 'Transisi event_status');
select test_harness.expect_rows($q$update public.events set event_status = 'published' where slug = 'bz-draft'$q$, 1, 'SA: draft -> published');
select test_harness.expect_ok($q$insert into public.payments (registration_id, amount, payment_method) select id, 100000, 'bank_transfer' from public.event_registrations where contact_email = 'c@x'$q$, 'SA: catat pembayaran c@x (pending)');
select test_harness.expect_rows($q$update public.payments set payment_status = 'submitted' where registration_id in (select id from public.event_registrations where contact_email = 'c@x')$q$, 1, 'SA: pending -> submitted (c@x)');
select test_harness.expect_fail($q$update public.payments set payment_status = 'verified', verified_by = 'a0000000-0000-0000-0000-000000000002', verified_at = now() where registration_id in (select id from public.event_registrations where contact_email = 'c@x')$q$, 'verified_by harus admin yang sedang login (spoof ditolak)', '42501', 'verified_by');
select test_harness.expect_rows($q$update public.payments set payment_status = 'verified', verified_by = 'a0000000-0000-0000-0000-000000000001', verified_at = now() where registration_id in (select id from public.event_registrations where contact_email = 'c@x')$q$, 1, 'SA: submitted -> verified');
select test_harness.expect_fail($q$update public.payments set payment_status = 'pending' where registration_id in (select id from public.event_registrations where contact_email = 'c@x')$q$, 'verified -> pending ditolak', '23514', 'Transisi payment_status');
select test_harness.expect_rows($q$update public.event_registrations set registration_status = 'confirmed' where contact_email = 'e@x'$q$, 1, 'SA: awaiting_payment -> confirmed (e@x lunas)');

-- ===== E. Pendaftaran: duplikasi, stand, kuota (sebagai postgres = server) =====
select '===== E. Pendaftaran =====' as info;
reset role;
select test_harness.expect_fail($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Dup','Dup','A@x','1','beauty','d','a',null)$q$, 'email duplikat (tidak peka huruf) ditolak', '23505', 'Email ini sudah terdaftar');
select test_harness.expect_fail($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Stk','Stk','s1@x','1','beauty','d','a','22222222-2222-2222-2222-222222222201')$q$, 'stand yang sudah dipilih pendaftar lain ditolak', '23505');
select test_harness.expect_fail($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Vnu','Vnu','s2@x','1','beauty','d','a','22222222-2222-2222-2222-222222222203')$q$, 'stand dari venue lain ditolak', '23514', 'Stand tidak tersedia');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333302','individual','Reuse','Reuse','r@x','1','beauty','d','a','22222222-2222-2222-2222-222222222201')$q$, 'stand yang sama dipakai di event lain (timeline berbeda) diizinkan');
update public.events set quota = 5 where slug = 'bz-jan';
select test_harness.expect_fail($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Penuh','Penuh','f@x','1','beauty','d','a',null)$q$, 'kuota penuh ditolak (quota=5, aktif=5)', '23514', 'Kuota');
update public.events set quota = 10 where slug = 'bz-jan';

-- ===== F. Auto-cancel H-7 (WIB) =====
-- L = tanggal loading. H-7 = L-7. Sebelum H-7 = L-8. Jalan ulang = L-7 lagi.
select '===== F. Auto-cancel H-7 =====' as info;
select test_harness.expect_value($q$select public.auto_cancel_unpaid_registrations(((current_setting('test.L')::date - 8)::text || ' 10:00+07')::timestamptz)$q$, 0, 'sebelum H-7: tidak ada yang dibatalkan');
select test_harness.expect_value($q$select public.auto_cancel_unpaid_registrations(((current_setting('test.L')::date - 7)::text || ' 10:00+07')::timestamptz)$q$, 3, 'H-7: a, c, d dibatalkan (b dilewati: fee kosong; e lunas)');
select test_harness.expect_value($q$select public.auto_cancel_unpaid_registrations(((current_setting('test.L')::date - 7)::text || ' 11:00+07')::timestamptz)$q$, 0, 'jalan ulang (idempoten)');
select test_harness.expect_count($q$select * from public.event_registrations where registration_status = 'cancelled'$q$, 3, 'tepat tiga registrasi berstatus cancelled');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Pengganti','P','g@x','1','beauty','d','a','22222222-2222-2222-2222-222222222201')$q$, 'stand A1 dilepas setelah cancel dan dipakai pendaftar baru');

-- ===== G. Audit =====
select '===== G. Audit =====' as info;
do $$
declare n integer;
begin
  select count(*) into n from public.activity_logs;
  if n > 0 then raise notice 'PASS: kontrol positif activity_logs berisi % baris', n;
  else raise notice 'FAIL: kontrol positif activity_logs kosong'; end if;
end
$$;
reset role;
select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000003', false);
set role authenticated;
select test_harness.expect_count($q$select * from public.activity_logs$q$, 0, 'BA2 (tanpa audit.read) tidak melihat log');
reset role;

-- ===== H. Transisi inquiry_status (D6) =====
select '===== H. Inquiry =====' as info;
select test_harness.expect_ok($q$insert into public.inquiries (name, subject, message, email) values ('Q1','s','m','q1@x')$q$, 'inquiry baru dibuat');
select test_harness.expect_count($q$select * from public.inquiries where email = 'q1@x' and inquiry_status = 'new'$q$, 1, 'inquiry baru berstatus new (default)');
select test_harness.expect_rows($q$update public.inquiries set inquiry_status = 'resolved' where email = 'q1@x'$q$, 1, 'new -> resolved diizinkan');
select test_harness.expect_fail($q$update public.inquiries set inquiry_status = 'new' where email = 'q1@x'$q$, 'resolved -> new ditolak', '23514', 'Transisi inquiry_status');
select test_harness.expect_rows($q$update public.inquiries set inquiry_status = 'in_progress' where email = 'q1@x'$q$, 1, 'resolved -> in_progress (dibuka lagi) diizinkan');
select test_harness.expect_ok($q$insert into public.inquiries (name, subject, message, email) values ('Q2','s','m','q2@x')$q$, 'inquiry kedua dibuat');
select test_harness.expect_rows($q$update public.inquiries set inquiry_status = 'spam' where email = 'q2@x'$q$, 1, 'new -> spam diizinkan');
select test_harness.expect_fail($q$update public.inquiries set inquiry_status = 'in_progress' where email = 'q2@x'$q$, 'spam bersifat terminal (spam -> in_progress ditolak)', '23514', 'Transisi inquiry_status');
select test_harness.expect_fail($q$insert into public.inquiries (name, subject, message, email, inquiry_status) values ('Q3','s','m','q3@x','replied')$q$, 'nilai di luar daftar (replied) ditolak', '23514', 'inquiries_inquiry_status_check');