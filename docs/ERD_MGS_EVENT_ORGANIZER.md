# ERD dan Desain Database: MG'S Event Organizer

| Item               | Nilai                                                                                   |
| ------------------ | --------------------------------------------------------------------------------------- |
| Notasi diagram     | Chen (entitas, atribut, relasi, kardinalitas)                                           |
| Target database    | PostgreSQL 17 (Supabase)                                                                |
| Sumber kebutuhan   | SRS v1.2.9 (25 Desember 2026)                                                           |
| Rujukan pembanding | ERD_MGS_EVENT_ORGANIZER_UPDATED.md dan file .drawio lama                                |
| Tanggal dokumen    | 29 Desember 2026                                                                        |
| Status             | Draf teknis untuk review owner dan tim pengembang                                       |
| Berkas terkait     | ERD_MGS_EVENT_ORGANIZER.svg, ERD_MGS_EVENT_ORGANIZER.drawio, ERD_MGS_EVENT_ORGANIZER.md |

---

## 1. Ringkasan dan temuan kritis

Dokumen ini membangun ulang ERD konseptual dan desain fisik database dari SRS v1.2.9, dengan ERD lama sebagai pembanding. Pembangunan ulang menemukan beberapa celah pada ERD lama dan beberapa ketidakjelasan pada SRS. Temuan diurutkan dari dampak terbesar. Kolom keyakinan menyatakan seberapa yakin temuan itu benar dan berdampak.

| No  | Temuan                                                                                                                                                                                                                                                           | Dampak                                                                             | Keyakinan                                             | Tindakan pada desain ini                                                                                                                          |
| --- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| T1  | SRS tidak menyebut apakah pembatalan otomatis H-7 memeriksa pelunasan penuh atau hanya DP.                                                                                                                                                                       | Tenant DP bisa dibatalkan keliru, atau tenant yang belum lunas tidak terlindungi.  | High                                                  | Kewajiban dikunci di satu fungsi (`required_amount_at_deadline`). Default konservatif adalah total tagihan. Perlu keputusan owner.                |
| T2  | ERD lama dan migrasi membuat satu TENANT baru untuk setiap registrasi (keputusan D2 pada ERD lama).                                                                                                                                                              | Data usaha ganda, riwayat tenant lintas event tidak utuh.                          | High                                                  | TENANT menjadi entitas master. Registrasi memakai ulang tenant dengan email yang sama. Perlu konfirmasi.                                          |
| T3  | ERD lama tidak memaksa stand berasal dari venue yang sama dengan event.                                                                                                                                                                                          | Tenant bisa memilih stand gedung lain untuk event ini.                             | High                                                  | Foreign key komposit `(stand_id, venue_id)` dan `(event_id, venue_id)`. Tidak butuh trigger tambahan.                                             |
| T4  | ERD lama mengizinkan kuota NULL (tanpa batas).                                                                                                                                                                                                                   | Kuota tidak bisa dijaga, dan alokasi stand tidak bisa dihitung.                    | Medium                                                | Kuota NOT NULL dan kolom `allocation_type` menentukan mode stand atau kuota.                                                                      |
| T5  | SRS 7.3 butir 9 melarang basic admin memegang `admin.manage` dan `permission.manage`. Butir 10 membolehkan basic admin memberi permission yang dimilikinya. Keduanya tidak konsisten karena basic admin tidak punya jalur pemberian sama sekali menurut butir 9. | Model otorisasi bisa ditafsirkan dua cara.                                         | High                                                  | Hanya super_admin yang dapat menulis `admin_permissions` (opsi paling ketat). Perlu konfirmasi.                                                   |
| T6  | Permission untuk mencatat pembayaran, refund, pembatalan, stand, dan venue belum ada di SRS 7.2. Migrasi lama memakai `payment.verify` untuk refund.                                                                                                             | Pemisahan tugas tidak tercermin di database.                                       | High                                                  | Enam permission ditambahkan dan ditandai USULAN.                                                                                                  |
| T7  | SRS tidak mengatur jendela pembatalan tepat pada H-7 dan pada hari loading atau setelahnya.                                                                                                                                                                      | Pembatalan tenant bisa diperlakukan berbeda tanpa dasar.                           | High                                                  | Fungsi `cancel_registration` menolak kasus yang belum ditetapkan, alih-alih menebak.                                                              |
| T8  | Email unik per event berlaku juga untuk registrasi yang sudah dibatalkan (keputusan D7 pada ERD lama).                                                                                                                                                           | Tenant yang dibatalkan tidak bisa mendaftar ulang dengan email yang sama.          | Medium                                                | Mengikuti SRS apa adanya. Perlu konfirmasi.                                                                                                       |
| T9  | SRS 8.6 tidak merinci seluruh transisi `registration_status`. Status `submitted` tidak punya peran yang jelas dalam alur 6.3.                                                                                                                                    | Alur status bisa salah ditafsirkan.                                                | High                                                  | Transisi diusulkan (bagian 7). `submitted` dipertahankan sebagai nilai default kolom.                                                             |
| T10 | Memori proyek menyebut venue Wisma Kodel September dan Menara Duta. SRS menyebut Gedung Lina, Gedung Pertamina (Wisma Tugu), dan Gedung Graha Arda.                                                                                                              | Data awal venue bisa salah.                                                        | High bahwa perbedaan ini ada                          | Desain memakai SRS karena SRS adalah dokumen lampiran resmi, sedangkan memori hanya catatan percakapan. Konfirmasi venue diperlukan sebelum seed. |
| T11 | File .drawio lama hanya berisi gambar SVG tertanam (`shape=image`). Diagram tidak bisa diedit sebagai ERD.                                                                                                                                                       | Pemeliharaan diagram sulit dan tidak bisa dilacak per entitas.                     | High                                                  | Diagram baru dibangun dari elemen native draw.io yang bisa diedit.                                                                                |
| T12 | Migrasi 0001 sampai 0003 tidak dilampirkan. Ringkasan uji lama menunjukkan 14 ERROR (target 12), 11 FAIL pada RLS, dan 3 FAIL pada storage. Penyebabnya belum diketahui.                                                                                         | DDL di dokumen ini belum bisa di-diff langsung dengan migrasi yang sudah berjalan. | High                                                  | Bagian 12 memuat daftar perbedaan yang wajib dicek sebelum membuat migrasi baru.                                                                  |
| T13 | Login dan logout belum tercatat ke `activity_logs` (FR-AUD-001).                                                                                                                                                                                                 | Audit autentikasi tidak lengkap.                                                   | High                                                  | Gap terbuka. Trigger database tidak bisa menangkap event login dari Supabase Auth. Lihat bagian 12.                                               |
| T14 | Kode registrasi 8 karakter (32 bit) relatif pendek.                                                                                                                                                                                                              | Risiko tebakan kode jika rate limit gagal.                                         | Medium                                                | Panjang kode dinaikkan menjadi 10 karakter heksadesimal kapital.                                                                                  |
| T15 | Tenant perusahaan memakai NPWP co-owner (SRS butir 26, keputusan owner).                                                                                                                                                                                         | Di luar cakupan database. Berpotensi bermasalah secara pajak.                      | Low untuk dampak pajak, High bahwa ini perlu ditinjau | Tidak dimodelkan sebagai kolom. Dianjurkan konsultasi ke konsultan pajak.                                                                         |

Hasil uji pada PostgreSQL 17.5 menunjukkan 70 dari 70 pengujian lolos (bagian 13). Hasil ini membuktikan konsistensi DDL terhadap aturan yang sudah ditulis, bukan kebenaran keputusan bisnis yang masih terbuka.

---

## 2. Ruang lingkup dan sumber

**Termasuk:** ERD Chen, daftar entitas dan atribut, kardinalitas, DDL PostgreSQL 17, indeks, constraint, trigger, fungsi bisnis (RPC), view turunan, Row Level Security, dan grant.

**Tidak termasuk:** Edge Function (Turnstile, honeypot, rate limit HTTP), antarmuka, deployment, pengujian end-to-end, dan konfigurasi bucket Storage. Migrasi 0003 menurut ERD lama sudah mengatur bucket bukti privat. Bagian itu tidak diverifikasi ulang di sini.

**Sumber yang dipakai:**

1. SRS v1.2.9 sebagai sumber kebutuhan, alur, dan keputusan owner.
2. ERD lama sebagai pembanding struktur dan keputusan yang sudah berjalan.
3. Memori proyek sebagai konteks keputusan terakhir owner. Pertentangan dengan SRS dicatat pada T10.

**Yang tidak dipakai:** migrasi `20261225120000_init_schema.sql` sampai `20261225120200_storage_ratelimit_cron.sql`. Berkas ini tidak dilampirkan, sehingga dokumen ini dibangun ulang dari SRS dan ERD lama, bukan dari diff migrasi.

---

## 3. Notasi dan legenda

| Simbol pada diagram     | Arti                                       | Cara digambar pada SVG dan draw.io                        |
| ----------------------- | ------------------------------------------ | --------------------------------------------------------- |
| Persegi panjang         | Entitas kuat                               | Kotak putih, nama tabel tebal, baris kedua `PK: id`       |
| Persegi panjang ganda   | Entitas lemah                              | Dua kotak bersarang. Pada desain ini hanya `stands`       |
| Belah ketupat           | Relasi                                     | Diamond putih dengan nama relasi                          |
| Belah ketupat ganda     | Relasi identifikasi                        | Dua diamond bersarang. Menghubungkan `venues` ke `stands` |
| Oval                    | Atribut                                    | Ellipse putih dengan nama kolom                           |
| Oval dengan garis bawah | Atribut kunci (PK atau unique key)         | Teks digaris bawahi                                       |
| Oval putus-putus        | Atribut turunan (derived)                  | Border ellipse putus-putus. Dihitung dari data lain       |
| Garis bawah putus-putus | Partial key entitas lemah                  | Hanya `stand_number` pada `stands`                        |
| Latar kuning            | Usulan atau tambahan yang belum ada di SRS | Isi kuning muda                                           |
| Angka pada label        | Kardinalitas                               | Lihat aturan di bawah                                     |

**Aturan kardinalitas.** Label yang berada di dekat entitas A menyatakan jumlah instans A yang terkait dengan satu instans B. Contoh: label `1` di dekat `venues` dan label `N` di dekat `events` berarti setiap event punya satu venue, dan setiap venue punya banyak event. Format yang dipakai: `1`, `N`, `M`, `0..1`, dan `0..N`. Partisipasi wajib atau opsional dinyatakan dengan `1` atau `0..` pada label min..max. Notasi garis ganda untuk partisipasi total tidak dipakai agar diagram tetap bersih.

**Konvensi visual lain.** Kunci surrogate `id` (UUID) tidak digambar sebagai ellipse untuk mengurangi kepadatan. Keberadaannya ditulis di dalam persegi sebagai `PK: id`. Kolom `created_at` dan `updated_at` juga tidak digambar, kecuali pada tabel log dan riwayat karena isinya bermakna bisnis. Nama entitas di diagram memakai nama tabel fisik agar bisa dilacak langsung ke DDL. Nama relasi memakai kata kerja Bahasa Indonesia.

---

## 4. Daftar entitas

| No  | Entitas konseptual | Tabel PostgreSQL         | Kunci                                                                    | Catatan                                                                                |
| --- | ------------------ | ------------------------ | ------------------------------------------------------------------------ | -------------------------------------------------------------------------------------- |
| E1  | ADMIN              | `admin_profiles`         | PK `id` (sama dengan `auth.users.id`), AK `email`                        | Akun admin aplikasi                                                                    |
| E2  | PERMISSION         | `permissions`            | PK `id`, AK `permission_key`                                             | Katalog permission                                                                     |
| E3  | VENUE              | `venues`                 | PK `id`                                                                  | Gedung tempat event                                                                    |
| E4  | STAND              | `stands`                 | Identitas: `venue_id` plus `stand_number` (lemah)                        | Surrogate `id` untuk FK, unik per venue                                                |
| E5  | EVENT              | `events`                 | PK `id`, AK `slug`                                                       | Event dan konfigurasi kuota                                                            |
| E6  | TENANT             | `tenants`                | PK `id`                                                                  | Master usaha. Email tidak unik di DB (lihat D-A)                                       |
| E7  | REGISTRASI         | `event_registrations`    | PK `id`, AK `registration_code`, unik `(event_id, lower(contact_email))` | Entitas asosiatif EVENT dan TENANT                                                     |
| E8  | PAYMENT            | `payments`               | PK `id`                                                                  | Setiap catatan pembayaran                                                              |
| E9  | PAYMENT_HISTORY    | `payment_status_history` | PK `id`                                                                  | Append-only, diisi trigger                                                             |
| E10 | REFUND             | `payment_refunds`        | PK `id`                                                                  | Refund manual per registrasi                                                           |
| E11 | INQUIRY            | `inquiries`              | PK `id`                                                                  | Entitas publik, tanpa relasi                                                           |
| E12 | PORTFOLIO          | `portfolios`             | PK `id`                                                                  | Dokumentasi event, tanpa relasi                                                        |
| E13 | CONTENT            | `company_contents`       | PK `id`, AK `content_key`                                                | Konten perusahaan                                                                      |
| E14 | PERSONNEL          | `company_personnel`      | PK `id`                                                                  | USULAN. Tidak ada di SRS 8.2. Diperlukan oleh SRS 3.2 dan FR-PUB-002 (lihat bagian 11) |
| E15 | ACTIVITY_LOG       | `activity_logs`          | PK `id`                                                                  | Append-only                                                                            |

