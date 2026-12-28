# ERD Konseptual — MG'S Event Organizer

Notasi: **Chen** (entitas, atribut, relasi). Dibuat dari SRS v1.2.9 (bagian 8) dan skema
`supabase/migrations/` (0001–0003). Dokumen ini adalah **desain konseptual**; diagram grafis
dan diagram visualnya ada di `ERD_chen.svg`. Bagian 9 menjelaskan cara mengeditnya.

---

## 1. Legenda notasi Chen

| Simbol                  | Arti                                                          |
| ----------------------- | ------------------------------------------------------------- |
| Persegi panjang         | Entitas kuat                                                  |
| Persegi panjang ganda   | Entitas lemah (identitasnya bergantung pada entitas induk)    |
| Belah ketupat           | Relasi                                                        |
| Belah ketupat ganda     | Relasi identifikasi (menghubungkan entitas lemah ke induknya) |
| Oval                    | Atribut                                                       |
| Oval dengan garis bawah | Atribut kunci (candidate key)                                 |
| Oval putus-putus        | Atribut turunan (derived), dihitung dari data lain            |
| Oval berlapis ganda     | Atribut multivalued (tidak ada di desain ini)                 |
| Garis ganda             | Partisipasi total (setiap instans wajib ikut relasi)          |
| Garis tunggal           | Partisipasi parsial (boleh tidak ikut)                        |
| 1, N, M                 | Kardinalitas                                                  |

---

## 2. Daftar entitas

| #   | Entitas         | Jenis                              | Sumber skema             | Kunci                              |
| --- | --------------- | ---------------------------------- | ------------------------ | ---------------------------------- |
| E1  | ADMIN           | Kuat                               | `admin_profiles`         | `id` (sama dengan `auth.users.id`) |
| E2  | PERMISSION      | Kuat                               | `permissions`            | `permission_key`                   |
| E3  | VENUE           | Kuat                               | `venues`                 | `id`                               |
| E4  | STAND           | **Lemah** (identitas dari VENUE)   | `stands`                 | (VENUE, `stand_number`)            |
| E5  | EVENT           | Kuat                               | `events`                 | `id`, `slug`                       |
| E6  | TENANT          | Kuat                               | `tenants`                | `id`                               |
| E7  | REGISTRATION    | Kuat (entitas asosiatif)           | `event_registrations`    | `id`, `registration_code`          |
| E8  | PAYMENT         | Kuat                               | `payments`               | `id`                               |
| E9  | PAYMENT_HISTORY | **Lemah** (identitas dari PAYMENT) | `payment_status_history` | (PAYMENT, urutan waktu)            |
| E10 | REFUND          | Kuat                               | `payment_refunds`        | `id`                               |
| E11 | INQUIRY         | Kuat                               | `inquiries`              | `id`                               |
| E12 | PORTFOLIO       | Kuat                               | `portfolios`             | `id`                               |
| E13 | CONTENT         | Kuat                               | `company_contents`       | `content_key`                      |
| E14 | ACTIVITY_LOG    | Kuat (append-only)                 | `activity_logs`          | `id`                               |

Catatan: `rate_limit_hits` (migrasi 0003) adalah tabel infrastruktur untuk rate limit, bukan
entitas bisnis, sehingga tidak dimasukkan ke ERD konseptual.

---

## 3. Atribut per entitas

Format: **nama** (tipe konseptual) — keterangan. Atribut kunci ditandai **[K]**, turunan **[T]**.

### E1 ADMIN

- **[K] id** (UUID) — identik dengan akun Supabase Auth
- full_name (teks)
- email (teks, unik)
- role (enum: `super_admin`, `basic_admin`)
- is_active (boolean)
- created_at, updated_at (waktu)

### E2 PERMISSION

- **[K] permission_key** (teks, unik) — contoh: `event.update`, `payment.verify`
- description (teks)
- created_at (waktu)

Catatan: `id` (UUID) tetap ada sebagai surrogate key di skema, tetapi di ERD konseptual
`permission_key` yang dipakai sebagai identitas.

