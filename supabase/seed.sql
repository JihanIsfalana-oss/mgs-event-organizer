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

-- Data awal venue (SRS bagian 13.1, 13.1a, butir 33 dan 43).
-- Idempoten: aman dijalankan ulang. Tidak mengubah skema.
insert into public.venues (venue_name, address, city, postal_code)
select v.venue_name, v.address, v.city, v.postal_code
from (values
  ('Wisma Kodel September',
   'Jl. H. R. Rasuna Said Kavling B4, RT. 10/RW. 7, Kuningan, Karet Kuningan, Kecamatan Setiabudi, Kota Jakarta Selatan, Daerah Khusus Ibukota Jakarta 12910',
   'Jakarta Selatan', '12910'),
  ('Menara Duta',
   'Jl. H. R. Rasuna Said Kav. B-9, Jakarta 12910',
   'Jakarta Selatan', '12910'),
  ('Gedung Lina',
   'Jl. Haji R. Rasuna Said Kav. B 7, Setiabudi, Kuningan, Jakarta Selatan, 12910',
   'Jakarta Selatan', '12910'),
  ('Gedung Pertamina (Wisma Tugu)',
   'Jl. H. R. Rasuna Said Kavling C No. 7-9, RT. 3/RW. 1, Kuningan, Karet Kuningan, Kecamatan Setiabudi, Kota Jakarta Selatan, Daerah Khusus Ibukota Jakarta 12940',
   'Jakarta Selatan', '12940'),
  ('Gedung Graha Arda',
   'Jalan HR. Rasuna Said Kavling B6, RT. 4/RW. 2, Kuningan, Setia Budi, Kecamatan Setiabudi, Kota Jakarta Selatan, Daerah Khusus Ibukota Jakarta 12910',
   'Jakarta Selatan', '12910')
) as v(venue_name, address, city, postal_code)
where not exists (
  select 1 from public.venues x where x.venue_name = v.venue_name
);