**Yang tidak menjadi entitas bisnis.** `admin_permissions` adalah tabel asosiatif fisik untuk relasi M:N ADMIN ke PERMISSION (R1). `rate_limit_hits` adalah tabel infrastruktur rate limit dari migrasi 0003. `auth.users`, `storage.buckets`, dan `storage.objects` dikelola Supabase. Keempatnya tidak digambar.

---

## 5. Atribut per entitas

Format: nama atribut. Tanda `(K)` berarti kunci. Tanda `(T)` berarti turunan. Tanda `(U)` berarti usulan. Tanda `(P)` berarti partial key. Tipe lengkap ada di DDL bagian 8.

**E1 ADMIN (`admin_profiles`)**: email (K), full_name, role, is_active.

**E2 PERMISSION (`permissions`)**: permission_key (K), description.

**E3 VENUE (`venues`)**: venue_name, address, city, postal_code, notes.

**E4 STAND (`stands`, lemah)**: stand_number (P). Identitas lengkapnya `(venue_id, stand_number)`.

**E5 EVENT (`events`)**: name, slug (K), description, start_date, end_date, registration_deadline, loading_at, address_override, category, event_status, allocation_type (U), quota, cover_image, registered_count (T).

**E6 TENANT (`tenants`)**: tenant_type, business_name, contact_person, email, phone, business_category, business_description, address, tenant_status.

**E7 REGISTRASI (`event_registrations`)**: registration_code (K), contact_email, payment_plan, agreed_fee_amount, agreed_down_payment_amount, registration_status, stand_allocation_status (U), replacement_required (U), cancellation_window (U), cancelled_at (U), cancellation_reason (U), verified_paid (T), outstanding_balance (T).

**E8 PAYMENT (`payments`)**: amount, payment_method, payment_status, payment_proof_path, verified_at, rejection_reason.

**E9 PAYMENT_HISTORY (`payment_status_history`)**: from_status, to_status, reason, created_at.

**E10 REFUND (`payment_refunds`)**: amount, reason, refunded_at, notes.

**E11 INQUIRY (`inquiries`)**: name, email, phone, subject, message, inquiry_status.

**E12 PORTFOLIO (`portfolios`)**: title, description, event_date, cover_image, is_published.

**E13 CONTENT (`company_contents`)**: content_key (K), content_value.

**E14 PERSONNEL (`company_personnel`, USULAN)**: full_name, job_title, phone, phone_consent (U), is_public (U).

**E15 ACTIVITY_LOG (`activity_logs`)**: action, entity_type, entity_id, details, created_at.

**Atribut relasi R1.** assigned_by dan created_at, yang tercatat pada tabel asosiatif `admin_permissions`.

---

## 6. Relasi dan kardinalitas

Label kardinalitas mengikuti aturan bagian 3. Kolom FK menunjukkan implementasi fisik. Semua FK memakai `ON DELETE RESTRICT`, karena data transaksi tidak boleh hilang diam-diam (SRS 8.4 butir 9).

| Kode | Nama relasi                     | Entitas A (label dekat A) | Entitas B (label dekat B) | Implementasi fisik                                                          |
| ---- | ------------------------------- | ------------------------- | ------------------------- | --------------------------------------------------------------------------- |
| R1   | diberikan                       | ADMIN `N`, M:N            | PERMISSION `M`            | `admin_permissions` dengan `admin_id`, `permission_id`, `assigned_by`       |
| R2   | memiliki (identifikasi)         | VENUE `1`                 | STAND `N` (lemah)         | `stands.venue_id` NOT NULL, unik `(venue_id, stand_number)`                 |
| R3   | menjadi lokasi                  | VENUE `1`                 | EVENT `N`                 | `events.venue_id` NOT NULL, FK komposit `(id, venue_id)`                    |
| R4   | menerima                        | EVENT `1`                 | REGISTRASI `N`            | `event_registrations.event_id` dan `venue_id`, FK komposit                  |
| R5   | mendaftar                       | TENANT `1`                | REGISTRASI `N`            | `event_registrations.tenant_id` NOT NULL                                    |
| R6   | dialokasikan                    | STAND `0..1`              | REGISTRASI `0..N`         | `event_registrations.stand_id` nullable, FK komposit `(stand_id, venue_id)` |
| R7   | dibayar                         | REGISTRASI `1`            | PAYMENT `N`               | `payments.registration_id` NOT NULL                                         |
| R8   | tercatat                        | PAYMENT `1`               | PAYMENT_HISTORY `N`       | `payment_status_history.payment_id` NOT NULL                                |
| R9   | dikembalikan                    | REGISTRASI `1`            | REFUND `N`                | `payment_refunds.registration_id` NOT NULL                                  |
| R10  | menggantikan (rekursif, USULAN) | REGISTRASI `0..1`         | REGISTRASI `0..1`         | `replaces_registration_id` UNIQUE, self-FK                                  |
| R11  | memverifikasi                   | ADMIN `0..1`              | PAYMENT `0..N`            | `payments.verified_by` nullable, wajib saat `verified`                      |
| R12  | mencatat                        | ADMIN `1`                 | REFUND `0..N`             | `payment_refunds.recorded_by` NOT NULL                                      |
| R13  | melakukan                       | ADMIN `0..1`              | ACTIVITY_LOG `0..N`       | `activity_logs.actor_id` nullable (NULL untuk job sistem)                   |
| R14  | memperbarui                     | ADMIN `0..1`              | CONTENT `0..N`            | `company_contents.updated_by` nullable                                      |
| R15  | mengubah                        | ADMIN `0..1`              | PAYMENT_HISTORY `0..N`    | `payment_status_history.changed_by` nullable (NULL untuk job sistem)        |

**Catatan R10.** Relasi ini mencatat bahwa satu registrasi pengganti menggantikan satu registrasi yang dibatalkan (BR-TEN-CAN-03 dan butir 11 SRS). Tanpa relasi ini, tidak ada cara sistematis untuk melacak kewajiban pengganti.

**Catatan entitas tanpa relasi.** INQUIRY, PORTFOLIO, dan PERSONNEL sengaja tidak memiliki relasi di ERD. Ketiganya berdiri sendiri pada modul publik. PORTFOLIO tidak diberi FK ke EVENT karena SRS tidak mewajibkannya. Penambahan FK opsional dicatat pada bagian 11.

---

## 7. Aturan bisnis yang ditegakkan database

Aturan di bawah ditegakkan oleh constraint, indeks, trigger, atau fungsi di database. Frontend atau Edge Function tidak boleh menjadi satu-satunya penjaga.

| No  | Aturan                                                                                                                                                 | Mekanisme                                                                             | Sumber                                 |
| --- | ------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------- | -------------------------------------- |
| A1  | Email pendaftar unik per event, tanpa membedakan huruf besar kecil                                                                                     | Unique index `(event_id, lower(contact_email))`                                       | BR-REG-03, FR-REG-006                  |
| A2  | Satu stand hanya untuk satu registrasi aktif per event                                                                                                 | Partial unique index `(event_id, stand_id)` untuk status aktif                        | SRS 8.4 butir 15                       |
| A3  | Stand harus berasal dari venue event                                                                                                                   | FK komposit `(stand_id, venue_id)` ke `stands` dan `(event_id, venue_id)` ke `events` | SRS 13, butir 13                       |
| A4  | Event berstand wajib punya stand saat registrasi aktif. Event kuota tidak boleh punya stand                                                            | Trigger `enforce_registration_capacity`                                               | FR-TEN-004, FR-EVT-006                 |
| A5  | Kuota tidak terlampaui pada pendaftaran paralel                                                                                                        | Trigger dengan `SELECT ... FOR UPDATE` pada baris event                               | BR-REG-05, BR-REG-06, SRS 8.4 butir 10 |
| A6  | Transisi status event, registrasi, dan pembayaran hanya yang diizinkan                                                                                 | Trigger transisi per tabel                                                            | SRS 8.6                                |
| A7  | Status `confirmed` dan `cancelled` hanya diset lewat fungsi resmi                                                                                      | Trigger memeriksa flag transaksi `app.rpc`                                            | SRS 8.6, FR-PAY-003                    |
| A8  | Pembayaran `verified` wajib punya `verified_by` dan `verified_at`                                                                                      | CHECK constraint                                                                      | FR-PAY-003, BR-PAY-03                  |
| A9  | Pembayaran `rejected` wajib punya alasan                                                                                                               | CHECK constraint                                                                      | FR-PAY-004, BR-PAY-04                  |
| A10 | Nilai uang NUMERIC(14,2) dan positif. DP harus lebih kecil dari total                                                                                  | CHECK constraint                                                                      | BR-PAY-06, keputusan butir 10          |
| A11 | Riwayat status pembayaran terisi otomatis                                                                                                              | Trigger `log_payment_status`                                                          | FR-PAY-005                             |
| A12 | Riwayat pembayaran dan activity log tidak bisa diubah atau dihapus                                                                                     | Trigger `forbid_mutation`                                                             | SRS 8.4 butir 12 dan 13                |
| A13 | Setiap perubahan tabel bisnis tercatat, tanpa data pribadi                                                                                             | Trigger `audit_row_change` dengan daftar kolom PII yang dikeluarkan                   | FR-AUD-001, NFR-SEC-DAT-01             |
| A14 | Pembatalan otomatis H-7 untuk registrasi belum lunas                                                                                                   | Fungsi `auto_cancel_unpaid_registrations`, dijadwalkan pg_cron                        | FR-REG-007, BR-TEN-CAN-01              |
| A15 | Refund hanya untuk event yang dibatalkan penyelenggara, dan total tidak melebihi pembayaran terverifikasi                                              | Trigger `enforce_refund_rules`                                                        | BR-TEN-CAN-04, FR-PAY-007              |
| A16 | Pembatalan tenant dibedakan dengan jendela waktu, dan jendela yang belum ditetapkan ditolak                                                            | Fungsi `cancel_registration`                                                          | BR-TEN-CAN-02 dan 03, T7               |
| A17 | Admin tidak bisa menaikkan role atau mengubah status akun                                                                                              | Trigger `guard_admin_profiles`                                                        | FR-ADM-001, SRS 7.3                    |
| A18 | Permission admin hanya diberikan super_admin, hanya ke basic_admin, dan `admin.manage` serta `permission.manage` tidak pernah diberikan ke basic_admin | Trigger `guard_admin_permissions`                                                     | SRS 7.3 butir 3, 5, 9, 10, FR-ADM-006  |
| A19 | Akun nonaktif kehilangan akses seketika, termasuk sesi aktif                                                                                           | `is_active` dicek di setiap helper dan policy RLS                                     | SRS 7.3 butir 11, FR-AUTH-004          |
| A20 | Nomor telepon personel hanya tersimpan dan tampil bila disetujui                                                                                       | CHECK `phone IS NULL OR phone_consent` dan view publik                                | NFR-SEC-PRI-01                         |
| A21 | Data pribadi tenant dan pendaftar tidak tampil publik                                                                                                  | Tidak ada policy anon pada `tenants` dan `event_registrations`                        | NFR-SEC-PRI-02                         |
| A22 | Inquiry publik hanya masuk lewat jalur server                                                                                                          | Tidak ada grant INSERT ke `anon`. Insert dilakukan service_role                       | FR-PUB-008, keputusan SRS butir 18     |

---

## 8. DDL PostgreSQL 17

**Prasyarat.** Dokumen ini berjalan di Supabase. DDL memakai schema `auth` (tabel `auth.users` dan fungsi `auth.uid()`) dan tiga role `anon`, `authenticated`, serta `service_role`. Ekstensi tambahan tidak diperlukan. `gen_random_uuid()` sudah tersedia sejak PostgreSQL 13. Penjadwalan `auto_cancel_unpaid_registrations` memakai ekstensi `pg_cron` yang tersedia di Supabase.

