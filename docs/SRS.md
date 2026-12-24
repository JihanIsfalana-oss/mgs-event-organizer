SOFTWARE REQUIREMENTS SPECIFICATION (SRS)

MG’S EVENT ORGANIZER

Company Profile Website & Event Management System

Informasi Dokumen| Keterangan
Nama Sistem| MG’S Event Organizer — Company Profile & Event Management System
Nama Perusahaan| MG’S Event Organizer
Identitas Brand| Majestic Grande (sesuai logo terlampir)
Versi Dokumen| 1.2.3
Status| Revised Draft
Tanggal Pembaruan| 24 Desember 2026
Standar Acuan| IEEE 29148-inspired SRS structure
Database| PostgreSQL
Backend Platform| Supabase
Frontend| React + Vite + TypeScript
Styling| Tailwind CSS
Deployment Frontend| Cloudflare Pages

---

1. INTRODUCTION

1.1 Purpose

Dokumen Software Requirements Specification (SRS) ini menjelaskan kebutuhan perangkat lunak untuk pengembangan Company Profile Website & Event Management System milik MG’S Event Organizer.

Sistem dirancang untuk menjadi platform digital perusahaan yang menyediakan informasi profil perusahaan, layanan, portofolio kegiatan, jadwal event, serta fasilitas pengelolaan operasional event melalui dashboard administrator.

Dokumen ini menjadi acuan bagi proses:

- Perancangan arsitektur perangkat lunak.
- Perancangan database dan Entity Relationship Diagram (ERD).
- Perancangan UI/UX.
- Implementasi frontend dan backend.
- Pengujian sistem.
- Deployment dan pemeliharaan aplikasi.

  1.2 Scope

Sistem mencakup dua bagian utama.

A. Public Website

Website yang dapat diakses oleh masyarakat, calon mitra, tenant, dan pengunjung.

Fitur utama:

- Company profile.
- Informasi visi dan misi.
- Informasi layanan.
- Event schedule.
- Event detail.
- Event portfolio.
- Informasi kategori produk bazaar.
- Formulir inquiry atau kontak.
- Informasi kontak perusahaan.

B. Admin Management System

Dashboard internal yang digunakan untuk mengelola konten dan operasional perusahaan.

Fitur utama:

- Authentication.
- Dashboard.
- Event management.
- Registration management.
- Payment verification.
- Tenant management.
- Inquiry management.
- Portfolio management.
- Company content management.
- Admin user management.
- Permission management.
- Activity log.

  1.3 Intended Audience

Dokumen ini ditujukan kepada:

- Owner MG’S Event Organizer.
- Co-owner MG’S Event Organizer.
- Personel operasional perusahaan.
- Technical Administrator/System Maintainer.
- Developer.
- Software Tester.
- Pihak yang terlibat dalam evaluasi dan pengembangan sistem.

  1.4 Product Overview

MG’S Event Organizer merupakan penyelenggara kegiatan yang berfokus pada perencanaan dan pelaksanaan berbagai acara, seperti:

- Bazaar.
- Pameran.
- Promosi.
- Community event.
- Aktivitas korporat.

Sistem akan mendukung kebutuhan publikasi dan pengelolaan kegiatan tersebut melalui platform berbasis web.

1.5 Document Convention

Ketentuan penulisan:

- "FR" digunakan untuk Functional Requirement.
- "NFR" digunakan untuk Non-Functional Requirement.
- "BR" digunakan untuk Business Rule.
- "UC" digunakan untuk Use Case.
- "P0" merupakan prioritas wajib untuk MVP.
- "P1" merupakan prioritas pengembangan berikutnya.
- "P2" merupakan pengembangan lanjutan.

Format ID requirement: FR-<MODUL>-<NOMOR>, NFR-<KATEGORI>-<NOMOR>, dan BR-<KATEGORI>-<NOMOR>. Kode "UC" disediakan untuk use case, tetapi belum digunakan dalam dokumen ini.

---

2. OVERALL SYSTEM DESCRIPTION

2.1 Company Identity

Identitas perusahaan berdasarkan dokumen yang diberikan:

Atribut| Informasi
Nama perusahaan| MG’S Event Organizer
Nama brand pada logo| Majestic Grande
Bidang usaha| Event Organizer
Email| mgseventorganizer12@gmail.com
Instagram| @mgseventorganizer12
Website| Belum ditentukan
Logo| Menggunakan logo MG’S Majestic Grande terlampir

Nama brand Majestic Grande diambil dari tulisan pada logo. Nama resmi perusahaan untuk penggunaan administratif tetap perlu mengikuti konfirmasi perusahaan.

2.2 Company Profile

MG’S Event Organizer merupakan penyelenggara acara yang berfokus pada perencanaan dan pelaksanaan berbagai kegiatan, seperti bazaar, pameran, promosi, community event, hingga aktivitas korporat.

Dengan mengedepankan konsep yang kreatif, profesional, dan terorganisir, MG’S EO berkomitmen menghadirkan kegiatan yang memberikan manfaat bagi seluruh pihak, baik bagi penyelenggara, tenant, mitra kerja, maupun pengunjung.

Vision

Menjadi Event Organizer yang profesional dan terpercaya dalam menghadirkan kegiatan yang kreatif, berkualitas, serta memberikan dampak positif bagi masyarakat dan dunia usaha.

Mission

1. Menyelenggarakan event yang profesional dan tepat sasaran.
2. Mendukung promosi serta pertumbuhan UMKM Indonesia.
3. Membangun kolaborasi yang saling menguntungkan dengan berbagai mitra.
4. Mengutamakan pelayanan, kualitas, dan kepuasan seluruh pihak yang terlibat.

2.3 Business Objectives

Sistem dikembangkan untuk mendukung tujuan bisnis berikut:

1. Meningkatkan kredibilitas dan kehadiran digital MG’S Event Organizer.
2. Menyediakan informasi perusahaan yang mudah diakses.
3. Menampilkan jadwal event secara terstruktur.
4. Menampilkan dokumentasi kegiatan yang telah diselenggarakan.
5. Mendukung promosi dan pemberdayaan UMKM.
6. Mempermudah pengelolaan tenant dan kegiatan bazaar.
7. Mengurangi proses administrasi manual.
8. Menyediakan pengelolaan data terpusat.
9. Menyediakan kontrol akses berdasarkan tanggung jawab personel.

2.4 Product Perspective

Sistem merupakan aplikasi web dengan arsitektur frontend dan Backend-as-a-Service.

Frontend berkomunikasi dengan Supabase melalui client library dan API yang disediakan Supabase.

PostgreSQL menjadi sumber data utama. Supabase menyediakan authentication, database access, storage, serta mekanisme keamanan berbasis Row Level Security.

2.5 User Classes

Pengguna| Deskripsi
Public Visitor| Pengunjung website yang melihat informasi perusahaan dan event
Prospective Tenant| Calon tenant yang tertarik mengikuti kegiatan
Tenant| Pelaku usaha yang telah terdaftar pada event
Super Admin| Technical Administrator/System Maintainer
Basic Admin| Personel perusahaan yang memperoleh permission sesuai tugasnya

---

3. STAKEHOLDER AND ORGANIZATIONAL INFORMATION

3.1 Stakeholder