### E3 VENUE

- **[K] id** (UUID)
- venue_name (teks)
- address (teks)
- city (teks, opsional)
- postal_code (teks, opsional)
- notes (teks, opsional)
- created_at, updated_at (waktu)

### E4 STAND (entitas lemah)

- **[K parsial] stand_number** (teks) — unik _dalam_ satu VENUE
- created_at, updated_at (waktu)

Identitas lengkap = (VENUE, stand_number). Nomor stand dipakai berulang di setiap event
pada gedung yang sama (keputusan butir 13 SRS).

### E5 EVENT

- **[K] id** (UUID)
- **[K alternatif] slug** (teks, unik)
- name (teks)
- description (teks, opsional)
- start_date, end_date (waktu, WIB) — aturan: end_date ≥ start_date
- registration_deadline (waktu, opsional)
- loading_at (waktu) — hari barang masuk gedung; dasar H-7 auto-cancel
- address_override (teks, opsional) — kosong berarti alamat mengikuti VENUE (butir 22)
- category (enum: `bazaar`, `exhibition`, `promotion`, `community_event`, `corporate_event`)
- event_status (enum: `draft`, `published`, `closed`, `cancelled`)
- quota (bilangan bulat, opsional) — kosong = tanpa batas
- cover_image (teks, opsional)
- created_at, updated_at (waktu)
- **[T] registered_count** — jumlah REGISTRATION aktif (submitted, awaiting_payment, confirmed)

### E6 TENANT

- **[K] id** (UUID)
- business_name (teks)
- contact_person (teks)
- email (teks) — tidak unik; satu tenant bisa mendaftar ke banyak event (lihat bagian 8)
- phone (teks, opsional)
- business_category (enum: `fashion`, `food_beverage`, `multi_product`, `beauty`, `accessories`, `handmade`)
- business_description (teks, opsional)
- address (teks, opsional)
- tenant_status (enum: `submitted`, `approved`, `rejected`, `inactive`)
- created_at, updated_at (waktu)

### E7 REGISTRATION (entitas asosiatif EVENT–TENANT)

- **[K] id** (UUID)
- **[K alternatif] registration_code** (teks, unik) — format `MGS-XXXXXXXX`
- tenant_type (enum: `company`, `individual`)
- contact_email (teks) — unik per EVENT (case-insensitive)
- payment_plan (enum: `full_payment`, `down_payment_then_balance`, opsional)
- agreed_fee_amount (desimal NUMERIC(14,2), opsional) — total tagihan yang disepakati
- agreed_down_payment_amount (desimal, opsional) — nilai DP; ≤ agreed_fee_amount
- registration_status (enum: `submitted`, `awaiting_payment`, `confirmed`, `rejected`, `cancelled`)
- created_at, updated_at (waktu)
- **[T] verified_paid** — jumlah PAYMENT berstatus `verified`
- **[T] outstanding_balance** — agreed_fee_amount − verified_paid

### E8 PAYMENT

- **[K] id** (UUID)
- amount (desimal NUMERIC(14,2)) — > 0
- payment_method (enum: `bank_transfer`, `cash`)
- payment_status (enum: `pending`, `submitted`, `verified`, `rejected`)
- payment_proof_path (teks, opsional) — lokasi objek di bucket privat
- verified_at (waktu, opsional)
- rejection_reason (teks, wajib jika `rejected`)
- created_at, updated_at (waktu)

### E9 PAYMENT_HISTORY (entitas lemah dari PAYMENT)

- **[K parsial] created_at** (waktu) — urutan perubahan dalam satu PAYMENT
- from_status (enum status pembayaran, opsional untuk entri pertama)
- to_status (enum status pembayaran)
- reason (teks, opsional)

Dicatat otomatis oleh trigger; tidak dapat diubah atau dihapus (append-only).

### E10 REFUND

- **[K] id** (UUID)
- amount (desimal NUMERIC(14,2)) — > 0
- reason (teks)
- refunded_at (waktu, opsional) — diisi saat dana benar-benar dikembalikan
- notes (teks, opsional)
- created_at (waktu)

