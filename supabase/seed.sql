-- Data awal (SRS 16.5: seed hanya berisi data, bukan perubahan skema)
insert into public.permissions
  (permission_key, description)
values
  ('dashboard.read', 'Melihat dashboard'),
  ('event.read', 'Melihat event'),
  ('event.create', 'Membuat event'),
  ('event.update', 'Memperbarui event'),
  ('event.delete', 'Menghapus event'),
  ('registration.read', 'Melihat pendaftaran'),
  ('registration.update', 'Mengelola status pendaftaran'),
  ('registration.export', 'Mengekspor pendaftaran'),
  ('payment.read', 'Melihat pembayaran'),
  ('payment.verify', 'Memverifikasi pembayaran'),
  ('payment.reject', 'Menolak pembayaran'),
  ('payment.report', 'Melihat laporan pembayaran'),
  ('tenant.read', 'Melihat tenant'),
  ('tenant.create', 'Membuat tenant'),
  ('tenant.update', 'Memperbarui tenant'),
  ('tenant.delete', 'Menghapus tenant'),
  ('inquiry.read', 'Melihat inquiry'),
  ('inquiry.manage', 'Mengelola inquiry'),
  ('portfolio.manage', 'Mengelola portfolio'),
  ('content.manage', 'Mengelola konten'),
  ('admin.manage', 'Mengelola akun admin'),
  ('permission.manage', 'Mengelola permission'),
  ('audit.read', 'Membaca audit log')
on conflict
(permission_key) do nothing;
