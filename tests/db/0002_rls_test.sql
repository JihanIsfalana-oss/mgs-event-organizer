create schema if not exists test_harness;
grant usage on schema test_harness to public;

create or replace function test_harness.expect_fail(stmt text, label text) returns void language plpgsql as $$
begin
  execute stmt;
  raise notice 'FAIL (seharusnya ditolak): %', label;
exception when others then
  raise notice 'PASS (ditolak %): % | %', sqlstate, label, sqlerrm;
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
  if sqlstate = '42501' then raise notice 'PASS (ditolak 42501): % | %', label, sqlerrm;
  else raise notice 'FAIL (error %): % | %', sqlstate, label, sqlerrm; end if;
end $$;

create or replace function test_harness.expect_count(sel text, want integer, label text) returns void language plpgsql as $$
declare n integer;
begin
  execute 'select count(*) from (' || sel || ') t' into n;
  if n = want then raise notice 'PASS (% baris): %', n, label;
  else raise notice 'FAIL (% baris, diharapkan %): %', n, want, label; end if;
exception when others then
  if sqlstate = '42501' then raise notice 'PASS (ditolak 42501): % | %', label, sqlerrm;
  else raise notice 'FAIL (error %): % | %', sqlstate, label, sqlerrm; end if;
end $$;

-- ===== Data dasar (sebagai postgres = maintainer) =====
reset role;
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
insert into public.events (id, name, slug, start_date, end_date, loading_at, registration_deadline,
                           venue_id, category, quota, event_status) values
  ('33333333-3333-3333-3333-333333333301', 'Bazaar Januari', 'bz-jan',
   '2027-01-26 09:00+07', '2027-01-28 17:00+07', '2027-01-26 08:00+07', '2027-01-20 23:59+07',
   '11111111-1111-1111-1111-111111111111', 'bazaar', 10, 'published'),
  ('33333333-3333-3333-3333-333333333302', 'Bazaar Draft', 'bz-draft',
   '2027-03-02 09:00+07', '2027-03-04 17:00+07', '2027-03-02 08:00+07', null,
   '11111111-1111-1111-1111-111111111111', 'bazaar', null, 'draft');

-- Pendaftaran via fungsi (sebagai maintainer/server)
select * from public.create_registration('33333333-3333-3333-3333-333333333301', 'company', 'Toko A', 'Ani', 'a@x', '0812', 'fashion', 'desc', 'Alamat A', '22222222-2222-2222-2222-222222222201');
select * from public.create_registration('33333333-3333-3333-3333-333333333301', 'individual', 'Budi', 'Budi', 'b@x', '0813', 'handmade', 'desc', 'Alamat B', null);
select * from public.create_registration('33333333-3333-3333-3333-333333333301', 'individual', 'Cici', 'Cici', 'c@x', '0814', 'beauty', 'desc', 'Alamat C', '22222222-2222-2222-2222-222222222202');
select * from public.create_registration('33333333-3333-3333-3333-333333333301', 'individual', 'Dedi', 'Dedi', 'd@x', '0815', 'beauty', 'desc', 'Alamat D', null);
select * from public.create_registration('33333333-3333-3333-3333-333333333301', 'individual', 'Eka', 'Eka', 'e@x', '0816', 'beauty', 'desc', 'Alamat E', null);