**Urutan eksekusi.** Enum, tabel, indeks, fungsi helper, fungsi trigger, trigger, fungsi bisnis, view, RLS, grant, lalu seed. Fungsi tidak bisa dibuat sebelum tabel yang dirujuknya karena `check_function_bodies` aktif.

**Hasil eksekusi.** Skrip di bawah dijalankan di PostgreSQL 17.5 tanpa error. Hasilnya 16 tabel, 23 fungsi, dan 33 trigger. Skrip inilah yang diuji pada bagian 13.

```sql
-- =====================================================================
-- MG'S Event Organizer | DDL target PostgreSQL 17
-- Prasyarat: schema auth (Supabase) dengan tabel auth.users dan fungsi auth.uid()
-- Urutan: enum, tabel, indeks, fungsi, trigger, fungsi bisnis, view, RLS, grant, seed
-- =====================================================================

-- ---------------------------------------------------------------
-- 1. Tipe enum native (empat tipe stabil)
-- ---------------------------------------------------------------
CREATE TYPE event_category AS ENUM ('bazaar', 'exhibition', 'promotion', 'community_event', 'corporate_event');
CREATE TYPE tenant_type AS ENUM ('company', 'individual');
CREATE TYPE payment_plan AS ENUM ('full_payment', 'down_payment_then_balance');
CREATE TYPE payment_method AS ENUM ('bank_transfer', 'cash');

-- ---------------------------------------------------------------
-- 2. Tabel: admin dan otorisasi
-- ---------------------------------------------------------------
CREATE TABLE admin_profiles (
  id          uuid PRIMARY KEY REFERENCES auth.users (id) ON DELETE RESTRICT,
  full_name   text NOT NULL CHECK (btrim(full_name) <> ''),
  email       text NOT NULL CHECK (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  role        text NOT NULL DEFAULT 'basic_admin' CHECK (role IN ('super_admin', 'basic_admin')),
  is_active   boolean NOT NULL DEFAULT true,
  created_at  timestamptz NOT NULL DEFAULT now(),
  updated_at  timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX admin_profiles_email_uq ON admin_profiles (lower(email));

CREATE TABLE permissions (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  permission_key  text NOT NULL UNIQUE CHECK (permission_key ~ '^[a-z_]+\.[a-z_]+$'),
  description     text NOT NULL,
  created_at      timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE admin_permissions (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_id       uuid NOT NULL REFERENCES admin_profiles (id) ON DELETE RESTRICT,
  permission_id  uuid NOT NULL REFERENCES permissions (id) ON DELETE RESTRICT,
  assigned_by    uuid NOT NULL REFERENCES admin_profiles (id) ON DELETE RESTRICT,
  created_at     timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT admin_permissions_pair_uq UNIQUE (admin_id, permission_id),
  CONSTRAINT admin_permissions_no_self_chk CHECK (admin_id <> assigned_by)
);
CREATE INDEX admin_permissions_permission_idx ON admin_permissions (permission_id);

-- ---------------------------------------------------------------
-- 3. Tabel: venue, stand, event
-- ---------------------------------------------------------------
CREATE TABLE venues (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_name   text NOT NULL CHECK (btrim(venue_name) <> ''),
  address      text NOT NULL CHECK (btrim(address) <> ''),
  city         text,
  postal_code  text,
  notes        text,
  created_at   timestamptz NOT NULL DEFAULT now(),
  updated_at   timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE stands (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id      uuid NOT NULL REFERENCES venues (id) ON DELETE RESTRICT,
  stand_number  text NOT NULL CHECK (btrim(stand_number) <> ''),
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT stands_venue_number_uq UNIQUE (venue_id, stand_number),
  CONSTRAINT stands_id_venue_uq UNIQUE (id, venue_id)
);

CREATE TABLE events (
  id                     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name                   text NOT NULL CHECK (btrim(name) <> ''),
  slug                   text NOT NULL CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  description            text,
  venue_id               uuid NOT NULL REFERENCES venues (id) ON DELETE RESTRICT,
  address_override       text,
  category               event_category NOT NULL,
  event_status           text NOT NULL DEFAULT 'draft'
                         CHECK (event_status IN ('draft', 'published', 'closed', 'cancelled')),
  allocation_type        text NOT NULL CHECK (allocation_type IN ('stand', 'quota')),
  start_date             date NOT NULL,
  end_date               date NOT NULL,
  registration_deadline  timestamptz NOT NULL,
  loading_at             timestamptz NOT NULL,
  quota                  integer NOT NULL CHECK (quota >= 0),
  cover_image            text,
  created_at             timestamptz NOT NULL DEFAULT now(),
  updated_at             timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT events_slug_uq UNIQUE (slug),
  CONSTRAINT events_id_venue_uq UNIQUE (id, venue_id),
  CONSTRAINT events_date_range_chk CHECK (end_date >= start_date),
  CONSTRAINT events_loading_chk CHECK ((loading_at AT TIME ZONE 'Asia/Jakarta')::date <= start_date)
);
CREATE INDEX events_venue_idx ON events (venue_id);

-- ---------------------------------------------------------------
-- 4. Tabel: tenant
-- ---------------------------------------------------------------
CREATE TABLE tenants (
  id                    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_type           tenant_type NOT NULL,
  business_name         text NOT NULL CHECK (btrim(business_name) <> ''),
  contact_person        text NOT NULL CHECK (btrim(contact_person) <> ''),
  email                 text NOT NULL CHECK (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  phone                 text NOT NULL CHECK (phone ~ '^\+?[0-9]{8,15}$'),
  business_category     text NOT NULL CHECK (business_category IN
                        ('fashion', 'food_beverage', 'multi_product', 'beauty', 'accessories', 'handmade_product')),
  business_description  text,
  address               text NOT NULL CHECK (btrim(address) <> ''),
  tenant_status         text NOT NULL DEFAULT 'submitted'
                        CHECK (tenant_status IN ('submitted', 'approved', 'rejected', 'inactive')),
  created_at            timestamptz NOT NULL DEFAULT now(),
  updated_at            timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX tenants_email_lower_idx ON tenants (lower(email));

-- ---------------------------------------------------------------
-- 5. Tabel: registrasi tenant per event
-- ---------------------------------------------------------------
CREATE TABLE event_registrations (
  id                          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id                    uuid NOT NULL,
  venue_id                    uuid NOT NULL,
  tenant_id                   uuid NOT NULL REFERENCES tenants (id) ON DELETE RESTRICT,
  stand_id                    uuid,
  registration_code           text NOT NULL CHECK (registration_code ~ '^MGS-[A-Z0-9]{10}$'),
  contact_email               text NOT NULL CHECK (contact_email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  payment_plan                payment_plan,
  agreed_fee_amount           numeric(14, 2) CHECK (agreed_fee_amount >= 0),
  agreed_down_payment_amount  numeric(14, 2) CHECK (agreed_down_payment_amount > 0),
  registration_status         text NOT NULL DEFAULT 'submitted'
                              CHECK (registration_status IN ('submitted', 'awaiting_payment', 'confirmed', 'rejected', 'cancelled')),
  stand_allocation_status     text CHECK (stand_allocation_status IN ('held', 'allocated', 'released')),
  replaces_registration_id    uuid REFERENCES event_registrations (id) ON DELETE RESTRICT,
  replacement_required        boolean NOT NULL DEFAULT false,
  cancellation_window         text CHECK (cancellation_window IN ('tenant_over_7d', 'tenant_1_to_6d', 'system_unpaid_h7')),
  cancelled_at                timestamptz,
  cancellation_reason         text,
  created_at                  timestamptz NOT NULL DEFAULT now(),
  updated_at                  timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT er_event_venue_fk FOREIGN KEY (event_id, venue_id)
    REFERENCES events (id, venue_id) ON DELETE RESTRICT,
  CONSTRAINT er_stand_venue_fk FOREIGN KEY (stand_id, venue_id)
    REFERENCES stands (id, venue_id) ON DELETE RESTRICT,
  CONSTRAINT er_replaces_uq UNIQUE (replaces_registration_id),
  CONSTRAINT er_replaces_self_chk CHECK (replaces_registration_id IS NULL OR replaces_registration_id <> id),
  CONSTRAINT er_stand_status_chk CHECK ((stand_id IS NULL) = (stand_allocation_status IS NULL)),
  CONSTRAINT er_cancel_chk CHECK ((registration_status = 'cancelled') = (cancelled_at IS NOT NULL)),
  CONSTRAINT er_cancel_window_chk CHECK ((cancelled_at IS NULL) = (cancellation_window IS NULL)),
  CONSTRAINT er_replacement_chk CHECK (NOT replacement_required OR cancellation_window = 'tenant_1_to_6d'),
  CONSTRAINT er_fee_plan_chk CHECK (
    (payment_plan IS NULL AND agreed_fee_amount IS NULL AND agreed_down_payment_amount IS NULL)
    OR (payment_plan = 'full_payment' AND agreed_fee_amount IS NOT NULL AND agreed_down_payment_amount IS NULL)
    OR (payment_plan = 'down_payment_then_balance' AND agreed_fee_amount IS NOT NULL
        AND agreed_down_payment_amount IS NOT NULL AND agreed_down_payment_amount < agreed_fee_amount)
  )
);
CREATE UNIQUE INDEX er_contact_email_per_event_uq ON event_registrations (event_id, lower(contact_email));
CREATE UNIQUE INDEX er_active_stand_per_event_uq ON event_registrations (event_id, stand_id)
  WHERE stand_id IS NOT NULL AND registration_status IN ('submitted', 'awaiting_payment', 'confirmed');
CREATE INDEX er_event_status_idx ON event_registrations (event_id, registration_status);
CREATE INDEX er_tenant_idx ON event_registrations (tenant_id);

-- ---------------------------------------------------------------
-- 6. Tabel: pembayaran, riwayat status, refund
-- ---------------------------------------------------------------
CREATE TABLE payments (
  id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  registration_id     uuid NOT NULL REFERENCES event_registrations (id) ON DELETE RESTRICT,
  amount              numeric(14, 2) NOT NULL CHECK (amount > 0),
  payment_method      payment_method NOT NULL,
  payment_status      text NOT NULL DEFAULT 'pending'
                      CHECK (payment_status IN ('pending', 'submitted', 'verified', 'rejected')),
  payment_proof_path  text,
  verified_by         uuid REFERENCES admin_profiles (id) ON DELETE RESTRICT,
  verified_at         timestamptz,
  rejection_reason    text,
  created_at          timestamptz NOT NULL DEFAULT now(),
  updated_at          timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT payments_verified_chk CHECK (
    payment_status <> 'verified' OR (verified_by IS NOT NULL AND verified_at IS NOT NULL)),
  CONSTRAINT payments_rejected_chk CHECK (
    payment_status <> 'rejected' OR btrim(coalesce(rejection_reason, '')) <> '')
);
CREATE INDEX payments_registration_status_idx ON payments (registration_id, payment_status);

CREATE TABLE payment_status_history (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id   uuid NOT NULL REFERENCES payments (id) ON DELETE RESTRICT,
  from_status  text CHECK (from_status IS NULL OR from_status IN ('pending', 'submitted', 'verified', 'rejected')),
  to_status    text NOT NULL CHECK (to_status IN ('pending', 'submitted', 'verified', 'rejected')),
  changed_by   uuid REFERENCES admin_profiles (id) ON DELETE RESTRICT,
  reason       text,
  created_at   timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX payment_status_history_payment_idx ON payment_status_history (payment_id, created_at);

CREATE TABLE payment_refunds (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  registration_id  uuid NOT NULL REFERENCES event_registrations (id) ON DELETE RESTRICT,
  amount           numeric(14, 2) NOT NULL CHECK (amount > 0),
  reason           text NOT NULL CHECK (btrim(reason) <> ''),
  recorded_by      uuid NOT NULL REFERENCES admin_profiles (id) ON DELETE RESTRICT,
  refunded_at      timestamptz NOT NULL,
  notes            text,
  created_at       timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX payment_refunds_registration_idx ON payment_refunds (registration_id);

-- ---------------------------------------------------------------
-- 7. Tabel: inquiry, portfolio, konten publik, personel
-- ---------------------------------------------------------------
CREATE TABLE inquiries (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name            text NOT NULL CHECK (btrim(name) <> ''),
  email           text CHECK (email IS NULL OR email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  phone           text CHECK (phone IS NULL OR phone ~ '^\+?[0-9]{8,15}$'),
  subject         text NOT NULL CHECK (btrim(subject) <> ''),
  message         text NOT NULL CHECK (char_length(message) BETWEEN 1 AND 5000),
  inquiry_status  text NOT NULL DEFAULT 'new'
                  CHECK (inquiry_status IN ('new', 'in_progress', 'resolved', 'closed', 'spam')),
  created_at      timestamptz NOT NULL DEFAULT now(),
  updated_at      timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT inquiries_contact_chk CHECK (email IS NOT NULL OR phone IS NOT NULL)
);

CREATE TABLE portfolios (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title         text NOT NULL CHECK (btrim(title) <> ''),
  description   text,
  event_date    date,
  cover_image   text,
  is_published  boolean NOT NULL DEFAULT false,
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE company_contents (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  content_key    text NOT NULL UNIQUE CHECK (content_key ~ '^[a-z0-9_]+$'),
  content_value  text,
  updated_by     uuid REFERENCES admin_profiles (id) ON DELETE RESTRICT,
  updated_at     timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE company_personnel (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name      text NOT NULL CHECK (btrim(full_name) <> ''),
  job_title      text NOT NULL CHECK (btrim(job_title) <> ''),
  phone          text CHECK (phone IS NULL OR phone ~ '^\+?[0-9]{8,15}$'),
  phone_consent  boolean NOT NULL DEFAULT false,
  is_public      boolean NOT NULL DEFAULT false,
  created_at     timestamptz NOT NULL DEFAULT now(),
  updated_at     timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT company_personnel_phone_consent_chk CHECK (phone IS NULL OR phone_consent)
);

-- ---------------------------------------------------------------
-- 8. Tabel: activity log (append-only)
-- ---------------------------------------------------------------
CREATE TABLE activity_logs (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id     uuid REFERENCES admin_profiles (id) ON DELETE RESTRICT,
  action       text NOT NULL CHECK (btrim(action) <> ''),
  entity_type  text NOT NULL,
  entity_id    uuid,
  details      jsonb,
  created_at   timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX activity_logs_entity_idx ON activity_logs (entity_type, entity_id, created_at);
CREATE INDEX activity_logs_actor_idx ON activity_logs (actor_id);

-- ---------------------------------------------------------------
-- 9. Fungsi helper otorisasi (SECURITY DEFINER agar tidak rekursif terhadap RLS)
-- ---------------------------------------------------------------
CREATE OR REPLACE FUNCTION is_active_admin() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public, pg_temp AS $$
  SELECT EXISTS (SELECT 1 FROM admin_profiles a WHERE a.id = auth.uid() AND a.is_active);
$$;

CREATE OR REPLACE FUNCTION is_super_admin() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public, pg_temp AS $$
  SELECT EXISTS (
    SELECT 1 FROM admin_profiles a
     WHERE a.id = auth.uid() AND a.is_active AND a.role = 'super_admin'
  );
$$;

CREATE OR REPLACE FUNCTION has_permission(p_key text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public, pg_temp AS $$
  SELECT is_super_admin() OR EXISTS (
    SELECT 1
      FROM admin_permissions ap
      JOIN admin_profiles a ON a.id = ap.admin_id
      JOIN permissions p ON p.id = ap.permission_id
     WHERE ap.admin_id = auth.uid() AND a.is_active AND p.permission_key = p_key
  );
$$;

-- ---------------------------------------------------------------
-- 10. Fungsi trigger: updated_at dan guard otorisasi
-- ---------------------------------------------------------------
CREATE OR REPLACE FUNCTION set_updated_at() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

-- Hanya super_admin yang dapat mengubah role atau status akun.
-- auth.uid() NULL berarti jalur maintainer (SQL editor atau migrasi), bukan request klien.
CREATE OR REPLACE FUNCTION guard_admin_profiles() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF auth.uid() IS NULL THEN
    RETURN NEW;
  END IF;
  IF NOT is_super_admin()
     AND (NEW.role IS DISTINCT FROM OLD.role
          OR NEW.is_active IS DISTINCT FROM OLD.is_active
          OR NEW.id IS DISTINCT FROM OLD.id) THEN
    RAISE EXCEPTION 'hanya super_admin yang dapat mengubah role atau status akun'
      USING ERRCODE = 'insufficient_privilege';
  END IF;
  RETURN NEW;
END;
$$;

-- Opsi ketat (keputusan T5): hanya super_admin yang mengubah admin_permissions.
-- Permission admin.manage dan permission.manage tidak pernah diberikan kepada basic_admin.
CREATE OR REPLACE FUNCTION guard_admin_permissions() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
  v_role  text;
  v_key   text;
BEGIN
  IF auth.uid() IS NOT NULL AND NOT is_super_admin() THEN
    RAISE EXCEPTION 'hanya super_admin yang dapat mengubah permission admin'
      USING ERRCODE = 'insufficient_privilege';
  END IF;
  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  END IF;
  IF auth.uid() IS NULL THEN
    RETURN NEW;
  END IF;
  IF NEW.assigned_by IS DISTINCT FROM auth.uid() THEN
    RAISE EXCEPTION 'assigned_by harus sama dengan pengguna yang sedang login'
      USING ERRCODE = 'check_violation';
  END IF;
  SELECT a.role INTO v_role FROM admin_profiles a WHERE a.id = NEW.admin_id;
  IF v_role IS DISTINCT FROM 'basic_admin' THEN
    RAISE EXCEPTION 'permission hanya dapat diberikan kepada basic_admin'
      USING ERRCODE = 'check_violation';
  END IF;
  SELECT p.permission_key INTO v_key FROM permissions p WHERE p.id = NEW.permission_id;
  IF v_key IN ('admin.manage', 'permission.manage') THEN
    RAISE EXCEPTION 'permission % hanya dimiliki super_admin', v_key
      USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END;
$$;

-- ---------------------------------------------------------------
-- 11. Fungsi trigger: transisi status (sesuai SRS 8.6)
-- ---------------------------------------------------------------
CREATE OR REPLACE FUNCTION enforce_event_transition() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.event_status IS NOT DISTINCT FROM OLD.event_status THEN
    RETURN NEW;
  END IF;
  IF (OLD.event_status, NEW.event_status) IN (
       ('draft', 'published'), ('published', 'closed'), ('published', 'cancelled'),
       ('closed', 'cancelled'), ('closed', 'published')) THEN
    RETURN NEW;
  END IF;
  RAISE EXCEPTION 'transisi event_status % ke % tidak diizinkan', OLD.event_status, NEW.event_status
    USING ERRCODE = 'check_violation';
END;
$$;

-- Transisi registrasi diusulkan karena SRS 8.6 tidak merinci seluruhnya (keputusan T9).
-- Status confirmed dan cancelled hanya boleh diset oleh fungsi resmi (flag transaksi app.rpc).
CREATE OR REPLACE FUNCTION enforce_registration_transition() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.registration_status IS NOT DISTINCT FROM OLD.registration_status THEN
    RETURN NEW;
  END IF;
  IF (OLD.registration_status, NEW.registration_status) NOT IN (
       ('submitted', 'awaiting_payment'), ('submitted', 'rejected'), ('submitted', 'cancelled'),
       ('awaiting_payment', 'confirmed'), ('awaiting_payment', 'rejected'), ('awaiting_payment', 'cancelled'),
       ('confirmed', 'cancelled')) THEN
    RAISE EXCEPTION 'transisi registration_status % ke % tidak diizinkan',
      OLD.registration_status, NEW.registration_status
      USING ERRCODE = 'check_violation';
  END IF;
  IF NEW.registration_status IN ('confirmed', 'cancelled')
     AND current_setting('app.rpc', true) IS DISTINCT FROM 'ok' THEN
    RAISE EXCEPTION 'status % hanya dapat diubah melalui fungsi resmi', NEW.registration_status
      USING ERRCODE = 'insufficient_privilege';
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION enforce_payment_transition() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.payment_status IS NOT DISTINCT FROM OLD.payment_status THEN
    RETURN NEW;
  END IF;
  IF (OLD.payment_status, NEW.payment_status) IN (
       ('pending', 'submitted'), ('submitted', 'verified'),
       ('submitted', 'rejected'), ('rejected', 'submitted')) THEN
    RETURN NEW;
  END IF;
  RAISE EXCEPTION 'transisi payment_status % ke % tidak diizinkan', OLD.payment_status, NEW.payment_status
    USING ERRCODE = 'check_violation';
END;
$$;

-- ---------------------------------------------------------------
-- 12. Fungsi trigger: kuota dan alokasi stand
-- Event dikunci (FOR UPDATE) agar pendaftaran paralel untuk event yang sama berjalan berurutan.
-- ---------------------------------------------------------------
CREATE OR REPLACE FUNCTION enforce_registration_capacity() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
  v_quota       integer;
  v_type        text;
  v_active      integer;
  v_now_active  boolean;
  v_was_active  boolean := false;
BEGIN
  v_now_active := NEW.registration_status IN ('submitted', 'awaiting_payment', 'confirmed');
  IF TG_OP = 'UPDATE' THEN
    v_was_active := OLD.event_id = NEW.event_id
                    AND OLD.registration_status IN ('submitted', 'awaiting_payment', 'confirmed');
  END IF;

  SELECT e.quota, e.allocation_type INTO v_quota, v_type
    FROM events e
   WHERE e.id = NEW.event_id
   FOR UPDATE;

  IF NEW.stand_id IS NOT NULL AND v_type <> 'stand' THEN
    RAISE EXCEPTION 'event % tidak menggunakan stand', NEW.event_id
      USING ERRCODE = 'check_violation';
  END IF;
  IF v_now_active AND v_type = 'stand' AND NEW.stand_id IS NULL THEN
    RAISE EXCEPTION 'registrasi aktif pada event berstand wajib memiliki stand'
      USING ERRCODE = 'check_violation';
  END IF;
  IF v_now_active AND NOT v_was_active THEN
    SELECT count(*) INTO v_active
      FROM event_registrations r
     WHERE r.event_id = NEW.event_id
       AND r.registration_status IN ('submitted', 'awaiting_payment', 'confirmed')
       AND r.id <> NEW.id;
    IF v_active + 1 > v_quota THEN
      RAISE EXCEPTION 'kuota event % sudah penuh', NEW.event_id
        USING ERRCODE = 'check_violation';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

-- ---------------------------------------------------------------
-- 13. Fungsi trigger: refund (BR-TEN-CAN-02 sampai 04, FR-PAY-007)
-- ---------------------------------------------------------------
CREATE OR REPLACE FUNCTION enforce_refund_rules() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
  v_event_status  text;
  v_verified      numeric(14, 2);
  v_refunded      numeric(14, 2);
BEGIN
  PERFORM 1 FROM event_registrations r WHERE r.id = NEW.registration_id FOR UPDATE;

  SELECT e.event_status INTO v_event_status
    FROM event_registrations r
    JOIN events e ON e.id = r.event_id
   WHERE r.id = NEW.registration_id;
  IF v_event_status IS DISTINCT FROM 'cancelled' THEN
    RAISE EXCEPTION 'refund hanya dapat dicatat untuk event yang dibatalkan oleh penyelenggara'
      USING ERRCODE = 'check_violation';
  END IF;

  SELECT COALESCE(SUM(p.amount), 0) INTO v_verified
    FROM payments p
   WHERE p.registration_id = NEW.registration_id AND p.payment_status = 'verified';
  SELECT COALESCE(SUM(f.amount), 0) INTO v_refunded
    FROM payment_refunds f
   WHERE f.registration_id = NEW.registration_id;
  IF v_refunded + NEW.amount > v_verified THEN
    RAISE EXCEPTION 'total refund melebihi pembayaran yang telah diverifikasi'
      USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END;
$$;

-- ---------------------------------------------------------------
-- 14. Fungsi trigger: riwayat status pembayaran (FR-PAY-005)
-- ---------------------------------------------------------------
CREATE OR REPLACE FUNCTION log_payment_status() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO payment_status_history (payment_id, from_status, to_status, changed_by, reason)
    VALUES (NEW.id, NULL, NEW.payment_status, auth.uid(), NULL);
  ELSIF NEW.payment_status IS DISTINCT FROM OLD.payment_status THEN
    INSERT INTO payment_status_history (payment_id, from_status, to_status, changed_by, reason)
    VALUES (NEW.id, OLD.payment_status, NEW.payment_status, auth.uid(),
            CASE WHEN NEW.payment_status = 'rejected' THEN NEW.rejection_reason END);
  END IF;
  RETURN NULL;
END;
$$;

-- ---------------------------------------------------------------
-- 15. Fungsi trigger: audit perubahan dan append-only
-- Kolom berisi data pribadi dikeluarkan dari snapshot audit.
-- ---------------------------------------------------------------
CREATE OR REPLACE FUNCTION audit_row_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
DECLARE
  v_pii  text[] := ARRAY['email', 'contact_email', 'phone', 'contact_person',
                         'address', 'message', 'payment_proof_path'];
  v_old  jsonb;
  v_new  jsonb;
BEGIN
  IF TG_OP IN ('UPDATE', 'DELETE') THEN
    v_old := to_jsonb(OLD) - v_pii;
  END IF;
  IF TG_OP IN ('INSERT', 'UPDATE') THEN
    v_new := to_jsonb(NEW) - v_pii;
  END IF;
  INSERT INTO activity_logs (actor_id, action, entity_type, entity_id, details)
  VALUES (auth.uid(), lower(TG_OP), TG_TABLE_NAME,
          CASE WHEN TG_OP = 'DELETE' THEN OLD.id ELSE NEW.id END,
          jsonb_build_object('old', v_old, 'new', v_new));
  RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION forbid_mutation() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'tabel % bersifat append-only', TG_TABLE_NAME
    USING ERRCODE = 'insufficient_privilege';
END;
$$;

-- ---------------------------------------------------------------
-- 16. Kebijakan kewajiban H-7 (KEPUTUSAN TERBUKA T1)
-- Default konservatif: total tagihan (lunas penuh), sesuai BR-TEN-CAN-01.
-- Mengubah kebijakan cukup dengan mengganti fungsi ini.
-- ---------------------------------------------------------------
CREATE OR REPLACE FUNCTION required_amount_at_deadline(p_registration_id uuid) RETURNS numeric
LANGUAGE sql STABLE SET search_path = public, pg_temp AS $$
  SELECT r.agreed_fee_amount FROM event_registrations r WHERE r.id = p_registration_id;
$$;

-- ---------------------------------------------------------------
-- 17. Trigger: updated_at
-- ---------------------------------------------------------------
CREATE TRIGGER trg_admin_profiles_updated_at BEFORE UPDATE ON admin_profiles
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_venues_updated_at BEFORE UPDATE ON venues
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_stands_updated_at BEFORE UPDATE ON stands
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_events_updated_at BEFORE UPDATE ON events
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_tenants_updated_at BEFORE UPDATE ON tenants
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_registrations_updated_at BEFORE UPDATE ON event_registrations
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_payments_updated_at BEFORE UPDATE ON payments
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_inquiries_updated_at BEFORE UPDATE ON inquiries
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_portfolios_updated_at BEFORE UPDATE ON portfolios
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_company_personnel_updated_at BEFORE UPDATE ON company_personnel
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ---------------------------------------------------------------
-- 18. Trigger: guard otorisasi dan transisi status
-- ---------------------------------------------------------------
CREATE TRIGGER trg_admin_profiles_guard BEFORE UPDATE ON admin_profiles
  FOR EACH ROW EXECUTE FUNCTION guard_admin_profiles();
CREATE TRIGGER trg_admin_permissions_guard BEFORE INSERT OR UPDATE OR DELETE ON admin_permissions
  FOR EACH ROW EXECUTE FUNCTION guard_admin_permissions();
CREATE TRIGGER trg_events_transition BEFORE UPDATE OF event_status ON events
  FOR EACH ROW EXECUTE FUNCTION enforce_event_transition();
CREATE TRIGGER trg_registrations_capacity BEFORE INSERT OR UPDATE ON event_registrations
  FOR EACH ROW EXECUTE FUNCTION enforce_registration_capacity();
CREATE TRIGGER trg_registrations_transition BEFORE UPDATE OF registration_status ON event_registrations
  FOR EACH ROW EXECUTE FUNCTION enforce_registration_transition();
CREATE TRIGGER trg_payments_transition BEFORE UPDATE OF payment_status ON payments
  FOR EACH ROW EXECUTE FUNCTION enforce_payment_transition();
CREATE TRIGGER trg_refunds_rules BEFORE INSERT ON payment_refunds
  FOR EACH ROW EXECUTE FUNCTION enforce_refund_rules();

-- ---------------------------------------------------------------
-- 19. Trigger: riwayat pembayaran dan append-only
-- ---------------------------------------------------------------
CREATE TRIGGER trg_payments_history AFTER INSERT OR UPDATE OF payment_status ON payments
  FOR EACH ROW EXECUTE FUNCTION log_payment_status();
CREATE TRIGGER trg_activity_logs_immutable BEFORE UPDATE OR DELETE ON activity_logs
  FOR EACH ROW EXECUTE FUNCTION forbid_mutation();
CREATE TRIGGER trg_payment_history_immutable BEFORE UPDATE OR DELETE ON payment_status_history
  FOR EACH ROW EXECUTE FUNCTION forbid_mutation();

-- ---------------------------------------------------------------
-- 20. Trigger: audit perubahan tabel bisnis (FR-AUD-001)
-- ---------------------------------------------------------------
CREATE TRIGGER trg_audit_admin_profiles AFTER INSERT OR UPDATE OR DELETE ON admin_profiles
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_admin_permissions AFTER INSERT OR UPDATE OR DELETE ON admin_permissions
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_venues AFTER INSERT OR UPDATE OR DELETE ON venues
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_stands AFTER INSERT OR UPDATE OR DELETE ON stands
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_events AFTER INSERT OR UPDATE OR DELETE ON events
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_tenants AFTER INSERT OR UPDATE OR DELETE ON tenants
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_registrations AFTER INSERT OR UPDATE OR DELETE ON event_registrations
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_payments AFTER INSERT OR UPDATE OR DELETE ON payments
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_refunds AFTER INSERT OR UPDATE OR DELETE ON payment_refunds
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_inquiries AFTER INSERT OR UPDATE OR DELETE ON inquiries
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_portfolios AFTER INSERT OR UPDATE OR DELETE ON portfolios
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_company_contents AFTER INSERT OR UPDATE OR DELETE ON company_contents
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();
CREATE TRIGGER trg_audit_company_personnel AFTER INSERT OR UPDATE OR DELETE ON company_personnel
  FOR EACH ROW EXECUTE FUNCTION audit_row_change();

-- ---------------------------------------------------------------
-- 21. Fungsi bisnis (RPC). Pemanggilan dari klien wajib lewat fungsi ini.
-- ---------------------------------------------------------------

-- Pendaftaran publik. Hanya service_role (Edge Function setelah verifikasi Turnstile).
-- Tenant dipakai ulang berdasarkan email (keputusan D-A, rekomendasi, belum disepakati).
CREATE OR REPLACE FUNCTION create_registration(
  p_event_id              uuid,
  p_tenant_type           tenant_type,
  p_business_name         text,
  p_contact_person        text,
  p_email                 text,
  p_phone                 text,
  p_business_category     text,
  p_business_description  text,
  p_address               text,
  p_stand_id              uuid DEFAULT NULL
) RETURNS TABLE (out_registration_code text, out_registration_status text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
DECLARE
  v_event      events%ROWTYPE;
  v_tenant_id  uuid;
  v_code       text;
BEGIN
  SELECT * INTO v_event
    FROM events e
   WHERE e.id = p_event_id AND e.event_status = 'published'
   FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'event tidak tersedia untuk pendaftaran' USING ERRCODE = 'check_violation';
  END IF;
  IF now() >= v_event.registration_deadline THEN
    RAISE EXCEPTION 'batas waktu pendaftaran sudah lewat' USING ERRCODE = 'check_violation';
  END IF;

  SELECT t.id INTO v_tenant_id
    FROM tenants t
   WHERE lower(t.email) = lower(p_email)
   ORDER BY t.created_at
   LIMIT 1;
  IF v_tenant_id IS NULL THEN
    INSERT INTO tenants (tenant_type, business_name, contact_person, email, phone,
                         business_category, business_description, address)
    VALUES (p_tenant_type, p_business_name, p_contact_person, p_email, p_phone,
            p_business_category, p_business_description, p_address)
    RETURNING id INTO v_tenant_id;
  END IF;

  v_code := 'MGS-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10));

  INSERT INTO event_registrations (event_id, venue_id, tenant_id, stand_id, registration_code,
                                   contact_email, registration_status, stand_allocation_status)
  VALUES (v_event.id, v_event.venue_id, v_tenant_id, p_stand_id, v_code,
          p_email, 'awaiting_payment',
          CASE WHEN p_stand_id IS NULL THEN NULL ELSE 'held' END);

  RETURN QUERY SELECT v_code, 'awaiting_payment'::text;
END;
$$;

-- Pengecekan status publik: hanya mengembalikan status bila kode dan email cocok.
CREATE OR REPLACE FUNCTION check_registration_status(p_code text, p_email text)
RETURNS TABLE (out_registration_status text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public, pg_temp AS $$
  SELECT r.registration_status
    FROM event_registrations r
   WHERE r.registration_code = upper(p_code)
     AND lower(r.contact_email) = lower(p_email);
$$;

-- Admin mencatat pembayaran dan bukti yang diterima. Status awal pending, lalu submitted.
CREATE OR REPLACE FUNCTION record_payment(
  p_registration_id  uuid,
  p_amount           numeric,
  p_method           payment_method,
  p_proof_path       text
) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
DECLARE
  v_status  text;
  v_id      uuid;
BEGIN
  IF NOT has_permission('payment.record') THEN
    RAISE EXCEPTION 'tidak berwenang' USING ERRCODE = 'insufficient_privilege';
  END IF;

  SELECT r.registration_status INTO v_status
    FROM event_registrations r
   WHERE r.id = p_registration_id
   FOR UPDATE;
  IF v_status IS DISTINCT FROM 'awaiting_payment' AND v_status IS DISTINCT FROM 'confirmed' THEN
    RAISE EXCEPTION 'pembayaran hanya dapat dicatat untuk registrasi aktif'
      USING ERRCODE = 'check_violation';
  END IF;

  INSERT INTO payments (registration_id, amount, payment_method, payment_status, payment_proof_path)
  VALUES (p_registration_id, p_amount, p_method, 'pending', p_proof_path)
  RETURNING id INTO v_id;

  UPDATE payments SET payment_status = 'submitted' WHERE id = v_id;
  RETURN v_id;
END;
$$;

-- Verifikasi pembayaran. Mengonfirmasi registrasi dan mengunci stand (SRS 8.6, butir 13).
CREATE OR REPLACE FUNCTION verify_payment(p_payment_id uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
DECLARE
  v_reg  event_registrations%ROWTYPE;
BEGIN
  IF NOT has_permission('payment.verify') THEN
    RAISE EXCEPTION 'tidak berwenang' USING ERRCODE = 'insufficient_privilege';
  END IF;

  SELECT r.* INTO v_reg
    FROM event_registrations r
    JOIN payments p ON p.registration_id = r.id
   WHERE p.id = p_payment_id
   FOR UPDATE OF r;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'pembayaran tidak ditemukan' USING ERRCODE = 'no_data_found';
  END IF;
  IF v_reg.registration_status NOT IN ('awaiting_payment', 'confirmed') THEN
    RAISE EXCEPTION 'registrasi tidak aktif' USING ERRCODE = 'check_violation';
  END IF;
  IF v_reg.agreed_fee_amount IS NULL THEN
    RAISE EXCEPTION 'nominal kesepakatan belum dicatat' USING ERRCODE = 'check_violation';
  END IF;
  IF (SELECT p.payment_status FROM payments p WHERE p.id = p_payment_id) IS DISTINCT FROM 'submitted' THEN
    RAISE EXCEPTION 'pembayaran hanya dapat diverifikasi dari status submitted'
      USING ERRCODE = 'check_violation';
  END IF;

  PERFORM set_config('app.rpc', 'ok', true);

  UPDATE payments
     SET payment_status = 'verified',
         verified_by = auth.uid(),
         verified_at = now(),
         rejection_reason = NULL
   WHERE id = p_payment_id;

  UPDATE event_registrations
     SET registration_status = 'confirmed',
         stand_allocation_status = CASE WHEN stand_id IS NULL THEN NULL ELSE 'allocated' END
   WHERE id = v_reg.id;
END;
$$;

CREATE OR REPLACE FUNCTION reject_payment(p_payment_id uuid, p_reason text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
BEGIN
  IF NOT has_permission('payment.reject') THEN
    RAISE EXCEPTION 'tidak berwenang' USING ERRCODE = 'insufficient_privilege';
  END IF;
  IF (SELECT p.payment_status FROM payments p WHERE p.id = p_payment_id) IS DISTINCT FROM 'submitted' THEN
    RAISE EXCEPTION 'pembayaran hanya dapat ditolak dari status submitted'
      USING ERRCODE = 'check_violation';
  END IF;
  UPDATE payments
     SET payment_status = 'rejected', rejection_reason = p_reason
   WHERE id = p_payment_id;
END;
$$;

-- Pembatalan oleh tenant atau admin. Jendela ditentukan dari selisih hari (WIB) ke loading.
-- Jendela H-7 tepat dan H-0 atau setelahnya belum ditetapkan SRS, sehingga fungsi menolak (keputusan T7).
CREATE OR REPLACE FUNCTION cancel_registration(p_registration_id uuid, p_reason text) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
DECLARE
  v_reg           event_registrations%ROWTYPE;
  v_loading_date  date;
  v_days          integer;
  v_window        text;
BEGIN
  IF NOT has_permission('registration.cancel') THEN
    RAISE EXCEPTION 'tidak berwenang' USING ERRCODE = 'insufficient_privilege';
  END IF;

  SELECT r.* INTO v_reg
    FROM event_registrations r
   WHERE r.id = p_registration_id
   FOR UPDATE;
  IF NOT FOUND OR v_reg.registration_status NOT IN ('awaiting_payment', 'confirmed') THEN
    RAISE EXCEPTION 'registrasi tidak dapat dibatalkan' USING ERRCODE = 'check_violation';
  END IF;

  SELECT (e.loading_at AT TIME ZONE 'Asia/Jakarta')::date INTO v_loading_date
    FROM events e
   WHERE e.id = v_reg.event_id;
  v_days := v_loading_date - (now() AT TIME ZONE 'Asia/Jakarta')::date;

  IF v_days > 7 THEN
    v_window := 'tenant_over_7d';
  ELSIF v_days BETWEEN 1 AND 6 THEN
    v_window := 'tenant_1_to_6d';
  ELSE
    RAISE EXCEPTION 'jendela pembatalan pada H-7, hari loading, atau setelahnya belum ditetapkan'
      USING ERRCODE = 'check_violation';
  END IF;

  PERFORM set_config('app.rpc', 'ok', true);

  UPDATE event_registrations
     SET registration_status = 'cancelled',
         cancelled_at = now(),
         cancellation_window = v_window,
         cancellation_reason = p_reason,
         replacement_required = (v_window = 'tenant_1_to_6d'),
         stand_allocation_status = CASE WHEN stand_id IS NULL THEN NULL ELSE 'released' END
   WHERE id = p_registration_id;

  RETURN v_window;
END;
$$;

-- Kewajiban H-7 sesuai SRS 8.4 butir 14. Hanya pembayaran verified yang dihitung.
-- Registrasi tanpa nominal kesepakatan dianggap belum lunas.
-- Eksekusi harian lewat pg_cron pada pukul 00:00 WIB.
CREATE OR REPLACE FUNCTION auto_cancel_unpaid_registrations() RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
DECLARE
  v_row    record;
  v_count  integer := 0;
BEGIN
  PERFORM set_config('app.rpc', 'ok', true);

  FOR v_row IN
    SELECT r.id
      FROM event_registrations r
      JOIN events e ON e.id = r.event_id
     WHERE r.registration_status IN ('awaiting_payment', 'confirmed')
       AND (now() AT TIME ZONE 'Asia/Jakarta')::date
           >= (e.loading_at AT TIME ZONE 'Asia/Jakarta')::date - 7
       AND (
            r.agreed_fee_amount IS NULL
            OR COALESCE((SELECT SUM(p.amount) FROM payments p
                          WHERE p.registration_id = r.id AND p.payment_status = 'verified'), 0)
               < required_amount_at_deadline(r.id)
       )
     FOR UPDATE OF r SKIP LOCKED
  LOOP
    UPDATE event_registrations
       SET registration_status = 'cancelled',
           cancelled_at = now(),
           cancellation_window = 'system_unpaid_h7',
           cancellation_reason = 'belum lunas pada H-7 sebelum loading (otomatis)',
           stand_allocation_status = CASE WHEN stand_id IS NULL THEN NULL ELSE 'released' END
     WHERE id = v_row.id;

    INSERT INTO activity_logs (actor_id, action, entity_type, entity_id, details)
    VALUES (NULL, 'auto_cancel_unpaid', 'event_registrations', v_row.id,
            jsonb_build_object('reason', 'belum lunas pada H-7', 'cancelled_at', now()));

    v_count := v_count + 1;
  END LOOP;
  RETURN v_count;
END;
$$;

-- Pencatatan refund manual. Aturan batas nilai dan status event dijaga trigger enforce_refund_rules.
CREATE OR REPLACE FUNCTION record_manual_refund(
  p_registration_id  uuid,
  p_amount           numeric,
  p_reason           text,
  p_refunded_at      timestamptz,
  p_notes            text DEFAULT NULL
) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
DECLARE
  v_id  uuid;
BEGIN
  IF NOT has_permission('payment.refund') THEN
    RAISE EXCEPTION 'tidak berwenang' USING ERRCODE = 'insufficient_privilege';
  END IF;
  INSERT INTO payment_refunds (registration_id, amount, reason, recorded_by, refunded_at, notes)
  VALUES (p_registration_id, p_amount, p_reason, auth.uid(), p_refunded_at, p_notes)
  RETURNING id INTO v_id;
  RETURN v_id;
END;
$$;

-- ---------------------------------------------------------------
-- 22. View turunan (atribut derived pada ERD)
-- ---------------------------------------------------------------
CREATE VIEW v_registration_financials WITH (security_invoker = true) AS
SELECT r.id AS registration_id,
       r.event_id,
       r.agreed_fee_amount,
       COALESCE((SELECT SUM(p.amount) FROM payments p
                  WHERE p.registration_id = r.id AND p.payment_status = 'verified'), 0) AS verified_paid,
       COALESCE((SELECT SUM(f.amount) FROM payment_refunds f
                  WHERE f.registration_id = r.id), 0) AS refunded_total,
       r.agreed_fee_amount - COALESCE((SELECT SUM(p.amount) FROM payments p
                  WHERE p.registration_id = r.id AND p.payment_status = 'verified'), 0) AS outstanding_balance
  FROM event_registrations r;

CREATE VIEW v_event_capacity WITH (security_invoker = true) AS
SELECT e.id AS event_id,
       e.quota,
       COUNT(r.id) FILTER (WHERE r.registration_status IN ('submitted', 'awaiting_payment', 'confirmed'))
         AS registered_count
  FROM events e
  LEFT JOIN event_registrations r ON r.event_id = e.id
 GROUP BY e.id, e.quota;

-- Personel publik. Nomor telepon hanya tampil bila phone_consent bernilai true (NFR-SEC-PRI-01).
CREATE VIEW public_company_personnel AS
SELECT c.id,
       c.full_name,
       c.job_title,
       CASE WHEN c.phone_consent THEN c.phone END AS phone
  FROM company_personnel c
 WHERE c.is_public;

-- ---------------------------------------------------------------
-- 23. Row Level Security
-- Super admin lolos lewat has_permission. Anon hanya melihat data publik.
-- Tenant dan registrasi tidak memiliki akses anon (NFR-SEC-PRI-02).
-- ---------------------------------------------------------------
ALTER TABLE admin_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY admin_profiles_select ON admin_profiles FOR SELECT TO authenticated
  USING (is_active_admin() AND (id = auth.uid() OR is_super_admin()));
CREATE POLICY admin_profiles_update ON admin_profiles FOR UPDATE TO authenticated
  USING (is_active_admin() AND (id = auth.uid() OR is_super_admin()))
  WITH CHECK (is_active_admin() AND (id = auth.uid() OR is_super_admin()));

ALTER TABLE permissions ENABLE ROW LEVEL SECURITY;
CREATE POLICY permissions_select ON permissions FOR SELECT TO authenticated
  USING (is_active_admin());

ALTER TABLE admin_permissions ENABLE ROW LEVEL SECURITY;
CREATE POLICY admin_permissions_select ON admin_permissions FOR SELECT TO authenticated
  USING (is_active_admin() AND (admin_id = auth.uid() OR is_super_admin()));
CREATE POLICY admin_permissions_write ON admin_permissions FOR ALL TO authenticated
  USING (is_super_admin()) WITH CHECK (is_super_admin());

ALTER TABLE venues ENABLE ROW LEVEL SECURITY;
CREATE POLICY venues_anon_select ON venues FOR SELECT TO anon USING (true);
CREATE POLICY venues_select ON venues FOR SELECT TO authenticated USING (has_permission('event.read'));
CREATE POLICY venues_write ON venues FOR ALL TO authenticated
  USING (has_permission('venue.manage')) WITH CHECK (has_permission('venue.manage'));

ALTER TABLE stands ENABLE ROW LEVEL SECURITY;
CREATE POLICY stands_select ON stands FOR SELECT TO authenticated USING (has_permission('event.read'));
CREATE POLICY stands_write ON stands FOR ALL TO authenticated
  USING (has_permission('stand.manage')) WITH CHECK (has_permission('stand.manage'));

ALTER TABLE events ENABLE ROW LEVEL SECURITY;
CREATE POLICY events_anon_select ON events FOR SELECT TO anon
  USING (event_status IN ('published', 'closed'));
CREATE POLICY events_select ON events FOR SELECT TO authenticated USING (has_permission('event.read'));
CREATE POLICY events_insert ON events FOR INSERT TO authenticated WITH CHECK (has_permission('event.create'));
CREATE POLICY events_update ON events FOR UPDATE TO authenticated
  USING (has_permission('event.update')) WITH CHECK (has_permission('event.update'));

ALTER TABLE tenants ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenants_select ON tenants FOR SELECT TO authenticated USING (has_permission('tenant.read'));
CREATE POLICY tenants_insert ON tenants FOR INSERT TO authenticated WITH CHECK (has_permission('tenant.create'));
CREATE POLICY tenants_update ON tenants FOR UPDATE TO authenticated
  USING (has_permission('tenant.update')) WITH CHECK (has_permission('tenant.update'));

ALTER TABLE event_registrations ENABLE ROW LEVEL SECURITY;
CREATE POLICY registrations_select ON event_registrations FOR SELECT TO authenticated
  USING (has_permission('registration.read'));
CREATE POLICY registrations_update ON event_registrations FOR UPDATE TO authenticated
  USING (has_permission('registration.update')) WITH CHECK (has_permission('registration.update'));

ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
CREATE POLICY payments_select ON payments FOR SELECT TO authenticated USING (has_permission('payment.read'));

ALTER TABLE payment_status_history ENABLE ROW LEVEL SECURITY;
CREATE POLICY payment_history_select ON payment_status_history FOR SELECT TO authenticated
  USING (has_permission('payment.read'));

ALTER TABLE payment_refunds ENABLE ROW LEVEL SECURITY;
CREATE POLICY refunds_select ON payment_refunds FOR SELECT TO authenticated
  USING (has_permission('payment.read'));

ALTER TABLE inquiries ENABLE ROW LEVEL SECURITY;
CREATE POLICY inquiries_select ON inquiries FOR SELECT TO authenticated USING (has_permission('inquiry.read'));
CREATE POLICY inquiries_update ON inquiries FOR UPDATE TO authenticated
  USING (has_permission('inquiry.manage')) WITH CHECK (has_permission('inquiry.manage'));

ALTER TABLE portfolios ENABLE ROW LEVEL SECURITY;
CREATE POLICY portfolios_anon_select ON portfolios FOR SELECT TO anon USING (is_published);
CREATE POLICY portfolios_select ON portfolios FOR SELECT TO authenticated
  USING (is_published OR has_permission('portfolio.manage'));
CREATE POLICY portfolios_write ON portfolios FOR ALL TO authenticated
  USING (has_permission('portfolio.manage')) WITH CHECK (has_permission('portfolio.manage'));

ALTER TABLE company_contents ENABLE ROW LEVEL SECURITY;
CREATE POLICY company_contents_anon_select ON company_contents FOR SELECT TO anon USING (true);
CREATE POLICY company_contents_write ON company_contents FOR ALL TO authenticated
  USING (has_permission('content.manage')) WITH CHECK (has_permission('content.manage'));

ALTER TABLE company_personnel ENABLE ROW LEVEL SECURITY;
CREATE POLICY company_personnel_write ON company_personnel FOR ALL TO authenticated
  USING (has_permission('content.manage')) WITH CHECK (has_permission('content.manage'));

ALTER TABLE activity_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY activity_logs_select ON activity_logs FOR SELECT TO authenticated
  USING (has_permission('audit.read'));

-- ---------------------------------------------------------------
-- 24. Grant fungsi (default PUBLIC dicabut)
-- ---------------------------------------------------------------
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon, authenticated;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC, anon, authenticated;

GRANT SELECT ON venues, events, portfolios, company_contents, public_company_personnel TO anon;
GRANT SELECT, INSERT, UPDATE ON admin_profiles, admin_permissions, permissions, venues, stands,
  events, tenants, event_registrations, inquiries, portfolios, company_contents, company_personnel,
  payments, payment_status_history, payment_refunds, activity_logs TO authenticated;
GRANT SELECT ON v_registration_financials, v_event_capacity TO authenticated;

GRANT EXECUTE ON FUNCTION is_active_admin(), is_super_admin(), has_permission(text) TO authenticated;
GRANT EXECUTE ON FUNCTION record_payment(uuid, numeric, payment_method, text) TO authenticated;
GRANT EXECUTE ON FUNCTION verify_payment(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION reject_payment(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION cancel_registration(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION record_manual_refund(uuid, numeric, text, timestamptz, text) TO authenticated;
GRANT EXECUTE ON FUNCTION create_registration(uuid, tenant_type, text, text, text, text, text, text, text, uuid)
  TO service_role;
GRANT EXECUTE ON FUNCTION check_registration_status(text, text) TO service_role;
GRANT EXECUTE ON FUNCTION auto_cancel_unpaid_registrations() TO service_role;

-- ---------------------------------------------------------------
-- 25. Seed permission (data awal, bukan skema)
-- Kunci dari SRS 7.2 plus enam usulan (ditandai pada dokumen).
-- ---------------------------------------------------------------
INSERT INTO permissions (permission_key, description) VALUES
  ('dashboard.read', 'Melihat dashboard'),
  ('event.read', 'Melihat event'),
  ('event.create', 'Membuat event'),
  ('event.update', 'Memperbarui event, termasuk membuka kembali closed ke published'),
  ('event.delete', 'Menghapus event (tidak dipakai, lihat SRS 8.4 butir 9)'),
  ('registration.read', 'Melihat pendaftaran'),
  ('registration.update', 'Mengelola status pendaftaran non-keuangan'),
  ('registration.export', 'Mengekspor pendaftaran'),
  ('registration.create', 'USULAN: membuat pendaftaran manual oleh admin'),
  ('registration.cancel', 'USULAN: membatalkan pendaftaran'),
  ('payment.read', 'Melihat pembayaran'),
  ('payment.record', 'USULAN: mencatat pembayaran dan bukti'),
  ('payment.verify', 'Memverifikasi pembayaran'),
  ('payment.reject', 'Menolak pembayaran'),
  ('payment.refund', 'USULAN: mencatat refund manual'),
  ('payment.report', 'Melihat laporan pembayaran'),
  ('tenant.read', 'Melihat tenant'),
  ('tenant.create', 'Membuat tenant'),
  ('tenant.update', 'Memperbarui tenant'),
  ('tenant.delete', 'Menghapus tenant (tidak dipakai, lihat SRS 8.4 butir 9)'),
  ('venue.manage', 'USULAN: mengelola data venue'),
  ('stand.manage', 'USULAN: mengelola stand per venue'),
  ('inquiry.read', 'Melihat inquiry'),
  ('inquiry.manage', 'Mengelola inquiry'),
  ('portfolio.manage', 'Mengelola portfolio'),
  ('content.manage', 'Mengelola konten dan personel publik'),
  ('admin.manage', 'Mengelola akun admin (hanya super_admin)'),
  ('permission.manage', 'Mengelola permission (hanya super_admin)'),
  ('audit.read', 'Membaca audit log')
ON CONFLICT (permission_key) DO NOTHING;
```