Stakeholder| Tanggung Jawab
Owner| Pengambil keputusan bisnis utama
Co-owner| Mendukung pengelolaan dan keputusan perusahaan
Assistant Project| Mendukung koordinasi proyek dan kegiatan
Creative & Proposal Executive| Mendukung kebutuhan kreatif dan proposal
Technical Administrator| Mengelola sistem, konfigurasi, dan pemeliharaan teknis
Basic Admin| Menjalankan tugas operasional berdasarkan permission

3.2 Company Personnel

Data personel yang diberikan:

Nama| Jabatan| Nomor Kontak
Dewi| Owner| 081282981222
Robert| Co-owner| 082261443333
Om Ferry| Assistant Project| Belum tersedia
Chelsy| Creative & Proposal Executive| 085772321790

Catatan:

- Nomor kontak harus dikonfirmasi sebelum dipublikasikan pada website.
- Nomor Om Ferry belum tersedia dan tidak boleh diisi dengan data perkiraan.
- Data jabatan personel bukan penentu otomatis hak akses sistem.
- Jabatan organisasi dan role aplikasi merupakan dua hal berbeda.

  3.3 Organizational Role vs System Role

Sistem hanya menggunakan dua role:

1. "super_admin"
2. "basic_admin"

Owner, Co-owner, Assistant Project, dan Creative & Proposal Executive merupakan jabatan organisasi. Mereka tidak otomatis menjadi role aplikasi tersendiri.

Super Admin merupakan Technical Administrator/System Maintainer yang bertanggung jawab atas sistem. Jabatan ini tidak otomatis diberikan kepada Owner.

Basic Admin digunakan oleh personel perusahaan yang diberikan hak akses sesuai tugas masing-masing.

---

4. SYSTEM ARCHITECTURE AND TECHNOLOGY REQUIREMENTS

4.1 Architecture

Sistem menggunakan arsitektur frontend berbasis React dan Backend-as-a-Service melalui Supabase.

Komponen arsitektur:

1. Presentation Layer — React.
2. Application Layer — frontend application logic.
3. Backend Services — Supabase.
4. Authentication Layer — Supabase Auth.
5. Database Layer — PostgreSQL.
6. Storage Layer — Supabase Storage.
7. Authorization Layer — RBAC, permission checking, dan PostgreSQL RLS.

4.2 Technology Stack

Layer| Technology
Frontend Framework| React
Build Tool| Vite
Programming Language| TypeScript
Styling| Tailwind CSS
Backend Platform| Supabase
Database| PostgreSQL
Authentication| Supabase Auth
Authorization| RBAC + Permission Management + RLS
File Storage| Supabase Storage
Version Control| Git
Repository Hosting| GitHub
Frontend Deployment| Cloudflare Pages

4.3 Development Environment

Lingkungan pengembangan:

- Node.js LTS.
- npm.
- Git.
- Visual Studio Code.
- Supabase CLI.
- Browser modern.

  4.4 Architecture Constraints

1. PostgreSQL tetap menjadi database utama.
2. MariaDB tidak digunakan dalam implementasi.
3. Frontend tidak boleh menyimpan secret database atau Supabase service role key.
4. Akses database harus mengikuti kebijakan RLS.
5. Perubahan skema database harus menggunakan migration.
6. Struktur kode harus modular dan dapat dipelihara.
7. Data event harus bersifat dinamis dan tidak dikunci di dalam komponen frontend.

---

5. FUNCTIONAL REQUIREMENTS

5.1 Public Website

FR-PUB-001 — Homepage

Sistem harus menyediakan halaman utama yang menampilkan:

- Logo MG’S.
- Hero section.
- Ringkasan profil perusahaan.
- Ringkasan layanan (teks singkat; daftar lengkap pada FR-PUB-003).
- Event unggulan.
- Dokumentasi event.
- Call to action.
- Informasi kontak.

Prioritas: P0.

FR-PUB-002 — Company Profile

Sistem harus menyediakan halaman profil perusahaan yang memuat:

- Identitas perusahaan.
- Deskripsi perusahaan.
- Visi.
- Misi.
- Bidang kegiatan.
- Informasi personel yang disetujui untuk dipublikasikan.

Prioritas: P0.

FR-PUB-003 — Services

Sistem harus menampilkan layanan perusahaan, termasuk:

- Bazaar.
- Pameran.
- Promosi.
- Community event.
- Corporate event.

Konten layanan dapat dikelola oleh admin.

Prioritas: P1.

FR-PUB-004 — Event Schedule

Sistem harus menyediakan daftar jadwal event yang dapat dilihat publik.

Setiap event setidaknya memiliki:

- Nama event.
- Tanggal mulai.
- Tanggal selesai.
- Lokasi.
- Alamat.
- Deskripsi.
- Status publikasi.

Prioritas: P0.

FR-PUB-005 — Event Detail

Sistem harus menyediakan halaman detail untuk setiap event.

Informasi yang ditampilkan dapat mencakup:

- Nama event.
- Deskripsi.
- Tanggal pelaksanaan.
- Lokasi.
- Alamat.
- Kategori produk.
- Kapasitas stand apabila relevan.
- Informasi pendaftaran.
- Informasi kontak.

Prioritas: P0.

FR-PUB-006 — Event Portfolio

Sistem harus menyediakan halaman dokumentasi event yang pernah diselenggarakan.

Admin dapat:

- Menambahkan dokumentasi.
- Mengubah informasi dokumentasi.
- Menghapus dokumentasi.
- Mengatur status publikasi.

Prioritas: P1.

FR-PUB-007 — Contact Information

Sistem harus menampilkan email, akun media sosial, dan informasi kontak perusahaan yang telah disetujui.

Prioritas: P0.

FR-PUB-008 — Inquiry Form

Pengunjung dapat mengirim pertanyaan atau inquiry melalui formulir website.

Formulir harus dilindungi dari pengiriman otomatis melalui pembatasan laju (rate limit) dan mekanisme anti-spam. Jenis mekanisme belum ditetapkan (lihat bagian 19 butir 18).

Data minimal:

- Nama.
- Email atau nomor kontak.
- Subjek.
- Pesan.

Prioritas: P1.

---

5.2 Event Management

FR-EVT-001 — Create Event

Admin dengan permission yang sesuai dapat membuat event.

Data event meliputi:

- Event name.
- Slug.
- Description.
- Start date.
- End date.
- Venue (referensi ke tabel venues).
- Address (diambil dari data venue, kecuali ditetapkan lain; lihat bagian 19 butir 22).
- Event category (lihat bagian 19 butir 21).
- Registration deadline.
- Quota.
- Event status.
- Cover image.

Prioritas: P0.

FR-EVT-002 — Update Event

Admin dapat mengubah data event berdasarkan permission.

Prioritas: P0.

FR-EVT-003 — Publish Event

Admin dapat mengubah status event menjadi published setelah data siap dipublikasikan.

Prioritas: P0.

FR-EVT-004 — Close Event

Admin dapat menutup pendaftaran ketika batas waktu atau kuota telah tercapai.

Prioritas: P0.

FR-EVT-005 — Cancel Event

Admin dapat membatalkan event dengan alasan yang tercatat.

Prioritas: P1.

FR-EVT-006 — Event Capacity

Sistem harus mendukung pengaturan kuota peserta atau stand sesuai jenis event.

Prioritas: P0.

---

5.3 Registration Management

FR-REG-001 — Registration Form

Sistem menyediakan formulir pendaftaran sesuai jenis pendaftaran yang diaktifkan untuk suatu event.