### E11 INQUIRY

- **[K] id** (UUID)
- name (teks)
- email (teks, opsional)
- phone (teks, opsional) — minimal salah satu dari email atau phone wajib ada
- subject (teks)
- message (teks)
- inquiry_status (teks) — nilai belum ditetapkan di SRS
- created_at, updated_at (waktu)

### E12 PORTFOLIO

- **[K] id** (UUID)
- title (teks)
- description (teks, opsional)
- event_date (waktu, opsional)
- cover_image (teks, opsional)
- is_published (boolean)
- created_at, updated_at (waktu)

### E13 CONTENT

- **[K] content_key** (teks, unik) — contoh: `jadwal_bazaar`, `info_perusahaan`
- content_value (teks, opsional)
- updated_at (waktu)

### E14 ACTIVITY_LOG

- **[K] id** (UUID)
- action (teks) — contoh: `insert`, `update`, `auto_cancel_unpaid`
- entity_type (teks) — nama entitas yang diubah
- entity_id (UUID, opsional)
- details (JSON, opsional) — nilai lama dan baru
- created_at (waktu)

Append-only. `actor_id` ada di skema tetapi kosong untuk aksi sistem (lihat relasi R12).

---

## 4. Relasi

Format: **nama relasi** (entitas A, kardinalitas) — (entitas B, kardinalitas), partisipasi.

### R2 — memberikan (ternary) ADMIN (penerima) — PERMISSION — ADMIN (pemberi)

- Kardinalitas: M : N : 1 (satu permission bisa dimiliki banyak admin; satu pemberian dicatat satu pemberi)
- Atribut relasi: created_at
- Partisipasi: ADMIN penerima parsial, PERMISSION parsial, ADMIN pemberi parsial
- Aturan (bukan kardinalitas, tapi wajib ditegakkan): pemberi harus memiliki permission yang diberikan; Basic Admin tidak boleh memberi ke diri sendiri atau ke Super Admin (SRS 7.3)

### R3 — menyelenggarakan (1 : N) VENUE — EVENT

- VENUE parsial (venue boleh belum dipakai)
- EVENT **total** (setiap event wajib punya venue)

### R4 — memiliki (1 : N, identifikasi) VENUE — STAND

- Relasi identifikasi (belah ketupat ganda)
- VENUE parsial; STAND **total** (stand tidak ada tanpa venue)

### R5 — menerima (1 : N) EVENT — REGISTRATION

- EVENT parsial (event boleh belum punya pendaftar)
- REGISTRATION **total**

### R6 — melakukan (1 : N) TENANT — REGISTRATION

- TENANT parsial (tenant boleh belum mendaftar)
- REGISTRATION **total**
- Catatan: M:N antara EVENT dan TENANT diwujudkan lewat REGISTRATION (R5 + R6)

### R7 — dialokasikan (N : 0..1) REGISTRATION — STAND

- Kardinalitas: N : 1 (banyak registrasi bisa berbeda event dan memakai stand yang sama; satu registrasi paling banyak satu stand)
- REGISTRATION parsial (tidak semua event punya stand); STAND parsial
- Aturan: satu STAND hanya boleh dipakai satu REGISTRATION aktif per EVENT (ditegakkan oleh unique index)

### R8 — dibayar (1 : N) REGISTRATION — PAYMENT

- REGISTRATION parsial (belum ada pembayaran saat status `awaiting_payment`)
- PAYMENT **total** (pembayaran selalu milik satu registrasi)

### R9 — mencatat riwayat (1 : N, identifikasi) PAYMENT — PAYMENT_HISTORY

- Relasi identifikasi
- PAYMENT parsial (pembayaran yang belum berubah belum punya riwayat); PAYMENT_HISTORY **total**

### R10 — dikembalikan (1 : N) REGISTRATION — REFUND

- REGISTRATION parsial; REFUND **total**

### R11 — memverifikasi (1 : N) ADMIN — PAYMENT