---

## 9. Keamanan dan akses

**Prinsip.** RLS aktif di semua tabel. Basic admin hanya melihat dan mengubah data sesuai permission. Super admin melewati pengecekan permission lewat `has_permission`. Anon hanya melihat konten publik. Fungsi yang mengubah data kritis memeriksa permission sendiri di dalam tubuh fungsi, karena fungsi `SECURITY DEFINER` berjalan sebagai pemilik dan melewati RLS.

**Matriks akses (ringkas).**

| Tabel                    | anon                                               | authenticated (dengan permission)                                                                                    |
| ------------------------ | -------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `admin_profiles`         | tidak                                              | baca dan ubah diri sendiri. Super admin membaca dan mengubah semua. Role dan status hanya oleh super admin (trigger) |
| `permissions`            | tidak                                              | baca (admin aktif)                                                                                                   |
| `admin_permissions`      | tidak                                              | baca diri sendiri atau super admin. Tulis hanya super admin                                                          |
| `venues`                 | baca                                               | `event.read` untuk baca, `venue.manage` untuk tulis                                                                  |
| `stands`                 | tidak                                              | `event.read` untuk baca, `stand.manage` untuk tulis                                                                  |
| `events`                 | baca yang `published` atau `closed`                | `event.read`, `event.create`, `event.update`                                                                         |
| `tenants`                | tidak                                              | `tenant.read`, `tenant.create`, `tenant.update`                                                                      |
| `event_registrations`    | tidak                                              | `registration.read`, `registration.update`. Insert lewat `create_registration`                                       |
| `payments`               | tidak                                              | baca `payment.read`. Tulis hanya lewat RPC                                                                           |
| `payment_status_history` | tidak                                              | baca `payment.read`. Tidak bisa ditulis klien                                                                        |
| `payment_refunds`        | tidak                                              | baca `payment.read`. Tulis lewat `record_manual_refund`                                                              |
| `inquiries`              | tidak (insert lewat service_role)                  | `inquiry.read`, `inquiry.manage`                                                                                     |
| `portfolios`             | baca yang `is_published`                           | `portfolio.manage` untuk tulis                                                                                       |
| `company_contents`       | baca                                               | `content.manage` untuk tulis                                                                                         |
| `company_personnel`      | tidak (baca lewat view `public_company_personnel`) | `content.manage`                                                                                                     |
| `activity_logs`          | tidak                                              | `audit.read`. Tidak bisa ditulis klien                                                                               |