Jenis pendaftaran harus dapat dikonfigurasi sesuai kebutuhan event. Konfigurasi jenis pendaftaran dan field formulir disimpan di database, bukan di frontend (usulan; lihat 8.2 dan bagian 19 butir 26).

Prioritas: P0.

FR-REG-002 — Registration Validation

Sistem harus melakukan validasi terhadap data pendaftaran.

Prioritas: P0.

FR-REG-003 — Registration Code

Sistem menghasilkan kode registrasi unik.

Prioritas: P0.

FR-REG-004 — Registration Status

Pengguna dapat memeriksa status pendaftaran menggunakan kode registrasi dan email yang didaftarkan (usulan). Hanya pendaftar yang sah yang dapat melihat status tersebut (lihat bagian 19 butir 17).

Prioritas: P1.

FR-REG-005 — Registration Administration

Admin dapat:

- Melihat pendaftaran.
- Melihat detail pendaftaran.
- Memperbarui status sesuai permission.
- Mengekspor data pendaftaran.

Prioritas: P0.

FR-REG-006 — Duplicate Prevention

Sistem harus menyediakan mekanisme pencegahan pendaftaran ganda sesuai identitas dan aturan masing-masing event. Identitas pembanding per event belum ditetapkan (lihat bagian 19 butir 16).

Prioritas: P0.

---

5.4 Payment Management

FR-PAY-001 — Manual Bank Transfer

Sistem mendukung pembayaran melalui transfer bank manual.

Prioritas: P0.

FR-PAY-002 — Payment Proof Upload

Pengguna dapat mengunggah bukti pembayaran. Unggahan dari pengguna anonim harus dibatasi berdasarkan ukuran, tipe file, dan frekuensi (lihat 11.4 dan bagian 19 butir 19).

Prioritas: P0.

FR-PAY-003 — Payment Verification

Admin dengan permission yang sesuai dapat memverifikasi pembayaran.

Prioritas: P0.

FR-PAY-004 — Payment Rejection

Admin dapat menolak pembayaran dengan alasan yang tercatat.

Prioritas: P0.

FR-PAY-005 — Payment History

Sistem menyimpan riwayat status pembayaran pada entitas payment_status_history (usulan; lihat bagian 19 butir 25).

Prioritas: P0.

FR-PAY-006 — Payment Report

Admin dengan permission yang sesuai dapat melihat dan mengekspor laporan pembayaran.

Prioritas: P1.

---

5.5 Tenant Management

FR-TEN-001 — Tenant Data

Sistem menyimpan informasi tenant.

Data dapat meliputi:

- Nama usaha.
- Nama penanggung jawab.
- Email.
- Nomor kontak.
- Kategori usaha.
- Deskripsi usaha.
- Alamat.
- Status tenant.

Prioritas: P0.

FR-TEN-002 — Tenant Event Association

Sistem menghubungkan tenant dengan event yang diikuti.

Prioritas: P0.

FR-TEN-003 — Tenant Administration

Admin dapat mengelola data tenant sesuai permission.

Prioritas: P0.

FR-TEN-004 — Stand Allocation

Sistem mendukung pencatatan alokasi stand apabila event menggunakan sistem stand.

Prioritas: P1.

---

5.6 Admin Authentication

FR-AUTH-001 — Admin Login

Admin dapat melakukan autentikasi menggunakan Supabase Auth.

Prioritas: P0.

FR-AUTH-002 — Session Management

Sistem harus mengelola sesi autentikasi pengguna.

Prioritas: P0.

FR-AUTH-003 — Logout

Admin dapat mengakhiri sesi.

Prioritas: P0.

FR-AUTH-004 — Account Status

Sistem harus membatasi akses akun yang dinonaktifkan.

Prioritas: P0.

---

5.7 Admin Management

FR-ADM-001 — Super Admin

Super Admin memiliki kewenangan teknis untuk:

- Mengelola akun Basic Admin.
- Mengatur permission.
- Mengelola konfigurasi sistem.
- Mengakses audit log.
- Memelihara sistem.

Prioritas: P0.

FR-ADM-002 — Basic Admin

Basic Admin hanya dapat mengakses fitur sesuai permission yang diberikan.

Prioritas: P0.

FR-ADM-003 — Admin Account Management

Super Admin dapat membuat, memperbarui, dan menonaktifkan akun Basic Admin.

Prioritas: P0.

FR-ADM-004 — Permission Assignment

Super Admin dapat memberikan atau mencabut permission setiap Basic Admin.

Prioritas: P0.

FR-ADM-005 — Bootstrap Super Admin

Sistem harus memiliki prosedur bootstrap yang didokumentasikan untuk membuat Super Admin pertama. Prosedur ini tidak boleh berupa pendaftaran publik dan tidak boleh menyimpan kredensial di repository.

Prioritas: P0.

FR-ADM-006 — Permission Scope

Basic Admin hanya dapat memberikan permission yang dimilikinya sendiri. Aturan ini berlaku juga saat membuat akun Basic Admin baru (lihat 7.3).

Prioritas: P0.

---

5.8 Content Management

FR-CMS-001 — Company Content

Admin dengan permission yang sesuai dapat memperbarui konten perusahaan.

Prioritas: P1.

FR-CMS-002 — Portfolio Content

Admin dapat mengelola dokumentasi event.

Prioritas: P1.

FR-CMS-003 — Event Images

Admin dapat mengunggah gambar event menggunakan Supabase Storage.

Prioritas: P0.

---

5.9 Dashboard and Reporting

FR-DASH-001 — Admin Dashboard

Dashboard menampilkan ringkasan operasional yang relevan dengan permission admin.

Informasi dapat meliputi:

- Jumlah event.
- Jumlah pendaftaran.
- Status pembayaran.
- Jumlah tenant.
- Inquiry masuk (mengikuti prioritas FR-PUB-008).

Prioritas: P0.

FR-REPORT-001 — Operational Reports

Admin dapat melihat laporan berdasarkan hak akses.

Prioritas: P1.

---

5.10 Audit Logging

FR-AUD-001 — Activity Log

Sistem mencatat aktivitas penting, seperti:

- Login.
- Logout.
- Pembuatan event.
- Perubahan event.
- Perubahan status pembayaran.
- Pengelolaan akun admin.
- Perubahan permission.

Prioritas: P0.

---

6. BUSINESS PROCESS AND SYSTEM WORKFLOWS

6.1 Public Website Workflow

1. Pengunjung membuka website MG’S.
2. Sistem menampilkan homepage.
3. Pengunjung dapat membuka profil perusahaan.
4. Pengunjung dapat melihat layanan.
5. Pengunjung dapat melihat jadwal event.
6. Pengunjung dapat membuka detail event.
7. Pengunjung dapat mengirim inquiry atau melanjutkan pendaftaran jika tersedia.

6.2 Event Publication Workflow

1. Admin melakukan login.
2. Admin membuka dashboard.
3. Admin membuat event.
4. Admin mengisi informasi event.
5. Admin menyimpan event.
6. Admin melakukan pemeriksaan data.
7. Admin memublikasikan event.
8. Event tersedia pada public website.

6.3 Registration Workflow

1. Pengguna memilih event.
2. Pengguna membuka halaman detail.
3. Pengguna membuka formulir pendaftaran.
4. Pengguna mengisi informasi.
5. Sistem memvalidasi data.
6. Sistem membuat kode registrasi.
7. Sistem menyimpan pendaftaran.
8. Pengguna mengikuti instruksi pembayaran jika biaya pendaftaran diberlakukan.
9. Admin memproses pendaftaran sesuai aturan event.