select set_config('test.rid_a', (select id::text from public.event_registrations where contact_email = 'a@x'), false);
-- Negosiasi tagihan (diisi admin setelah WA, FR-PAY-001)
update public.event_registrations set agreed_fee_amount = 1000000, payment_plan = 'down_payment_then_balance', agreed_down_payment_amount = 500000 where contact_email = 'a@x';
update public.event_registrations set agreed_fee_amount = null where contact_email = 'b@x';
update public.event_registrations set agreed_fee_amount = 300000, payment_plan = 'full_payment' where contact_email in ('c@x','d@x');
update public.event_registrations set agreed_fee_amount = 300000, payment_plan = 'full_payment' where contact_email = 'e@x';
-- Pembayaran terverifikasi (sebagai maintainer)
insert into public.payments (registration_id, amount, payment_method, payment_status, verified_by, verified_at)
select id, 200000, 'bank_transfer', 'pending', null, null from public.event_registrations where contact_email = 'a@x';
update public.payments set payment_status = 'submitted' where payment_status = 'pending';
update public.payments set payment_status = 'verified', verified_by = 'a0000000-0000-0000-0000-000000000001', verified_at = now() where payment_status = 'submitted';
insert into public.payments (registration_id, amount, payment_method, payment_status, verified_by, verified_at)
select id, 300000, 'cash', 'pending', null, null from public.event_registrations where contact_email = 'e@x';
update public.payments set payment_status = 'submitted' where registration_id in (select id from public.event_registrations where contact_email = 'e@x');
update public.payments set payment_status = 'verified', verified_by = 'a0000000-0000-0000-0000-000000000001', verified_at = now() where registration_id in (select id from public.event_registrations where contact_email = 'e@x');