**Fungsi RPC yang dapat dipanggil klien.** `record_payment`, `verify_payment`, `reject_payment`, `cancel_registration`, dan `record_manual_refund` diberi grant ke `authenticated`. Setiap fungsi memeriksa permission sendiri. `create_registration`, `check_registration_status`, dan `auto_cancel_unpaid_registrations` hanya diberi grant ke `service_role`. Edge Function memanggil ketiganya setelah verifikasi Turnstile dan rate limit.

**Permukaan serangan yang sudah ditutup.**

1. Basic admin tidak bisa menaikkan role sendiri (trigger `guard_admin_profiles`).
2. Basic admin tidak bisa memberi permission (trigger `guard_admin_permissions`).
3. Basic admin tidak bisa memegang `admin.manage` atau `permission.manage` (trigger yang sama).
4. Klien tidak bisa mengubah status ke `confirmed` atau `cancelled` tanpa fungsi resmi (flag `app.rpc`).
5. Klien tidak bisa mengubah atau menghapus log (trigger `forbid_mutation`).
6. Email dan telepon tidak masuk ke `activity_logs` (daftar `v_pii` pada trigger audit).
7. Semua fungsi `SECURITY DEFINER` memakai `search_path` tetap untuk mencegah hijacking.

**Yang bergantung pada konfigurasi.** Grant default Supabase memberi hak ke `anon` dan `authenticated`. DDL mencabut hak itu lalu memberi ulang hanya yang diperlukan. Jika ada tabel baru, grant harus ditambahkan secara eksplisit. Tabel `rate_limit_hits` tidak masuk DDL ini dan harus memiliki RLS tersendiri tanpa policy untuk klien.