- ADMIN parsial; PAYMENT parsial (kosong sampai status `verified`)
- Berlaku untuk pembayaran yang sudah terverifikasi

### R12 — melakukan (1 : N) ADMIN — ACTIVITY_LOG

- ADMIN parsial (`actor_id` kosong untuk aksi sistem seperti auto-cancel)
- ACTIVITY_LOG parsial

### R13 — mencatat refund (1 : N) ADMIN — REFUND

- ADMIN parsial (tidak semua admin mencatat refund); REFUND **total** (`recorded_by` wajib)

### R14 — memperbarui (1 : N) ADMIN — CONTENT

- ADMIN parsial, CONTENT parsial (`updated_by` boleh kosong)

### R15 — tercatat (polimorfik) ACTIVITY_LOG — \* (semua entitas)

- Direpresentasikan lewat `entity_type` + `entity_id`, **bukan** foreign key
- Relasi ini tidak punya kardinalitas tetap di database; didokumentasikan sebagai referensi logis

---

## 5. Ringkasan kardinalitas

| Relasi | Entitas A        | Kard.            | Entitas B       | Partisipasi A | Partisipasi B |
| ------ | ---------------- | ---------------- | --------------- | ------------- | ------------- |
| R2     | ADMIN (penerima) | M                | PERMISSION      | parsial       | parsial       |
| R3     | VENUE            | 1                | EVENT           | parsial       | **total**     |
| R4     | VENUE            | 1 (identifikasi) | STAND           | parsial       | **total**     |
| R5     | EVENT            | 1                | REGISTRATION    | parsial       | **total**     |
| R6     | TENANT           | 1                | REGISTRATION    | parsial       | **total**     |
| R7     | REGISTRATION     | N                | STAND           | parsial       | parsial       |
| R8     | REGISTRATION     | 1                | PAYMENT         | parsial       | **total**     |
| R9     | PAYMENT          | 1 (identifikasi) | PAYMENT_HISTORY | parsial       | **total**     |
| R10    | REGISTRATION     | 1                | REFUND          | parsial       | **total**     |
| R11    | ADMIN            | 1                | PAYMENT         | parsial       | parsial       |
| R12    | ADMIN            | 1                | ACTIVITY_LOG    | parsial       | parsial       |
| R13    | ADMIN            | 1                | REFUND          | parsial       | **total**     |
| R14    | ADMIN            | 1                | CONTENT         | parsial       | parsial       |

---

## 6. Atribut turunan (derived)

| Atribut             | Entitas      | Rumus                               | Dipakai untuk                     |
| ------------------- | ------------ | ----------------------------------- | --------------------------------- |
| registered_count    | EVENT        | jumlah REGISTRATION aktif           | cek kuota (`create_registration`) |
| verified_paid       | REGISTRATION | Σ PAYMENT.amount, status `verified` | auto-cancel H-7                   |
| outstanding_balance | REGISTRATION | agreed_fee_amount − verified_paid   | laporan piutang                   |

Atribut turunan **tidak disimpan** sebagai kolom. Dihitung saat dibutuhkan, supaya tidak
menyimpang dari data pembayaran yang sebenarnya.

---

## 7. Aturan bisnis yang tidak bisa diekspresikan kardinalitas

Aturan ini wajib ditegakkan di database (sudah ada di migrasi 0001–0002):

1. Satu STAND hanya dialokasikan ke satu REGISTRATION aktif per EVENT (unique index parsial).
2. Email REGISTRATION unik per EVENT, tidak peka huruf besar/kecil (BR-REG-03).
3. Transisi status mengikuti aturan 8.6 (EVENT, PAYMENT, dan REGISTRATION).
4. PAYMENT `verified` wajib punya `verified_by` dan `verified_at`.
5. PAYMENT `rejected` wajib punya `rejection_reason`.
6. DP tidak boleh lebih besar dari total tagihan.
7. Kuota dicek dan dikunci per EVENT saat pendaftaran baru.
8. Pembatalan otomatis H-7 hanya menghitung PAYMENT `verified`.
9. ACTIVITY_LOG dan PAYMENT_HISTORY tidak dapat diubah atau dihapus.
10. Basic Admin tidak dapat mengubah atau memberi permission yang bukan miliknya (R2).

