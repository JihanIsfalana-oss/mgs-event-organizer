-- MG'S: tahap 2 (hardening RLS dan grant). Menutup jalur langsung ke status pembayaran dan registrasi.
-- Prasyarat: 20261229190000. Tidak mengubah data.
-- RPC berjalan sebagai owner (postgres) via SECURITY DEFINER dan lolos is_trusted_context().
-- Kontrol utama: grant dicabut untuk authenticated, dan guard trigger menolak perubahan status dari klien.

-- 1. payments: klien tidak boleh insert, update, atau delete langsung. Hanya RPC.
drop policy if exists payments_insert on public.payments;
drop policy if exists payments_update on public.payments;
revoke insert, update, delete on public.payments from authenticated;

-- 2. payment_refunds: hanya melalui record_manual_refund.
drop policy if exists payment_refunds_insert on public.payment_refunds;
revoke insert, update, delete on public.payment_refunds from authenticated;

-- 3. event_registrations: insert hanya lewat create_registration (server).
--    Update dari klien hanya untuk kolom tagihan. Kolom status tidak bisa diubah langsung.
drop policy if exists registrations_insert on public.event_registrations;
revoke insert, update, delete on public.event_registrations from authenticated;
grant update (agreed_fee_amount, payment_plan, agreed_down_payment_amount)
  on public.event_registrations to authenticated;

-- 4. Guard status registrasi: klien tidak boleh mengubah status, lalu transisi tetap diperiksa.
create or replace function public.enforce_registration_status_transition()
returns trigger
language plpgsql
as $$
begin
  if new.registration_status is distinct from old.registration_status then
    if not public.is_trusted_context() then
      raise exception 'perubahan status registrasi hanya melalui fungsi resmi'
        using errcode = 'insufficient_privilege';
    end if;
    if not (
         (old.registration_status = 'submitted' and new.registration_status in ('awaiting_payment', 'rejected', 'cancelled'))
      or (old.registration_status = 'awaiting_payment' and new.registration_status in ('confirmed', 'rejected', 'cancelled'))
      or (old.registration_status = 'confirmed' and new.registration_status = 'cancelled')
    ) then
      raise exception 'Transisi registration_status % -> % tidak diizinkan', old.registration_status, new.registration_status
        using errcode = 'check_violation';
    end if;
  end if;
  return new;
end
$$;

-- 5. Guard status pembayaran: klien tidak boleh mengubah status. Transisi dan permission diperiksa di trigger lain.
create or replace function public.guard_payment_status_change()
returns trigger
language plpgsql
as $$
begin
  if public.is_trusted_context() then
    return new;
  end if;
  if new.payment_status is not distinct from old.payment_status then
    return new;
  end if;
  raise exception 'perubahan status pembayaran hanya melalui fungsi resmi'
    using errcode = 'insufficient_privilege';
end
$$;

insert into supabase_migrations.schema_migrations (version, name)
  values ('20261229200000', 'hardening_rls')
  on conflict (version) do nothing;