---

## 10. Keputusan desain dan alternatif

Bagian ini mencatat pilihan yang saya ambil, alternatif yang ditolak, dan alasannya. Keputusan yang masih menunggu owner ditandai terbuka.

| Kode | Topik                             | Alternatif                                                                                                                                      | Pilihan             | Alasan                                                                                                                                  | Status                                                                   |
| ---- | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | --------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| D-A  | Identitas tenant                  | (a) tenant baru per registrasi seperti migrasi lama. (b) tenant master, dipakai ulang berdasarkan email. (c) unique global pada `tenants.email` | (b)                 | (a) menyebabkan data ganda dan riwayat terputus. (c) gagal jika satu orang menjalankan dua usaha dengan email yang sama                 | Rekomendasi. Perlu konfirmasi owner                                      |
| D-B  | Kewajiban pada H-7                | (a) total tagihan, lunas penuh. (b) hanya nilai DP untuk paket DP                                                                               | (a) sebagai default | BR-TEN-CAN-01 memakai kata "belum lunas". (a) lebih konservatif karena tidak melindungi tenant yang hanya membayar DP                   | TERBUKA. Cukup ganti fungsi `required_amount_at_deadline` untuk mengubah |
| D-C  | Status alokasi stand              | (a) kolom tersimpan `stand_allocation_status`. (b) turunan dari `registration_status` dan pembayaran                                            | (a)                 | Status "ditahan" dan "dikunci" berbeda, dan keduanya perlu jejak waktu. Turunan tidak bisa membedakan keduanya tanpa join ke pembayaran | Diterapkan                                                               |
| D-D  | Tipe tanggal event                | (a) `timestamptz` seperti ERD lama. (b) `date` untuk tanggal mulai dan selesai                                                                  | (b)                 | Event berlangsung per hari kalender WIB. `timestamptz` menimbulkan masalah batas hari saat ditampilkan                                  | Diterapkan. Perbedaan dengan ERD lama dicatat di bagian 12               |
| D-E  | Otorisasi permission              | (a) delegasi: basic admin memberi permission miliknya (SRS 7.3 butir 10). (b) ketat: hanya super admin                                          | (b)                 | Butir 9 dan 10 SRS saling bertentangan (T5). (b) paling aman sampai owner memutuskan                                                    | TERBUKA. Ubah trigger `guard_admin_permissions` jika owner memilih (a)   |
| D-F  | Tipe status dan kategori          | (a) native enum PostgreSQL untuk semua. (b) native enum untuk kategori stabil, CHECK untuk status                                               | (b)                 | Status sering berubah dan dijaga trigger transisi. CHECK lebih mudah dimigrasi daripada `ALTER TYPE ... ADD VALUE`                      | Diterapkan, sesuai ERD lama                                              |
| D-G  | Transisi `registration_status`    | (a) hanya yang tertulis di SRS 8.6. (b) transisi tambahan yang masuk akal                                                                       | (b)                 | SRS tidak merinci transisi registrasi. Tanpa definisi, trigger tidak punya dasar                                                        | Diusulkan. Lihat daftar di fungsi `enforce_registration_transition`      |
| D-H  | Pengubahan status penting         | (a) izinkan UPDATE langsung dengan RLS. (b) wajibkan fungsi resmi                                                                               | (b)                 | Admin dengan `registration.update` bisa mengonfirmasi tanpa pembayaran terverifikasi jika (a)                                           | Diterapkan lewat flag `app.rpc`                                          |
| D-I  | Email unik untuk registrasi batal | (a) literal, berlaku juga untuk batal. (b) hanya untuk status aktif                                                                             | (a) sebagai default | Mengikuti SRS 8.4 butir 5. (b) memungkinkan daftar ulang                                                                                | TERBUKA. Lihat T8                                                        |
| D-J  | Panjang kode registrasi           | (a) 8 karakter (ERD lama). (b) 10 karakter                                                                                                      | (b)                 | Mengurangi risiko tebakan (T14)                                                                                                         | Diterapkan                                                               |
| D-K  | Jendela pembatalan H-7 tepat      | (a) anggap masuk ke jendela 1 sampai 6 hari. (b) tolak sampai ada keputusan                                                                     | (b)                 | Menebak aturan bisnis lebih berbahaya daripada menolak                                                                                  | Diterapkan. Owner perlu menetapkan                                       |
| D-L  | Batas waktu H-7                   | (a) 00:00 WIB pada tanggal H-7. (b) 23:59 WIB pada tanggal H-7                                                                                  | (a)                 | Pemeriksaan harian pada 00:00 WIB memberi kepastian kapan job berjalan                                                                  | Diterapkan. Perlu konfirmasi owner                                       |

