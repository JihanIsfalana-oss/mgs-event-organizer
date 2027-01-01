insert into auth.users
values
  ('00000000-0000-0000-0000-000000000001');
insert into public.admin_profiles
  (id, full_name, email, role)
values
  ('00000000-0000-0000-0000-000000000001', 'SA', 'sa@x', 'super_admin');
insert into public.venues
  (id, venue_name, address)
values
  ('11111111-1111-1111-1111-111111111111', 'Graha Arda', 'Jl. X');
insert into public.stands
  (id, venue_id, stand_number)
values
  ('22222222-2222-2222-2222-222222222221', '11111111-1111-1111-1111-111111111111', 'A1');
insert into public.events
  (id,name,slug,start_date,end_date,loading_at,venue_id,category,quota,registration_deadline)
values
  ('33333333-3333-3333-3333-333333333331', 'Bazaar 1', 'bz-1', '2027-02-02 09:00+07', '2027-02-04 17:00+07', '2027-01-26 08:00+07', '11111111-1111-1111-1111-111111111111', 'bazaar', 100, '2027-01-20 00:00+07');
insert into public.tenants
  (id,business_name,contact_person,email)
values
  ('44444444-4444-4444-4444-444444444441', 'Toko A', 'Ani', 'a@x');
insert into public.tenants
  (id,business_name,contact_person,email)
values
  ('44444444-4444-4444-4444-444444444442', 'Toko B', 'Budi', 'b@x');
insert into public.event_registrations
  (id,event_id,tenant_id,registration_code,tenant_type,contact_email,stand_id)
values
  ('55555555-5555-5555-5555-555555555551', '33333333-3333-3333-3333-333333333331', '44444444-4444-4444-4444-444444444441', 'MGS-TEST000001', 'company', 'A@x', '22222222-2222-2222-2222-222222222221');
select '--- EXPECT FAIL: duplicate email (case-insensitive)' as info;
insert into public.event_registrations
  (id,event_id,tenant_id,registration_code,tenant_type,contact_email)
values
  ('55555555-5555-5555-5555-555555555552', '33333333-3333-3333-3333-333333333331', '44444444-4444-4444-4444-444444444442', 'MGS-TEST000002', 'individual', 'a@x');
select '--- EXPECT FAIL: same stand, second active registration same event' as info;
insert into public.event_registrations
  (id,event_id,tenant_id,registration_code,tenant_type,contact_email,stand_id)
values
  ('55555555-5555-5555-5555-555555555553', '33333333-3333-3333-3333-333333333331', '44444444-4444-4444-4444-444444444442', 'MGS-TEST000003', 'individual', 'b@x', '22222222-2222-2222-2222-222222222221');
select '--- EXPECT OK: same stand, different event (timeline reuse)' as info;
insert into public.events
  (id,name,slug,start_date,end_date,loading_at,venue_id,category,quota,registration_deadline)
values
  ('33333333-3333-3333-3333-333333333332', 'Bazaar 2', 'bz-2', '2027-03-02 09:00+07', '2027-03-04 17:00+07', '2027-02-23 08:00+07', '11111111-1111-1111-1111-111111111111', 'bazaar', 100, '2027-02-20 00:00+07');
insert into public.event_registrations
  (id,event_id,tenant_id,registration_code,tenant_type,contact_email,stand_id)
values
  ('55555555-5555-5555-5555-555555555554', '33333333-3333-3333-3333-333333333332', '44444444-4444-4444-4444-444444444442', 'MGS-TEST000004', 'individual', 'b@x', '22222222-2222-2222-2222-222222222221');
select '--- EXPECT FAIL: illegal event transition draft->closed' as info;
update public.events set event_status='closed' where id='33333333-3333-3333-3333-333333333331';
select '--- EXPECT OK: draft->published, published->closed, closed->published (reopen)' as info;
update public.events set event_status='published' where id='33333333-3333-3333-3333-333333333331';
update public.events set event_status='closed' where id='33333333-3333-3333-3333-333333333331';
update public.events set event_status='published' where id='33333333-3333-3333-3333-333333333331';
select '--- EXPECT FAIL: rejected payment without reason' as info;
insert into public.payments
  (id,registration_id,amount,payment_method,payment_status)
values
  ('66666666-6666-6666-6666-666666666661', '55555555-5555-5555-5555-555555555551', 500000, 'bank_transfer', 'rejected');
select '--- EXPECT FAIL: negative amount' as info;
insert into public.payments
  (registration_id,amount,payment_method)
values
  ('55555555-5555-5555-5555-555555555551', -1, 'cash');
select '--- EXPECT OK: pending->submitted->verified (verified needs verifier)' as info;
insert into public.payments
  (id,registration_id,amount,payment_method)
values
  ('66666666-6666-6666-6666-666666666662', '55555555-5555-5555-5555-555555555551', 500000, 'bank_transfer');
update public.payments set payment_status='submitted' where id='66666666-6666-6666-6666-666666666662';
select '--- EXPECT FAIL: verified without verifier' as info;
update public.payments set payment_status='verified' where id='66666666-6666-6666-6666-666666666662';
update public.payments set payment_status='verified', verified_by='00000000-0000-0000-0000-000000000001', verified_at=now() where id='66666666-6666-6666-6666-666666666662';
select '--- EXPECT FAIL: verified -> pending (terminal)' as info;
update public.payments set payment_status='pending' where id='66666666-6666-6666-6666-666666666662';
select '--- EXPECT FAIL: DP larger than fee' as info;
update public.event_registrations set agreed_fee_amount=1000000, agreed_down_payment_amount=2000000, payment_plan='down_payment_then_balance' where id='55555555-5555-5555-5555-555555555551';
select '--- EXPECT OK: registration submitted->awaiting_payment->confirmed' as info;
update public.event_registrations set registration_status='awaiting_payment' where id='55555555-5555-5555-5555-555555555551';
update public.event_registrations set registration_status='confirmed' where id='55555555-5555-5555-5555-555555555551';
select '--- EXPECT FAIL: confirmed -> submitted' as info;
update public.event_registrations set registration_status='submitted' where id='55555555-5555-5555-5555-555555555551';
select '--- EXPECT FAIL: activity_logs update/delete (append-only)' as info;
insert into public.activity_logs
  (action,entity_type)
values
  ('login', 'admin');
update public.activity_logs set action='x';
delete from public.activity_logs;
select '--- EXPECT FAIL: inquiry with neither email nor phone' as info;
insert into public.inquiries
  (name,subject,message)
values
  ('X', 's', 'm');
select '--- Results' as info;
select 'history rows' as what, count(*)
from public.payment_status_history;
select to_status, from_status
from public.payment_status_history
order by created_at;
select count(*) as activity_rows
from public.activity_logs;