6.4 Payment Workflow

1. Pengguna melakukan transfer bank.
2. Pengguna mengunggah bukti pembayaran.
3. Sistem menyimpan bukti pembayaran.
4. Admin membuka daftar pembayaran.
5. Admin memeriksa bukti.
6. Admin menyetujui atau menolak pembayaran.
7. Sistem memperbarui status.
8. Sistem mencatat aktivitas verifikasi.

6.5 Tenant Workflow

1. Calon tenant melihat event.
2. Calon tenant mengisi data pendaftaran sesuai formulir.
3. Sistem menyimpan data.
4. Admin memeriksa data tenant.
5. Admin memperbarui status pengajuan.
6. Jika disetujui, tenant dapat dikaitkan dengan event.
7. Admin mengelola informasi stand apabila digunakan.

---

7. AUTHORIZATION AND PERMISSION MANAGEMENT

7.1 Role Definition

Super Admin

Super Admin merupakan Technical Administrator/System Maintainer.

Hak akses:

- Mengelola akun Basic Admin.
- Mengatur permission.
- Mengelola seluruh konfigurasi teknis.
- Mengakses audit log.
- Mengelola konfigurasi integrasi.
- Melakukan pemeliharaan sistem.

Super Admin bukan representasi otomatis dari Owner perusahaan.

Basic Admin

Basic Admin digunakan oleh personel operasional.

Setiap Basic Admin memiliki role yang sama, yaitu "basic_admin", tetapi permission dapat berbeda.

7.2 Permission Matrix

Contoh permission:

Permission| Deskripsi
"dashboard.read"| Melihat dashboard
"event.read"| Melihat event
"event.create"| Membuat event
"event.update"| Memperbarui event
"event.delete"| Menghapus event
"registration.read"| Melihat pendaftaran
"registration.update"| Mengelola status pendaftaran
"registration.export"| Mengekspor pendaftaran
"payment.read"| Melihat pembayaran
"payment.verify"| Memverifikasi pembayaran
"payment.reject"| Menolak pembayaran
"payment.report"| Melihat laporan pembayaran
"tenant.read"| Melihat tenant
"tenant.create"| Membuat tenant
"tenant.update"| Memperbarui tenant
"tenant.delete"| Menghapus tenant
"inquiry.read"| Melihat inquiry
"inquiry.manage"| Mengelola inquiry
"portfolio.manage"| Mengelola portfolio
"content.manage"| Mengelola konten
"admin.manage"| Mengelola akun admin
"permission.manage"| Mengelola permission
"audit.read"| Membaca audit log

7.3 Authorization Rules

1. Super Admin memiliki kewenangan pengelolaan sistem.
2. Basic Admin hanya dapat mengakses permission yang diberikan.
3. Basic Admin tidak dapat memberikan permission kepada dirinya sendiri.
4. Basic Admin tidak dapat mengubah role sistem.
5. Basic Admin tidak dapat mengelola akun Super Admin.
6. Permission harus diperiksa pada sisi database menggunakan RLS.
7. Menyembunyikan tombol pada frontend bukan mekanisme keamanan yang memadai.
8. Setiap perubahan permission harus dicatat.
9. Permission admin.manage dan permission.manage hanya dimiliki dan diberikan oleh Super Admin. Ini usulan yang konsisten dengan FR-ADM-003; lihat bagian 19 butir 23.
10. Basic Admin hanya dapat memberikan permission yang dimilikinya sendiri. Pembatasan ini wajib ditegakkan di database.
11. Akun Basic Admin yang dinonaktifkan kehilangan akses segera, termasuk sesi yang sedang aktif.

7.4 Example Permission Assignment

Contoh konfigurasi, bukan pembagian jabatan permanen:

Kebutuhan Operasional| Contoh Permission
Keuangan| "dashboard.read", "payment.read", "payment.verify", "payment.reject", "payment.report"
Pengelolaan Tenant| "dashboard.read", "event.read", "tenant.read", "tenant.create", "tenant.update"
Pengawasan Operasional| "dashboard.read", "event.read", "registration.read", "payment.read", "tenant.read"
Marketing| "dashboard.read", "event.read", "inquiry.read", "inquiry.manage", "portfolio.manage"

Super Admin dapat menyesuaikan permission sesuai tanggung jawab aktual personel.

---

8. DATA REQUIREMENTS AND DATABASE SPECIFICATION

8.1 Database

Database utama menggunakan PostgreSQL melalui Supabase.

Seluruh perubahan skema harus dikelola menggunakan migration.

8.2 Proposed Database Entities

1. admin_profiles

Menyimpan profil administrator.

Atribut:

- id
- full_name
- email
- role (nilai: super_admin atau basic_admin; dibatasi constraint database)
- is_active
- created_at
- updated_at

Identitas autentikasi terhubung dengan Supabase Auth.

2. permissions

Menyimpan daftar permission.

Atribut:

- id
- permission_key
- description
- created_at

3. admin_permissions

Menyimpan relasi permission dengan Basic Admin.

Atribut:

- id
- admin_id
- permission_id
- assigned_by
- created_at

4. events

Menyimpan informasi event.

Atribut:

- id
- name
- slug
- description
- start_date
- end_date
- registration_deadline
- venue_id
- category_id (usulan; lihat bagian 19 butir 21)
- event_status (lihat 8.6)
- quota
- cover_image
- created_at
- updated_at

5. venues

Menyimpan informasi lokasi kegiatan.

Atribut:

- id
- venue_name
- address
- city
- postal_code
- notes
- created_at
- updated_at

6. tenants

Menyimpan data tenant.

Atribut:

- id
- business_name
- contact_person
- email
- phone
- business_category
- business_description
- address
- tenant_status (lihat 8.6)
- created_at
- updated_at

7. event_registrations

Menyimpan pendaftaran tenant atau peserta sesuai jenis pendaftaran event.

Catatan: kolom kontak pendaftar non-tenant belum tersedia sebagai kolom khusus. Usulannya menambahkan contact_name, contact_email, dan contact_phone agar dapat diuji dan diindeks (lihat bagian 19 butir 26).

Atribut:

- id
- event_id
- tenant_id (nullable jika pendaftaran bukan tenant)
- registration_code
- registration_type
- registration_data
- registration_status
- created_at
- updated_at

8. payments

Menyimpan informasi pembayaran.

Atribut:

- id
- registration_id
- amount
- payment_method
- payment_status (lihat 8.6)
- payment_proof_path
- verified_by
- verified_at
- rejection_reason
- created_at
- updated_at

9. inquiries

Menyimpan inquiry dari pengunjung.

Atribut:

- id
- name
- email
- phone
- subject
- message
- inquiry_status
- created_at
- updated_at

10. portfolios

Menyimpan dokumentasi event.

Atribut:

- id
- title
- description
- event_date
- cover_image
- is_published
- created_at
- updated_at

11. company_contents

Menyimpan konten perusahaan.

Atribut:

- id
- content_key
- content_value
- updated_by
- updated_at

12. activity_logs

Menyimpan riwayat aktivitas admin.

Atribut:

- id
- actor_id
- action
- entity_type
- entity_id
- details
- created_at

13. event_categories (usulan)

Menyimpan kategori event. Nilai awal belum ditetapkan (lihat bagian 19 butir 21).

Atribut:

- id
- category_name
- slug
- is_active
- created_at
- updated_at

14. registration_types (usulan)