---

## 11. Perbedaan dengan ERD lama dan migrasi

Tabel ini membandingkan desain ini dengan ERD lama dan migrasi yang disebut di dalamnya. Kolom dampak migrasi menjelaskan pekerjaan yang harus dilakukan jika database yang sudah berjalan ingin dipindahkan ke desain ini. Desain ini tidak boleh langsung menimpa database produksi.

| Topik                       | ERD lama atau migrasi                             | Desain ini                                                                                 | Dampak migrasi                                                                    |
| --------------------------- | ------------------------------------------------- | ------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------- |
| Identitas tenant            | Satu TENANT baru per registrasi                   | TENANT master, dipakai ulang per email (D-A)                                               | Lakukan dedupe data tenant yang sudah ada dan ubah `create_registration`          |
| `tenant_type`               | Kolom di `event_registrations`                    | Pindah ke `tenants`                                                                        | Salin nilai ke `tenants`, lalu hapus kolom lama                                   |
| Tanggal event               | `start_date` dan `end_date` bertipe `timestamptz` | Tipe `date`                                                                                | `ALTER COLUMN ... TYPE date USING (start_date AT TIME ZONE 'Asia/Jakarta')::date` |
| Kuota                       | Boleh NULL                                        | NOT NULL, CHECK `>= 0`                                                                     | Isi nilai untuk baris NULL sebelum constraint dibuat                              |
| Mode alokasi                | Tidak ada                                         | Kolom `allocation_type` baru                                                               | Isi sesuai event yang sudah memakai stand                                         |
| Batas pendaftaran           | Opsional                                          | NOT NULL                                                                                   | Isi untuk baris yang kosong                                                       |
| Venue registrasi            | Tidak ada                                         | Kolom `venue_id` dengan FK komposit                                                        | Isi dari `events.venue_id`, lalu buat constraint                                  |
| Kode registrasi             | 8 karakter                                        | 10 karakter, CHECK `^MGS-[A-Z0-9]{10}$`                                                    | Kode lama tidak lolos CHECK baru. Pilih regenerasi atau pelonggaran sementara     |
| Status alokasi stand        | Tidak ada                                         | `stand_allocation_status`                                                                  | Isi `held`, `allocated`, atau `released` sesuai status registrasi dan pembayaran  |
| Pembatalan                  | Hanya status dan audit                            | Kolom `cancellation_window`, `cancelled_at`, `cancellation_reason`, `replacement_required` | Kolom baru bernilai NULL. Isi dari audit log jika diperlukan                      |
| Pengganti                   | Tidak ada                                         | `replaces_registration_id` (USULAN)                                                        | Kolom baru bernilai NULL                                                          |
| Penjadwalan admin           | `assigned_by` boleh NULL                          | NOT NULL                                                                                   | Pastikan semua baris punya pemberi                                                |
| Kategori bisnis tenant      | `handmade`                                        | `handmade_product` (sesuai SRS 13.2)                                                       | `UPDATE` nilai lama                                                               |
| Permission                  | 23 dari SRS 7.2                                   | 29 (enam USULAN)                                                                           | Tambah enam baris baru                                                            |
| Permission refund           | `payment.verify`                                  | `payment.refund` (USULAN)                                                                  | Ubah policy dan fungsi                                                            |
| Personel publik             | Tidak ada                                         | Tabel `company_personnel` (USULAN)                                                         | Tabel baru, isi dengan data yang disetujui                                        |
| `portfolios.event_date`     | Waktu                                             | Tipe `date`                                                                                | `ALTER COLUMN ... TYPE date`                                                      |
| Kolom personel              | Tidak ada                                         | `job_title` (bukan `position`, agar tidak bertabrakan dengan keyword)                      | Hanya berlaku untuk tabel baru                                                    |
| Audit inquiry               | Tidak ada trigger                                 | Trigger `audit_row_change` ditambahkan                                                     | Berlaku mulai migrasi baru                                                        |
| Detail audit                | Snapshot baris lengkap                            | Kolom PII dikeluarkan                                                                      | Log lama tidak diubah. Tinjau dengan owner apakah perlu dibersihkan               |
| Riwayat pembayaran          | Trigger ubah dan hapus ditolak                    | Trigger `forbid_mutation` juga untuk `payment_status_history`                              | Tambah trigger                                                                    |
| Konfirmasi registrasi       | `UPDATE` langsung diizinkan dengan RLS            | Hanya lewat fungsi (flag `app.rpc`)                                                        | Ubah aplikasi agar memanggil RPC                                                  |
| Verifikasi ulang pembayaran | Tidak diperiksa                                   | Status harus `submitted`                                                                   | Tidak ada dampak data. Hanya perilaku fungsi                                      |
| Views turunan               | Tidak ada                                         | `v_registration_financials`, `v_event_capacity`, `public_company_personnel`                | View baru                                                                         |