select '===== A. Anon (publik) =====' as info;
set role anon;
select test_harness.expect_count($q$select * from public.events$q$, 1, 'anon hanya melihat event published/closed');
select test_harness.expect_count($q$select * from public.event_registrations$q$, 0, 'anon tidak melihat pendaftaran');
select test_harness.expect_count($q$select * from public.tenants$q$, 0, 'anon tidak melihat tenant');
select test_harness.expect_count($q$select * from public.stands$q$, 0, 'anon tidak melihat stand');
select test_harness.expect_fail($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','X','X','x@x','1','beauty','d','a',null)$q$, 'anon tidak boleh memanggil create_registration langsung');
select test_harness.expect_fail($q$insert into public.inquiries (name, subject, message, email) values ('X','s','m','x@x')$q$, 'anon tidak boleh insert inquiry langsung');
select test_harness.expect_count($q$select * from public.check_registration_status('XXXX', 'a@x')$q$, 0, 'cek status: kode salah -> kosong');
select test_harness.expect_count($q$select * from public.check_registration_status((select registration_code from public.event_registrations where contact_email='a@x'), 'salah@x')$q$, 0, 'cek status: email salah -> kosong');

reset role;
select test_harness.expect_count($q$select * from public.check_registration_status((select registration_code from public.event_registrations where contact_email='a@x'), 'A@X')$q$, 1, 'cek status: kode + email benar (tidak peka huruf)');

select '===== B. Basic Admin 1 (event.read, dashboard.read) =====' as info;
reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000002', false);
set role authenticated;
select test_harness.expect_count($q$select * from public.events$q$, 2, 'BA1 melihat semua event (event.read)');
select test_harness.expect_count($q$select * from public.event_registrations$q$, 0, 'BA1 tidak melihat pendaftaran (tanpa registration.read)');
select test_harness.expect_rows($q$update public.events set name = 'Hack' where slug = 'bz-jan'$q$, 0, 'BA1 tidak dapat mengubah event (tanpa event.update)');
select test_harness.expect_fail($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000002', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='admin.manage'$q$, 'BA1 tidak dapat memberi permission tanpa permission.manage');
select test_harness.expect_fail($q$insert into public.activity_logs (action, entity_type) values ('fake','events')$q$, 'BA1 tidak dapat menulis activity_logs langsung');
select test_harness.expect_fail('insert into public.payments (registration_id, amount, payment_method) values (''' || current_setting('test.rid_a') || ''', 1000, ''cash'')', 'BA1 tidak dapat mencatat pembayaran (tanpa payment.verify)');
select test_harness.expect_rows($q$update public.admin_profiles set role = 'super_admin' where id = 'a0000000-0000-0000-0000-000000000002'$q$, 0, 'BA1 tidak dapat menaikkan role dirinya');
select test_harness.expect_rows($q$update public.admin_profiles set is_active = false where id = 'a0000000-0000-0000-0000-000000000001'$q$, 0, 'BA1 tidak dapat menonaktifkan Super Admin');

select '===== C. Anti-eskalasi (BA1 diberi permission.manage oleh maintainer) =====' as info;
reset role;
insert into public.admin_permissions (admin_id, permission_id, assigned_by)
select 'a0000000-0000-0000-0000-000000000002', id, 'a0000000-0000-0000-0000-000000000001' from public.permissions where permission_key = 'permission.manage';
set role authenticated;
select test_harness.expect_fail($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000002', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='tenant.read'$q$, 'BA1 tidak dapat memberi permission ke diri sendiri (7.3 poin 3)');
select test_harness.expect_fail($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000003', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='payment.verify'$q$, 'BA1 tidak dapat memberi permission yang tidak dimilikinya (7.3 poin 10)');
select test_harness.expect_ok($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000003', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='dashboard.read'$q$, 'BA1 memberi permission yang dimilikinya (dashboard.read) ke BA2');
select test_harness.expect_fail($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000003', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='admin.manage'$q$, 'BA1 tidak dapat memberi admin.manage (tidak dimiliki)');
select test_harness.expect_fail($q$insert into public.admin_permissions (admin_id, permission_id, assigned_by) select 'a0000000-0000-0000-0000-000000000001', id, 'a0000000-0000-0000-0000-000000000002' from public.permissions where permission_key='dashboard.read'$q$, 'BA1 tidak dapat mengelola akun Super Admin (7.3 poin 5)');

select '===== D. Super Admin =====' as info;
reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000001', false);
set role authenticated;
select test_harness.expect_ok($q$update public.events set event_status = 'closed' where slug = 'bz-jan'$q$, 'SA: published -> closed');
select test_harness.expect_ok($q$update public.events set event_status = 'published' where slug = 'bz-jan'$q$, 'SA: closed -> published (buka kembali, butir 15)');
select test_harness.expect_fail($q$update public.events set event_status = 'draft' where slug = 'bz-jan'$q$, 'SA: published -> draft ditolak transisi');
select test_harness.expect_ok($q$update public.events set event_status = 'published' where slug = 'bz-draft'$q$, 'SA: draft -> published');
insert into public.payments (registration_id, amount, payment_method) select id, 100000, 'bank_transfer' from public.event_registrations where contact_email='c@x';
select test_harness.expect_ok($q$update public.payments set payment_status = 'submitted' where registration_id in (select id from public.event_registrations where contact_email='c@x')$q$, 'SA: pending -> submitted (c@x)');
select test_harness.expect_fail($q$update public.payments set payment_status = 'verified', verified_by = 'a0000000-0000-0000-0000-000000000002' where registration_id in (select id from public.event_registrations where contact_email='c@x')$q$, 'verified_by harus admin yang sedang login (spoof ditolak)');
select test_harness.expect_ok($q$update public.payments set payment_status = 'verified', verified_by = 'a0000000-0000-0000-0000-000000000001', verified_at = now() where registration_id in (select id from public.event_registrations where contact_email='c@x')$q$, 'SA: submitted -> verified');
select test_harness.expect_fail($q$update public.payments set payment_status = 'pending' where registration_id in (select id from public.event_registrations where contact_email='c@x')$q$, 'verified -> pending ditolak');
select test_harness.expect_ok($q$update public.event_registrations set registration_status = 'confirmed' where contact_email = 'e@x'$q$, 'SA: awaiting_payment -> confirmed (e@x lunas)');

select '===== E. Pendaftaran: duplikasi, stand, kuota =====' as info;
reset role;
select test_harness.expect_fail($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Dup','Dup','A@x','1','beauty','d','a',null)$q$, 'email duplikat (tidak peka huruf) ditolak');
select test_harness.expect_fail($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Stk','Stk','s1@x','1','beauty','d','a','22222222-2222-2222-2222-222222222201')$q$, 'stand yang sudah dipilih pendaftar lain ditolak');
select test_harness.expect_fail($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Vnu','Vnu','s2@x','1','beauty','d','a','22222222-2222-2222-2222-222222222203')$q$, 'stand dari venue lain ditolak');
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333302','individual','Reuse','Reuse','r@x','1','beauty','d','a','22222222-2222-2222-2222-222222222201')$q$, 'stand yang sama dipakai di event lain (timeline berbeda) diizinkan');
update public.events set quota = 5 where slug = 'bz-jan';
select test_harness.expect_fail($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Penuh','Penuh','f@x','1','beauty','d','a',null)$q$, 'kuota penuh ditolak (quota=5, aktif=5)');
update public.events set quota = 10 where slug = 'bz-jan';

select '===== F. Auto-cancel H-7 (WIB) =====' as info;
reset role;
select 'sebelum H-7 (18 Jan)' as info, public.auto_cancel_unpaid_registrations('2027-01-18 10:00+07') as dibatalkan;
select 'H-7 (19 Jan)' as info, public.auto_cancel_unpaid_registrations('2027-01-19 10:00+07') as dibatalkan;
select 'jalan ulang (idempoten)' as info, public.auto_cancel_unpaid_registrations('2027-01-19 11:00+07') as dibatalkan;
select contact_email, registration_status from public.event_registrations order by contact_email;
select test_harness.expect_ok($q$select * from public.create_registration('33333333-3333-3333-3333-333333333301','individual','Pengganti','P','g@x','1','beauty','d','a','22222222-2222-2222-2222-222222222201')$q$, 'stand A1 dilepas setelah cancel dan dipakai pendaftar baru');

select '===== G. Audit =====' as info;
select action, count(*) from public.activity_logs group by action order by action;
reset role; select set_config('request.jwt.claim.sub', 'a0000000-0000-0000-0000-000000000003', false);
set role authenticated;
select test_harness.expect_count($q$select * from public.activity_logs$q$, 0, 'BA2 (tanpa audit.read) tidak melihat log');
reset role;

-- ===== H. Transisi inquiry_status (D6) =====
select test_harness.expect_ok($q$insert into public.inquiries (name, subject, message, email) values ('Q1','s','m','q1@x')$q$, 'inquiry baru dibuat');
select test_harness.expect_count($q$select * from public.inquiries where email = 'q1@x' and inquiry_status = 'new'$q$, 1, 'inquiry baru berstatus new (default)');
select test_harness.expect_rows($q$update public.inquiries set inquiry_status = 'resolved' where email = 'q1@x'$q$, 1, 'new -> resolved diizinkan');
select test_harness.expect_fail($q$update public.inquiries set inquiry_status = 'new' where email = 'q1@x'$q$, 'resolved -> new ditolak');
select test_harness.expect_rows($q$update public.inquiries set inquiry_status = 'in_progress' where email = 'q1@x'$q$, 1, 'resolved -> in_progress (dibuka lagi) diizinkan');
select test_harness.expect_ok($q$insert into public.inquiries (name, subject, message, email) values ('Q2','s','m','q2@x')$q$, 'inquiry kedua dibuat');
select test_harness.expect_rows($q$update public.inquiries set inquiry_status = 'spam' where email = 'q2@x'$q$, 1, 'new -> spam diizinkan');
select test_harness.expect_fail($q$update public.inquiries set inquiry_status = 'in_progress' where email = 'q2@x'$q$, 'spam bersifat terminal (spam -> in_progress ditolak)');
select test_harness.expect_fail($q$insert into public.inquiries (name, subject, message, email, inquiry_status) values ('Q3','s','m','q3@x','replied')$q$, 'nilai di luar daftar (replied) ditolak');