Menyimpan jenis pendaftaran per event sebagai konfigurasi yang dapat diubah admin (FR-REG-001).

Atribut:

- id
- event_id
- type_key
- label
- fee_amount
- is_active
- created_at
- updated_at

15. registration_form_fields (usulan)

Menyimpan field formulir untuk setiap jenis pendaftaran.

Atribut:

- id
- registration_type_id
- field_key
- label
- field_type
- is_required
- options
- sort_order

16. payment_status_history (usulan)

Menyimpan riwayat perubahan status pembayaran (FR-PAY-005).

Atribut:

- id
- payment_id
- from_status
- to_status
- changed_by
- reason
- created_at

  8.3 Database Relationship

Relasi utama:

- Satu event dapat memiliki banyak registration.
- Satu tenant dapat mengikuti banyak event.
- Satu registration dapat memiliki satu atau lebih catatan pembayaran sesuai kebijakan pembayaran.
- Satu venue dapat digunakan oleh banyak event.
- Satu kategori event dapat dimiliki banyak event.
- Satu event dapat memiliki banyak jenis pendaftaran.
- Satu jenis pendaftaran memiliki banyak field formulir.
- Satu pembayaran memiliki banyak entri riwayat status.
- Satu admin dapat memiliki banyak permission.
- Satu permission dapat diberikan kepada banyak admin.
- Satu admin dapat menghasilkan banyak activity log.

  8.4 Database Constraints

1. Gunakan primary key untuk seluruh entitas.
2. Gunakan foreign key untuk menjaga integritas relasi.
3. Gunakan unique constraint pada slug event.
4. Gunakan unique constraint pada registration code.
5. Gunakan constraint untuk mencegah nilai pembayaran negatif.
6. Gunakan timestamp untuk audit perubahan.
7. Gunakan transaksi untuk operasi yang memengaruhi kuota dan status pendaftaran.
8. Gunakan kebijakan yang konsisten untuk mencegah pendaftaran ganda.
9. Hindari penghapusan permanen pada data transaksi penting apabila masih diperlukan untuk audit.
10. Penghitungan kuota dilakukan di database melalui fungsi PostgreSQL dengan penguncian baris pada event. Frontend tidak boleh menghitung kuota secara terpisah.
11. Transisi status hanya diizinkan sesuai 8.6 dan ditegakkan di database.
12. Tabel activity_logs hanya dapat ditulis melalui trigger atau fungsi database, bukan langsung dari client, dan tidak dapat diubah atau dihapus oleh Basic Admin.
13. Tabel payment_status_history diisi otomatis saat status pembayaran berubah.

8.5 Storage Specification

Supabase Storage digunakan untuk:

- Logo perusahaan.
- Cover event.
- Dokumentasi event.
- Bukti pembayaran.
- File pendukung lainnya.

Bukti pembayaran harus disimpan pada bucket privat.

Akses file harus diberikan melalui kebijakan akses yang sesuai.

Batas ukuran dan tipe file belum ditetapkan secara angka (lihat bagian 19 butir 19). Usulan awal untuk bukti pembayaran: JPG, PNG, atau PDF.

---

8.6 Status Definitions (Usulan, Belum Dikonfirmasi)

Nilai status berikut merupakan usulan awal berdasarkan FR-EVT, FR-REG, FR-PAY, FR-TEN, dan alur pada bagian 6. Nilai ini harus dikonfirmasi sebelum migrasi database dibuat (lihat bagian 19 butir 15).

event_status: draft, published, closed, cancelled.

- Transisi yang diusulkan: draft ke published, published ke closed, published ke cancelled, closed ke cancelled.
- Transisi closed ke published (membuka kembali pendaftaran) belum ditetapkan.

registration_status: submitted, awaiting_payment, confirmed, rejected, cancelled.

- Pendaftaran tanpa biaya langsung menjadi confirmed setelah validasi.
- Pendaftaran berbayar masuk ke awaiting_payment, lalu menjadi confirmed setelah pembayaran diverifikasi.

payment_status: pending, submitted, verified, rejected.

- Transisi: pending ke submitted (bukti diunggah), submitted ke verified, submitted ke rejected (alasan wajib), rejected ke submitted (unggah ulang).

tenant_status: submitted, approved, rejected, inactive.

Aturan implementasi: nilai status dibatasi oleh constraint database. Transisi di luar daftar di atas ditolak oleh database, tidak hanya oleh frontend. Setiap perubahan status tercatat sesuai FR-AUD-001.

---

9. EXTERNAL INTERFACE REQUIREMENTS

9.1 User Interface

Antarmuka harus:

- Responsive.
- Mobile-first.
- Konsisten dengan identitas visual MG’S.
- Mudah digunakan.
- Memiliki navigasi yang jelas.
- Memiliki tampilan status yang mudah dipahami.

  9.2 Brand Assets

Logo MG’S Majestic Grande menjadi aset branding utama.

File logo asli harus dipertahankan sebagai sumber master.

Identitas visual website harus menggunakan logo tersebut secara proporsional dan tidak mengubah bentuk utama logo.

Lampiran schedule Bazaar 2027 menggunakan gaya visual navy, gold, dan putih. Logo perusahaan menggunakan kombinasi pink, lavender, putih, dan gold.

Sistem tidak boleh mengunci satu tema visual untuk seluruh event. Tema kampanye event dapat disesuaikan tanpa mengubah identitas utama perusahaan.

9.3 External Services

Integrasi yang digunakan:

- Supabase Authentication.
- Supabase PostgreSQL.
- Supabase Storage.
- Cloudflare Pages.
- GitHub.

Integrasi tambahan seperti payment gateway, WhatsApp API, atau email automation belum menjadi kewajiban MVP.

9.4 Browser Compatibility

Sistem harus mendukung browser modern:

- Google Chrome.
- Microsoft Edge.
- Mozilla Firefox.
- Safari.

---

10. NON-FUNCTIONAL REQUIREMENTS

10.1 Performance

- NFR-PERF-01 — Website harus memiliki waktu pemuatan yang wajar.
- NFR-PERF-02 — Gambar harus dioptimalkan.
- NFR-PERF-03 — Query database harus efisien.
- NFR-PERF-04 — Daftar data harus mendukung pagination apabila jumlah data meningkat.
- NFR-PERF-05 — Komponen frontend harus menghindari rendering yang tidak diperlukan.

  10.2 Scalability

NFR-SCAL-01 — Sistem pada tahap awal dirancang untuk volume kecil, dengan target kurang dari 500 pendaftar per event.

NFR-SCAL-02 — Arsitektur harus tetap memungkinkan peningkatan kapasitas apabila kebutuhan bisnis bertambah.

10.3 Reliability

- NFR-REL-01 — Sistem harus menangani kegagalan koneksi dengan baik.
- NFR-REL-02 — Operasi penting harus memiliki penanganan error.
- NFR-REL-03 — Perubahan data transaksi harus konsisten.
- NFR-REL-04 — Migration database harus dapat direproduksi.

  10.4 Maintainability

- NFR-MNT-01 — Gunakan TypeScript.
- NFR-MNT-02 — Gunakan struktur kode modular.
- NFR-MNT-03 — Pisahkan komponen UI dari logika bisnis.
- NFR-MNT-04 — Gunakan Git untuk version control.
- NFR-MNT-05 — Dokumentasikan konfigurasi dan proses deployment.

  10.5 Usability