**Usulan yang belum diterapkan.** FK opsional `portfolios.event_id` ke `events` belum dibuat. SRS tidak mewajibkannya. Galeri dokumentasi per portfolio juga belum dimodelkan karena SRS hanya menyebut `cover_image`, sedangkan kata "dokumentasi" berbentuk jamak.

---

## 12. Gap, pertanyaan terbuka, dan tindak lanjut

### 12.1 Pertanyaan untuk owner

Pertanyaan ini perlu dijawab sebelum migrasi produksi dibuat. Setiap jawaban yang berbeda dari rekomendasi di bagian 10 cukup mengubah satu fungsi atau satu trigger.

| No  | Pertanyaan                                                                                               | Dampak jika berbeda dari rekomendasi       |
| --- | -------------------------------------------------------------------------------------------------------- | ------------------------------------------ |
| Q1  | Pada H-7, apakah tenant wajib lunas penuh atau cukup DP? (T1, D-B)                                       | Ubah `required_amount_at_deadline`         |
| Q2  | Apa jendela pembatalan pada tepat H-7, dan pada hari loading atau setelahnya? (T7)                       | Ubah `cancel_registration`                 |
| Q3  | Apakah tenant yang sudah dibatalkan boleh mendaftar ulang dengan email yang sama? (T8, D-I)              | Ubah indeks unik email menjadi partial     |
| Q4  | Apakah basic admin boleh memberi permission yang dimilikinya? (T5, D-E)                                  | Ubah trigger `guard_admin_permissions`     |
| Q5  | Apakah dua tenant dengan email sama dianggap satu usaha? (D-A)                                           | Ubah logika reuse di `create_registration` |
| Q6  | Venue mana yang benar: SRS atau memori proyek? (T10)                                                     | Data seed                                  |
| Q7  | Apakah status `submitted` dipakai untuk pendaftaran yang belum diterima admin? (T9)                      | Ubah default kolom dan transisi            |
| Q8  | Apakah enam permission USULAN disetujui?                                                                 | Ubah seed dan policy                       |
| Q9  | Apakah loading boleh terjadi pada hari yang sama dengan `start_date`?                                    | Ubah CHECK `events_loading_chk`            |
| Q10 | Apakah kode registrasi boleh berubah ke 10 karakter, dan bagaimana kode lama ditangani? (T14, bagian 11) | Migrasi dan regex CHECK                    |

### 12.2 Gap teknis yang belum tertutup

| No  | Gap                                                                       | Dampak                                                                           | Rencana                                                                       |
| --- | ------------------------------------------------------------------------- | -------------------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| G1  | Login dan logout belum masuk `activity_logs` (T13)                        | FR-AUD-001 belum terpenuhi                                                       | Gunakan Supabase Auth hook atau RPC `log_auth_event` yang dipanggil klien     |
| G2  | Pembuatan akun Basic Admin oleh super admin belum punya fungsi di DDL     | Alur FR-ADM-003 belum lengkap                                                    | Edge Function dengan Auth Admin API, lalu insert `admin_profiles`             |
| G3  | Penjadwalan `auto_cancel_unpaid_registrations` belum dikonfigurasi di DDL | Job tidak berjalan otomatis                                                      | `SELECT cron.schedule(...)` pada 00:00 WIB dengan zona waktu cron yang sesuai |
| G4  | Turnstile, honeypot, dan rate limit belum diverifikasi                    | FR-PUB-008 belum terukur                                                         | Edge Function dan pengujian tersendiri                                        |
| G5  | RLS Storage bucket dari migrasi 0003 belum diverifikasi ulang             | Bukti pembayaran belum terbukti privat                                           | Pengujian terpisah dengan akses anon                                          |
| G6  | Konkurensi pendaftaran paralel belum diuji dengan beban                   | Penguncian baris secara logika sudah ada, tetapi belum dibuktikan di bawah beban | Uji beban dengan banyak koneksi paralel                                       |
| G7  | `rate_limit_hits` belum punya RLS tersendiri dalam DDL ini                | Tabel bisa terbaca klien jika grant default aktif                                | Tambahkan `ENABLE ROW LEVEL SECURITY` tanpa policy                            |
| G8  | Seed venue, event, dan stand belum dibuat                                 | Data awal dari SRS 13 belum masuk                                                | Tunggu Q6                                                                     |
| G9  | Edge Function yang mengurus nomor WhatsApp admin dari konfigurasi         | Di luar cakupan database                                                         | Konfigurasi di environment, bukan di kode                                     |

### 12.3 Catatan tentang dokumen lama

ERD lama memuat bagian yang berulang: bagian 7 butir 12 sampai 15 muncul dua kali, bagian 12 dan kalimat pada bagian 3 juga berulang. Dokumen ini membersihkan pengulangan tersebut. Isi yang bertentangan dengan migrasi tetap dicatat pada bagian 11.

---

## 13. Verifikasi

### 13.1 Cara uji

Skrip DDL dimuat ke **PostgreSQL 17.5** menggunakan PGlite 0.3.16, yaitu build WebAssembly dari PostgreSQL 17.5. Pengujian dijalankan dengan Node.js 22. Stub Supabase memakai tiga role dan schema `auth` sederhana. `auth.uid()` membaca `request.jwt.claim.sub`. Pengujian peran memakai `SET ROLE anon` dan `SET ROLE authenticated`.

### 13.2 Hasil

| Kelompok  | Cakupan                                                      | Jumlah | Hasil                 |
| --------- | ------------------------------------------------------------ | ------ | --------------------- |
| A         | Otorisasi admin dan permission                               | 9      | 9 lolos               |
| B         | Venue, stand, dan event (constraint dan transisi)            | 5      | 5 lolos               |
| C         | Registrasi: email, stand, kuota, venue                       | 12     | 12 lolos              |
| D         | Pembayaran: verifikasi, penolakan, riwayat, lock status      | 11     | 11 lolos              |
| E         | Refund: aturan event, batas nilai, permission, view keuangan | 6      | 6 lolos               |
| F         | Pembatalan: jendela, kuota, pengganti, pelepasan stand       | 8      | 8 lolos               |
| G         | Auto-cancel H-7 dan audit                                    | 7      | 7 lolos               |
| H         | Append-only dan privasi audit                                | 3      | 3 lolos               |
| I         | Personel publik dan persetujuan telepon                      | 4      | 4 lolos               |
| J         | RLS untuk anon, basic, dan super admin                       | 5      | 5 lolos               |
| **Total** |                                                              | **70** | **70 lolos, 0 gagal** |

Angka 70 mencakup langkah persiapan yang juga berupa pemeriksaan (misalnya G00 dan F05). Log lengkap ada di luar dokumen ini.

### 13.3 Yang tidak diuji

1. Perilaku pada server PostgreSQL 17 native. Yang diuji adalah build WASM dari PostgreSQL 17.5.
2. Autentikasi Supabase asli. Stub `auth.uid()` hanya meniru klaim JWT.
3. Konkurensi nyata. Penguncian `FOR UPDATE` sudah ada di kode, tetapi pengujian paralel tidak dilakukan (G6).
4. `pg_cron`. Fungsi dipanggil manual.
5. Storage, Edge Function, dan Turnstile (G4, G5).
6. Migrasi dari database lama. Tidak ada diff terhadap migrasi 0001 sampai 0003 (T12).

### 13.4 Verifikasi diagram

SVG dirender ke PNG dengan cairosvg untuk memeriksa tumpang tindih antar bentuk. File draw.io diuji sebagai XML yang valid. Atribut, relasi, dan kardinalitas di diagram diambil dari struktur yang sama dengan DDL. Pemeriksaan ini tidak memverifikasi tampilan di aplikasi draw.io secara langsung.

---

## 14. Berkas

| Berkas                           | Isi                                                        |
| -------------------------------- | ---------------------------------------------------------- |
| `ERD_MGS_EVENT_ORGANIZER.svg`    | Diagram Chen. Dapat dibuka di browser atau editor SVG      |
| `ERD_MGS_EVENT_ORGANIZER.drawio` | Diagram Chen dengan elemen native draw.io yang bisa diedit |
| `ERD_MGS_EVENT_ORGANIZER.md`     | Dokumen ini, termasuk DDL lengkap pada bagian 8            |

Diagram SVG dan draw.io dihasilkan dari sumber yang sama, sehingga keduanya selalu sejalan. Jika struktur berubah, perbarui sumber dan hasilkan ulang kedua berkas.