---

## 8. Keputusan desain dan asumsi yang masih terbuka

| #   | Topik                                                                 | Status                            | Dampak pada ERD                                                                                            |
| --- | --------------------------------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| D1  | REGISTRATION dimodelkan sebagai entitas asosiatif, bukan relasi murni | Keputusan                         | Diperlukan karena REGISTRATION punya relasi ke PAYMENT, REFUND, dan STAND                                  |
| D2  | TENANT per registrasi (tidak dideduplikasi)                           | **Terbuka**                       | Jika dideduplikasi, R6 menjadi 1 TENANT : N REGISTRATION tetap, tapi data tenant dipakai ulang antar event |
| D3  | Pencatatan dan verifikasi pembayaran memakai `payment.verify`         | Asumsi                            | Tidak mengubah ERD; memengaruhi matriks permission                                                         |
| D4  | Transisi `registration_status`                                        | Asumsi (SRS 8.6 tidak merinci)    | Tidak mengubah ERD; memengaruhi aturan transisi                                                            |
| D5  | `business_category` mengikuti daftar produk 13.2                      | Asumsi                            | Nilai enum TENANT                                                                                          |
| D6  | Nilai `inquiry_status`                                                | **Belum ditetapkan**              | Atribut INQUIRY masih teks bebas                                                                           |
| D7  | Email REGISTRATION unik termasuk yang dibatalkan                      | Konsekuensi literal BR-REG-03     | Tenant yang dibatalkan tidak bisa mendaftar ulang dengan email yang sama                                   |
| D8  | ACTIVITY_LOG memakai referensi polimorfik                             | Keputusan                         | Tidak ada FK; integritas dijaga aplikasi                                                                   |
| D9  | Login dan logout tidak tercatat di database                           | **Terbuka** (FR-AUD-001)          | Perlu sumber lain (log auth atau aplikasi)                                                                 |
| D10 | Permission untuk refund                                               | Asumsi (memakai `payment.verify`) | Sama dengan D3                                                                                             |

---

## 9. Diagram grafis dan cara mengeditnya

Diagram sudah tersedia di `ERD_chen.svg`. Untuk mengedit, impor SVG ke draw.io atau Figma. Pengelompokan modul di bawah tetap berlaku sebagai acuan.

Panduan awal (sudah diterapkan di SVG):

Diagram Chen digambar dari bagian 2–5 di alat seperti draw.io atau Lucidchart:

1. Gambar 14 entitas (E1–E14), entitas lemah dengan persegi ganda (E4, E9).
2. Gambar atribut sebagai oval di sekitar entitas. Atribut kunci digarisbawahi, atribut turunan dengan garis putus-putus.
3. Gambar relasi sebagai belah ketupat (R2 ternary, R4 dan R9 identifikasi dengan belah ketupat ganda).
4. Tulis kardinalitas di setiap sisi, dan partisipasi total dengan garis ganda.

Rekomendasi: kelompokkan per modul agar diagram tidak terlalu padat:

- **Modul admin dan akses:** E1, E2, R1/R2, R12, R14
- **Modul event:** E3, E4, E5, R3, R4, R5
- **Modul pendaftaran dan pembayaran:** E6, E7, E8, E9, E10, R6, R7, R8, R9, R10, R11, R13
- **Modul publik:** E11, E12, E13
- **Modul audit:** E14, R15 (dihubungkan secara logis, bukan garis)

---

## 10. Hubungan dengan dokumen lain

- SRS bagian 8.2 (daftar entitas) dan 8.4 (aturan integritas) menjadi sumber utama.
- Migrasi `supabase/migrations/20261225120000_init_schema.sql` mengimplementasikan ERD ini secara fisik.
- ERD ini konseptual: tipe data, index, dan policy RLS ada di level fisik (migrasi), bukan di sini.