NFR-USB-01 — Pengguna harus dapat menemukan informasi event, lokasi, tanggal, dan informasi pendaftaran dengan mudah.

NFR-USB-02 — Dashboard admin harus menampilkan fungsi berdasarkan permission masing-masing.

10.6 Availability

NFR-AVL-01 — Ketersediaan sistem bergantung pada layanan hosting, Supabase, jaringan, dan konfigurasi deployment.

NFR-AVL-02 — Target uptime harus ditentukan setelah pemilihan paket layanan dan kebutuhan operasional disepakati.

10.7 Compatibility

NFR-CMP-01 — Sistem harus dapat diakses melalui perangkat desktop, tablet, dan smartphone.

---

11. SECURITY AND PRIVACY REQUIREMENTS

11.1 Authentication

- NFR-SEC-AUT-01 — Autentikasi admin menggunakan Supabase Auth.
- NFR-SEC-AUT-02 — Password tidak disimpan secara plaintext.
- NFR-SEC-AUT-03 — Akun nonaktif tidak dapat mengakses dashboard.
- NFR-SEC-AUT-04 — Sesi harus dikelola sesuai mekanisme Supabase.

  11.2 Authorization

- NFR-SEC-AZ-01 — Implementasikan RBAC.
- NFR-SEC-AZ-02 — Terapkan permission individual untuk Basic Admin.
- NFR-SEC-AZ-03 — Gunakan PostgreSQL RLS.
- NFR-SEC-AZ-04 — Jangan mempercayai pemeriksaan permission pada frontend saja.

  11.3 Data Protection

- NFR-SEC-DAT-01 — Lindungi data pribadi tenant dan pendaftar.
- NFR-SEC-DAT-02 — Batasi akses bukti pembayaran.
- NFR-SEC-DAT-03 — Jangan mengekspos service role key.
- NFR-SEC-DAT-04 — Jangan menyimpan secret dalam repository.
- NFR-SEC-DAT-05 — Gunakan HTTPS pada deployment.

  11.4 File Upload Security

- NFR-SEC-UPL-01 — Batasi tipe file.
- NFR-SEC-UPL-02 — Batasi ukuran file.
- NFR-SEC-UPL-03 — Validasi file yang diunggah.
- NFR-SEC-UPL-04 — Gunakan bucket privat untuk dokumen sensitif.
- NFR-SEC-UPL-05 — Hindari penggunaan nama file asli sebagai satu-satunya identitas file.

  11.5 Auditability

NFR-SEC-AUD-01 — Perubahan data penting harus memiliki riwayat aktivitas.

11.6 Privacy and Publication Consent

NFR-SEC-PRI-01 — Nomor telepon personel hanya boleh ditampilkan setelah mendapatkan persetujuan pihak terkait.

NFR-SEC-PRI-02 — Data pribadi tenant dan pendaftar tidak boleh ditampilkan kepada publik tanpa dasar dan persetujuan yang sesuai.

---

12. BUSINESS RULES AND CONSTRAINTS

12.1 General Business Rules

- BR-GEN-01 — Sistem hanya memiliki dua role aplikasi: Super Admin dan Basic Admin.
- BR-GEN-02 — Basic Admin dapat memiliki permission yang berbeda.
- BR-GEN-03 — Super Admin bertanggung jawab atas pemeliharaan teknis.
- BR-GEN-04 — Owner dan Co-owner merupakan jabatan organisasi, bukan role aplikasi otomatis.
- BR-GEN-05 — Setiap event memiliki informasi tanggal dan lokasi.
- BR-GEN-06 — Event yang telah ditutup tidak menerima pendaftaran baru.
- BR-GEN-07 — Status pembayaran harus dapat ditelusuri.
- BR-GEN-08 — Perubahan status penting harus dicatat.
- BR-GEN-09 — Seluruh tanggal dan batas waktu disimpan dalam UTC dan ditampilkan dalam WIB (Asia/Jakarta). Usulan; lihat bagian 19 butir 20.

  12.2 Registration Rules

- BR-REG-01 — Setiap pendaftaran harus memiliki kode unik.
- BR-REG-02 — Pendaftaran harus memenuhi validasi.
- BR-REG-03 — Pendaftaran ganda harus dicegah sesuai aturan event.
- BR-REG-04 — Pendaftaran harus terkait dengan event yang valid.
- BR-REG-05 — Kuota tidak boleh terlampaui.
- BR-REG-06 — Penanganan kuota harus aman terhadap pendaftaran bersamaan.

  12.3 Payment Rules

- BR-PAY-01 — Metode pembayaran awal menggunakan transfer bank manual.
- BR-PAY-02 — Bukti pembayaran harus diunggah.
- BR-PAY-03 — Pembayaran harus diverifikasi oleh admin berwenang.
- BR-PAY-04 — Pembayaran yang ditolak harus memiliki alasan.
- BR-PAY-05 — Status pembayaran harus tercatat.
- BR-PAY-06 — Nilai uang disimpan dalam rupiah tanpa desimal. Usulan; perlu dikonfirmasi bersama rekening tujuan (lihat bagian 19 butir 10).

  12.4 Budget Constraints

BR-BUD-01 — Target anggaran awal pengembangan adalah Rp0.

BR-BUD-02 — Penggunaan layanan gratis harus diprioritaskan selama memenuhi kebutuhan.

BR-BUD-03 — Namun, biaya domain, penggunaan storage, kapasitas database, bandwidth, dan kebutuhan produksi dapat berubah mengikuti kebijakan penyedia layanan.

BR-BUD-04 — Target Rp0 bukan jaminan bahwa seluruh biaya produksi akan selalu gratis.

---

13. INITIAL EVENT DATA

Data berikut berasal dari poster Schedule Bazaar 2027.

Data ini merupakan data awal yang perlu dimasukkan melalui event management dan dapat diperbarui oleh admin.

Event Period| Date| Venue
January 2027| 6–8 January 2027| Gedung Lina
January 2027| 26–28 January 2027| Gedung Pertamina (Wisma Tugu)
February 2027| 2–4 February 2027| Gedung Graha Arda
March 2027| 2–4 March 2027| Gedung Graha Arda

13.1 Venue Information

Gedung Lina

Alamat pada poster:
Jl. Haji R. Rasuna Said Kav. B 7, Setiabudi, Kuningan, Jakarta Selatan, 12910.

Gedung Pertamina (Wisma Tugu)

Alamat pada poster:
Jl. H. R. Rasuna Said Kav. C No. 7–9, RT.3/RW.1, Karet, Kecamatan Setiabudi, Kota Jakarta Selatan, 12940.

Gedung Graha Arda

Alamat pada poster:
Jl. HR Rasuna Said Kav B6, Kuningan, Jakarta Selatan.

Alamat lengkap Gedung Graha Arda belum dicantumkan pada poster.

13.2 Wisma Tugu Bazaar UMKM

Informasi dari proposal:

- Nama kegiatan: Bazaar UMKM.
- Lokasi: Wisma Tugu.
- Pengelola gedung yang disebutkan: PT Pratama Mitra Sejati.
- Alamat pada proposal: Jl. H.R. Rasuna Said Kav. C7–9, Rasuna Said, Jakarta Selatan.
- Tanggal: 26–28 Januari 2027.
- Jumlah stand: 30.

Kategori produk:

1. Fashion.
2. Food & Beverage.
3. Multi Product.
4. Beauty.
5. Accessories.
6. Handmade Product.

   13.3 Schedule Validation

Terdapat perbedaan detail penulisan alamat Wisma Tugu antara poster jadwal dan proposal.

Sistem harus memungkinkan admin mengelola alamat venue secara dinamis.

Alamat final perlu diverifikasi sebelum publikasi.

---

14. ACCEPTANCE CRITERIA

Sistem dapat dinyatakan memenuhi kebutuhan MVP apabila:

1. Public website dapat diakses.
2. Profil MG’S dapat ditampilkan.
3. Visi dan misi dapat ditampilkan.
4. Event schedule dapat ditampilkan.
5. Event detail dapat dibuka.
6. Admin dapat membuat dan memperbarui event.
7. Admin dapat mengelola data tenant.
8. Pendaftaran dapat diproses.
9. Sistem menghasilkan kode registrasi.
10. Bukti pembayaran dapat diunggah.
11. Admin berwenang dapat memverifikasi pembayaran.
12. Super Admin dapat membuat Basic Admin.
13. Super Admin dapat mengatur permission.
14. Basic Admin tidak dapat melewati batas permission.
15. RLS berjalan sesuai kebijakan.
16. Activity log mencatat aktivitas penting.
17. Website dapat diakses melalui smartphone.
18. Aplikasi berhasil dibangun melalui production build.
19. Deployment dapat dilakukan secara konsisten.
20. Kuota tidak terlampaui pada pendaftaran bersamaan.
21. Transisi status yang tidak diizinkan ditolak oleh database.
22. Super Admin pertama dapat dibuat melalui prosedur bootstrap yang didokumentasikan.

---

15. TESTING REQUIREMENTS

15.1 Unit Testing

Pengujian terhadap:

- Validasi formulir.
- Utility functions.
- Business logic.
- Permission checking.
- Status management.

  15.2 Integration Testing

Pengujian terhadap:

- Supabase Authentication.
- Database operations.
- Storage upload.
- RLS policies.
- Registration workflow.
- Payment workflow.
- Fungsi kuota pada database dengan pendaftaran paralel.
- Transisi status yang tidak diizinkan.

  15.3 System Testing

Pengujian seluruh alur sistem dari public website hingga dashboard admin.

15.4 Security Testing

Pengujian:

- Unauthorized access.
- Permission escalation.
- Eskalasi permission Basic Admin melalui pemberian permission.
- RLS policy enforcement.
- File upload restrictions.
- Secret exposure.
- Session handling.

  15.5 Responsive Testing

Pengujian pada:

- Smartphone.
- Tablet.
- Desktop.

Pengujian browser mengikuti daftar pada 9.4 (Google Chrome, Microsoft Edge, Mozilla Firefox, Safari) dan dijalankan pada tahap QA.

---

16. DEPLOYMENT REQUIREMENTS

16.1 Version Control

Repository menggunakan GitHub.

Nama repository yang direkomendasikan:

"mgs-event-organizer"

Branch utama:

"main"

Pengembangan fitur menggunakan feature branch dan Pull Request.

16.2 Frontend Deployment

Frontend di-deploy menggunakan Cloudflare Pages.

16.3 Backend Deployment

Backend services menggunakan Supabase.

16.4 Environment Configuration

Konfigurasi environment harus dipisahkan antara:

- Development.
- Testing.
- Production.

Secret tidak boleh disimpan dalam repository.

Frontend hanya boleh menerima VITE*SUPABASE_URL dan VITE_SUPABASE_ANON_KEY. Variabel dengan prefix VITE* ikut masuk ke bundle browser, sehingga tidak boleh berisi service role key atau secret lain.

16.5 Database Migration

Setiap perubahan skema harus menggunakan migration yang disimpan dalam repository.

Perubahan database harus dapat direproduksi pada environment lain.

File seed.sql hanya berisi data awal. Perubahan skema tidak boleh dilakukan melalui seed.

16.6 Backup and Recovery

Strategi backup harus disesuaikan dengan paket Supabase dan kebutuhan operasional.

Prosedur pemulihan data harus didokumentasikan sebelum sistem digunakan secara operasional.

16.7 Runtime Version

Versi Node.js yang digunakan untuk pengembangan, pengujian, dan build adalah 18.20.8. Versi ini ditetapkan berdasarkan keputusan owner. Alasan utamanya: perangkat pengembangan menjalankan macOS Catalina 10.15.7, yang menurut owner hanya didukung hingga Node.js 18.20.8.

- Versi ini wajib dikunci di repository melalui file .nvmrc dan field engines pada package.json.
- Node.js 18 sudah end-of-life, sehingga tidak lagi menerima patch keamanan dari upstream. Risiko ini harus dicatat (lihat 18.3) dan dievaluasi ulang secara berkala (lihat bagian 19 butir 27).
- Setiap dependency utama (termasuk Vite, Supabase client, dan Playwright) harus diverifikasi kompatibel dengan Node.js 18.20.8 sebelum dipasang. Dependency yang hanya mendukung versi Node.js lebih baru tidak boleh dipasang.
- Build produksi di Cloudflare Pages menggunakan versi Node.js yang sama, dikonfigurasi melalui environment variable NODE_VERSION.
- Versi dependency yang dikunci berdasarkan pemeriksaan registry npm pada 24 Desember 2026 (Node.js 18 sebagai batas): npm 10.9.11, vite 6.4.6, @supabase/supabase-js 2.78.0, playwright 1.61.1, dan create-vite 6.5.0. Versi ini harus dibuktikan dengan npm install dan npm run build di Node.js 18.20.8 sebelum digunakan.
- npm 11 ke atas tidak kompatibel dengan Node.js 18. Upgrade npm global ke versi terbaru tidak boleh dilakukan di perangkat pengembangan.
- Pengujian browser di perangkat pengembangan macOS Catalina tidak dapat dilakukan untuk Chromium. Hasil uji pada 24 Desember 2026: Playwright 1.61.1 berhasil mengunduh Chrome for Testing 149, tetapi menolak menjalankan chromium-headless-shell dengan pesan "does not support chromium-headless-shell on mac10.15". Safari di macOS Catalina juga tidak dapat diperbarui melewati Safari 13, sehingga tidak merepresentasikan Safari versi terbaru. Pengujian E2E dijalankan pada lingkungan lain, misalnya CI (lihat bagian 19 butir 28).

---

17. PROJECT PRIORITY AND DEVELOPMENT PHASES

Phase 1 — MVP

Prioritas utama:

- Project initialization.
- Company profile.
- Public homepage.
- Event schedule.
- Event detail.
- Admin authentication.
- RBAC and permission.
- Event management.
- Registration management.
- Manual payment verification.
- Basic tenant management.
- Activity log.
- Initial deployment.

Phase 2 — Operational Enhancement

- Portfolio management.
- Advanced dashboard.
- Reporting.
- Inquiry management.
- Advanced tenant management.
- Stand allocation.
- Content management enhancement.

Phase 3 — Future Development

Fitur yang dapat dipertimbangkan:

- QR-based check-in.
- Payment gateway.
- Automated notifications.
- WhatsApp integration.
- Advanced analytics.
- Multi-event operational reporting.

Fitur fase lanjutan tidak menjadi kewajiban MVP.

---

18. ASSUMPTIONS, DEPENDENCIES, AND RISKS

18.1 Assumptions

- MG’S Event Organizer menyetujui penggunaan identitas brand yang diberikan.
- Data event dapat berubah sewaktu-waktu.
- Admin bertanggung jawab memperbarui informasi event.
- Jumlah pendaftar awal kurang dari 500 per event.
- Pembayaran awal dilakukan melalui transfer bank manual.
- Pengelolaan akun admin dilakukan oleh Super Admin.

  18.2 Dependencies

- Supabase.
- Cloudflare Pages.
- GitHub.
- Node.js 18.20.8 (lihat 16.7).
- npm.
- Browser modern.
- Koneksi internet.

  18.3 Risks

Risiko| Dampak| Mitigasi
Informasi event berubah| Informasi publik tidak akurat| Event management dinamis
Kesalahan permission| Kebocoran data| RLS dan pengujian authorization
Bukti pembayaran tidak valid| Kesalahan verifikasi| Proses verifikasi manual
File upload berbahaya| Risiko keamanan| Validasi dan pembatasan file
Data personel tidak disetujui untuk publikasi| Risiko privasi| Persetujuan sebelum publikasi
Kuota terlampaui| Masalah operasional| Validasi transaksi dan kuota
Perubahan layanan gratis| Biaya tambahan| Pemantauan kuota dan batas layanan
Eskalasi permission oleh Basic Admin| Akses data tidak sah| Aturan anti-eskalasi (7.3) dan pengujian security (15.4)
Spam dan penyalahgunaan upload publik| Biaya storage dan gangguan operasional| Rate limit dan batas ukuran file (11.4)
Race condition pada kuota| Pendaftaran melebihi kuota| Penguncian baris pada fungsi database (8.4)
Node.js 18 sudah end-of-life| Tidak ada patch keamanan dari upstream| Pencatatan risiko, pemantauan, dan evaluasi upgrade (16.7)

---

19. OPEN ISSUES AND PENDING CONFIRMATION

Hal-hal berikut belum dapat dipastikan dari dokumen yang tersedia dan harus dikonfirmasi sebelum implementasi terkait difinalisasi.

1. Nama legal atau nama resmi perusahaan untuk kebutuhan administratif.
2. Apakah Majestic Grande merupakan kepanjangan resmi MG’S atau hanya identitas brand.
3. Nomor kontak Om Ferry.
4. Persetujuan publikasi nomor telepon Dewi, Robert, dan Chelsy.
5. Alamat lengkap Gedung Graha Arda.
6. Konfirmasi alamat final Wisma Tugu.
7. Apakah pendaftaran mencakup tenant, pengunjung, atau keduanya.
8. Makna keputusan pendaftaran "both" pada kebutuhan awal: online/offline atau kategori pendaftar yang berbeda.
9. Apakah semua event memiliki biaya pendaftaran.
10. Rekening tujuan pembayaran dan ketentuan pembayaran.
11. Kebijakan pembatalan dan pengembalian pembayaran.
12. Detail field pendaftaran tenant.
13. Apakah stand memiliki penomoran dan alokasi khusus.
14. Identitas visual final untuk website utama dan tema masing-masing event.
15. Status final untuk event, pendaftaran, pembayaran, dan tenant (usulan pada 8.6).
16. Identitas pembanding untuk pencegahan pendaftaran ganda per event (FR-REG-006).
17. Mekanisme pengecekan status pendaftaran oleh pendaftar (FR-REG-004).
18. Mekanisme anti-spam untuk inquiry dan unggahan bukti pembayaran oleh pengguna anonim.
19. Batas ukuran dan tipe file yang diizinkan (11.4 dan 8.5).
20. Konfirmasi zona waktu WIB dan penyimpanan tanggal dalam UTC.
21. Daftar kategori event dan bentuk penyimpanannya (tabel atau enum).
22. Alamat event: diambil dari venue atau event memiliki alamat sendiri.
23. Pemberi dan pemilik permission admin.manage dan permission.manage.
24. Prosedur bootstrap Super Admin pertama.
25. Riwayat pembayaran: tabel terpisah atau cukup memakai activity_logs.
26. Konfigurasi field formulir per jenis pendaftaran, dan kolom kontak untuk pendaftar non-tenant.
27. Evaluasi upgrade Node.js setelah 18.20.8, karena versi ini sudah end-of-life. Evaluasi ulang juga diperlukan jika perangkat pengembangan berubah (16.7).
28. Lingkungan pengujian E2E lintas browser (Chromium, Edge, Firefox, Safari) yang tidak bergantung pada macOS Catalina, karena Chromium dan Safari versi terbaru tidak tersedia di sistem tersebut (16.7).

Keputusan yang belum dikonfirmasi tidak boleh diimplementasikan sebagai aturan bisnis permanen.

---

20. GLOSSARY

Istilah| Definisi
EO| Event Organizer
UMKM| Usaha Mikro, Kecil, dan Menengah
Tenant| Pelaku usaha yang berpartisipasi dalam event
Bazaar| Kegiatan pameran dan penjualan produk
Registration| Proses pendaftaran
Payment Proof| Bukti pembayaran
Super Admin| Administrator teknis sistem
Basic Admin| Administrator operasional dengan permission terbatas
RBAC| Role-Based Access Control
RLS| Row Level Security
BaaS| Backend-as-a-Service
SRS| Software Requirements Specification
ERD| Entity Relationship Diagram
MVP| Minimum Viable Product
WIB| Waktu Indonesia Barat (zona waktu Asia/Jakarta)
RPC| Fungsi PostgreSQL yang dapat dipanggil dari client Supabase
Bootstrap| Proses awal untuk membuat akun Super Admin pertama

---

21. APPENDICES

Appendix A — Reference Documents

Dokumen dan aset yang digunakan sebagai referensi:

1. Logo MG’S Majestic Grande.
2. Poster Schedule Bazaar 2027.
3. Proposal Bazaar UMKM Wisma Tugu, 2026.
4. Informasi tambahan personel dan kontak perusahaan.

Appendix B — Version History

Version| Date| Description
1.0.0| 21 December 2026| Initial SRS baseline
1.1.0| 21 December 2026| Company identity, business profile, event schedule, venue, portfolio, and business requirements updated based on MG’S EO attachments
1.2.0| 24 December 2026| Revisi hasil review: penambahan entitas yang diperlukan, usulan definisi status, aturan anti-eskalasi permission, ID untuk NFR dan BR, koreksi konsistensi prioritas FR, dan open issues baru (butir 15 sampai 26)
1.2.1| 24 December 2026| Penetapan versi Node.js 18.20.8 beserta risiko end-of-life (16.7, 18.2, 18.3, butir 27)
1.2.2| 24 December 2026| Penetapan Node.js 18.20.8 dikonfirmasi owner dengan alasan macOS Catalina 10.15.7; pengunci versi dependency; pembatasan npm; dan butir 28 untuk pengujian E2E
1.2.3| 24 December 2026| Hasil uji Playwright di macOS Catalina: chromium-headless-shell ditolak pada mac10.15; pembaruan butir 28

Appendix C — Technical Baseline

Keputusan teknologi tetap mengikuti SRS v1.0:

- React.
- Vite.
- TypeScript.
- Node.js 18.20.8 (lihat 16.7).
- Tailwind CSS.
- Supabase.
- PostgreSQL.
- Supabase Auth.
- Supabase Storage.
- PostgreSQL RLS.
- GitHub.
- Cloudflare Pages.

Tidak ada migrasi database ke MariaDB.

---

END OF SOFTWARE REQUIREMENTS SPECIFICATION

MG’S EVENT ORGANIZER — COMPANY PROFILE & EVENT MANAGEMENT SYSTEM
