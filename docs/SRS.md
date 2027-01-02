SOFTWARE REQUIREMENTS SPECIFICATION (SRS)

MG’S EVENT ORGANIZER

Company Profile Website & Event Management System

Informasi Dokumen| Keterangan
Nama Sistem| MG’S Event Organizer — Company Profile & Event Management System
Nama Perusahaan| MG’S Event Organizer
Identitas Brand| Majestic Grande (sesuai logo terlampir)
Versi Dokumen| 1.3.3
Status| Revised Draft
Tanggal Pembaruan| 2 Januari 2027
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
Kepanjangan resmi MG’S dan nama brand pada logo| Majestic Grande
Bidang usaha| Event Organizer
Email| mgseventorganizer12@gmail.com
Instagram| @mgseventorganizer12
Website| Belum ditentukan
Logo| Menggunakan logo MG’S Majestic Grande terlampir

MG’S merupakan singkatan resmi dari Majestic Grande. Nama resmi perusahaan untuk kebutuhan administratif adalah MG’S Event Organizer.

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

- Dewi, Robert, dan Chelsy menyetujui publikasi nomor kontak yang tercantum pada SRS.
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

FR-REG-007 — Automatic Cancellation for Unpaid Registration

Sistem harus otomatis membatalkan pendaftaran tenant yang belum melunasi jumlah pembayaran yang diwajibkan pada waktu tujuh hari sebelum loading event. Pemeriksaan pembayaran harus menggunakan catatan pembayaran yang telah diverifikasi admin melalui dashboard, bukan hanya file bukti yang diunggah. Pembatalan otomatis harus mencatat alasan dan waktu pada audit log serta melepaskan kuota/stand sesuai aturan alokasi. Nilai tagihan, DP/pelunasan, tanggal loading, dan status verifikasi harus tersedia dan tervalidasi sebelum job pembatalan berjalan.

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

FR-PAY-007 — Manual Refund Recording

Jika MG’S membatalkan event, seluruh pembayaran yang telah diterima dari tenant harus dikembalikan. Admin mencatat pengembalian dana manual pada dashboard agar jumlah dan aktivitasnya dapat diaudit. Tenant yang membatalkan tidak menerima refund; kewajiban mencari pengganti mengikuti waktu pembatalan (BR-TEN-CAN-02 sampai BR-TEN-CAN-04).

Prioritas: P0.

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

Kontak telepon Dewi, Robert, dan Chelsy pada bagian 3.2 telah disetujui untuk dipublikasikan. Nomor Om Ferry tidak tersedia dan tidak boleh diperkirakan.

FR-PUB-008 — Inquiry Form

Pengunjung dapat mengirim pertanyaan atau inquiry melalui formulir website.

Formulir harus dilindungi dari pengiriman otomatis melalui pembatasan laju (rate limit) dan mekanisme anti-spam. Mekanisme masih harus dipilih (lihat bagian 19 butir 18).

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
- Loading date and time (used for the seven-day unpaid-registration cancellation rule).
- Venue (referensi ke tabel venues).
- Address (default dari data venue; event dapat memiliki alamat khusus, lihat bagian 19 butir 22).
- Event category (enum tetap: bazaar, exhibition, promotion, community_event, atau corporate_event).
- Registration deadline.
- Tenant-specific registration fee negotiated with admin over WhatsApp and recorded on that registration (no fixed event/stand price).
- Loading date/time (basis rule automatic unpaid cancellation).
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

Pendaftaran pada sistem hanya untuk tenant. Formulir harus membedakan tenant perusahaan dan tenant perorangan. Calon tenant dapat memulai pendaftaran melalui website atau menghubungi admin melalui WhatsApp maupun janji temu offline.

Formulir web mengumpulkan data kontak tenant (nomor kontak dan email) serta data usaha. Formulir web tidak menyediakan unggahan file oleh tenant; bukti produk dikirim tenant melalui WhatsApp admin saat verifikasi (bagian 19 butir 26). Field formulir tetap, dengan dua variasi berdasarkan tipe tenant (bagian 19 butir 26). Setelah pendaftaran online, sistem menyediakan tindakan untuk membuka WhatsApp admin dengan template pesan berisi profil tenant dan pilihan tenant/event. Nomor WhatsApp admin harus dikonfigurasi, bukan dikarang atau dikunci dalam kode.

Prioritas: P0.

FR-REG-002 — Registration Validation

Sistem harus melakukan validasi terhadap data pendaftaran.

Prioritas: P0.

FR-REG-003 — Registration Code

Sistem menghasilkan kode registrasi unik.

Prioritas: P0.

FR-REG-004 — Registration Status

Tenant dapat memeriksa status pendaftaran menggunakan kode registrasi dan email yang didaftarkan. Hanya pendaftar yang dapat memberikan kedua data tersebut yang dapat melihat statusnya.

Prioritas: P1.

FR-REG-005 — Registration Administration

Admin dapat:

- Melihat pendaftaran.
- Melihat detail pendaftaran.
- Memperbarui status sesuai permission.
- Mengekspor data pendaftaran.

Prioritas: P0.

FR-REG-006 — Duplicate Prevention

Sistem harus mencegah lebih dari satu pendaftaran tenant dengan email yang sama untuk event yang sama. Perbandingan email dan pembuatan pendaftaran harus aman terhadap permintaan bersamaan.

Prioritas: P0.

---

5.4 Payment Management

FR-PAY-001 — Manual Payment Coordination

Seluruh event berbayar. Total biaya dan nominal DP (jika dipilih) disepakati khusus untuk setiap tenant melalui WhatsApp dan dicatat admin pada pendaftaran di dashboard; tidak ada tarif/nominal DP tetap per event atau stand. Skema yang dapat disepakati adalah DP diikuti pelunasan atau pembayaran lunas sekaligus. Tenant membayar secara manual melalui admin MG’S, bukan melalui payment gateway. Website mengarahkan tenant ke WhatsApp admin dengan template pesan yang menyertakan profil tenant dan pilihan event/tenant. Detail rekening dan ketentuan pembayaran diinformasikan oleh admin; nomor WhatsApp/rekening tujuan belum ditetapkan dalam SRS.

Prioritas: P0.

FR-PAY-002 — Payment Proof Upload

Tenant mengirimkan bukti pembayaran kepada admin di luar website. Hanya admin terautentikasi dengan permission yang sesuai yang dapat mencatat pembayaran dan mengunggah bukti melalui dashboard. Pengguna publik/anonim tidak dapat mengunggah bukti pembayaran. File dibatasi ke JPG/JPEG, PNG, atau PDF dengan ukuran maksimum 10 MB (lihat 11.4).

Prioritas: P0.

FR-PAY-003 — Payment Verification

Admin dengan permission yang sesuai dapat memverifikasi pembayaran.

Prioritas: P0.

FR-PAY-004 — Payment Rejection

Admin dapat menolak pembayaran dengan alasan yang tercatat.

Prioritas: P0.

FR-PAY-005 — Payment History

Sistem menyimpan setiap perubahan status pembayaran secara terpisah dari activity log, menggunakan entitas payment_status_history.

Prioritas: P0.

FR-PAY-006 — Payment Report

Admin dengan permission yang sesuai dapat melihat dan mengekspor laporan pembayaran.

Prioritas: P1.

---

5.5 Tenant Management

FR-TEN-001 — Tenant Data

Sistem menyimpan informasi tenant.

Data dapat meliputi:

- Tipe tenant: perusahaan atau perorangan.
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

Untuk event dengan stand, tenant memilih stand yang masih tersedia sesuai stok. Sistem harus menampilkan ketersediaan terkini dan mencegah satu stand dialokasikan kepada lebih dari satu tenant. Pilihan dikunci sebagai alokasi saat pembayaran DP atau pelunasan terverifikasi admin. Stand pilihan dari pendaftaran yang belum terverifikasi ditahan dengan status menunggu verifikasi sampai tujuh hari sebelum loading (lihat bagian 19 butir 13). Nomor stand unik per gedung dan dapat dipakai berulang di setiap event.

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
- Mengelola konten web, termasuk jadwal bazaar dan informasi publik.
- Memiliki akses penuh (ALL ACCESS) ke seluruh fitur dan data sistem.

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

Sistem harus memiliki prosedur bootstrap yang didokumentasikan untuk membuat Super Admin pertama. Prosedur ini tidak boleh berupa pendaftaran publik dan tidak boleh menyimpan kredensial di repository. Prosedur yang disetujui: migration SQL membuat struktur, akun Super Admin pertama dibuat melalui Supabase Auth, lalu role super_admin diset manual oleh maintainer (bagian 19 butir 24).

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
- Pembatalan pendaftaran otomatis karena belum lunas.
- Pencatatan refund manual.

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
3. Calon tenant memilih pendaftaran online dan tipe tenant (perusahaan atau perorangan), atau menghubungi admin melalui WhatsApp/janji temu offline.
4. Calon tenant mengisi informasi pendaftaran dan memilih stand yang masih tersedia apabila event menggunakan stand.
5. Sistem memvalidasi data, mencegah duplikasi berdasarkan email per event, lalu membuat kode registrasi unik.
6. Sistem menyimpan pendaftaran dan menampilkan tautan WhatsApp admin dengan template berisi profil tenant serta pilihannya.
7. Tenant dan admin menyepakati biaya khusus tenant serta pembayaran secara manual melalui WhatsApp.
8. Admin mencatat nominal tagihan yang disepakati serta pembayaran, lalu mengunggah bukti yang diterima melalui dashboard.
9. Admin memverifikasi atau menolak pembayaran; sistem menyimpan perubahan status dan riwayatnya.

6.4 Payment Workflow

1. Tenant menghubungi admin melalui WhatsApp dan menerima instruksi pembayaran manual.
2. Tenant membayar di luar sistem dan mengirimkan bukti kepada admin.
3. Admin mencatat transaksi serta mengunggah bukti melalui dashboard.
4. Admin memeriksa bukti lalu menyetujui atau menolak pembayaran dengan alasan.
5. Sistem memperbarui status pembayaran/pendaftaran dan mencatat audit serta riwayat status.

6.5 Tenant Workflow

1. Calon tenant melihat event.
2. Calon tenant memilih tipe perusahaan atau perorangan dan mendaftar melalui website, WhatsApp, atau janji temu.
3. Untuk pendaftaran web, tenant mengisi formulir dan memilih stand yang masih tersedia jika event menyediakan stand.
4. Sistem menyimpan pendaftaran dan membuka koordinasi lanjutan melalui WhatsApp admin.
5. Admin memeriksa data serta memperbarui status tenant/pendaftaran.
6. Tenant dan admin mengoordinasikan pembayaran manual; admin mencatat pembayaran dan bukti melalui dashboard.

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
- Mengelola konten web, termasuk jadwal bazaar dan informasi publik.
- Memiliki akses penuh (ALL ACCESS) ke seluruh fitur dan data sistem.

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
"payment.record"| Mencatat pembayaran dan bukti (disetujui, bagian 19 butir 35)
"payment.refund"| Mencatat refund manual (disetujui, bagian 19 butir 35)
"registration.create"| Membuat pendaftaran manual oleh admin (disetujui, bagian 19 butir 35)
"registration.cancel"| Membatalkan pendaftaran (disetujui, bagian 19 butir 35)
"venue.manage"| Mengelola data venue (disetujui, bagian 19 butir 35)
"stand.manage"| Mengelola stand per venue (disetujui, bagian 19 butir 35)

7.3 Authorization Rules

1. Super Admin memiliki akses penuh (ALL ACCESS) dan melewati pemeriksaan permission per fitur. Kebijakan RLS memiliki cabang khusus untuk role super_admin.
2. Basic Admin hanya dapat mengakses permission yang diberikan.
3. Basic Admin tidak dapat memberikan permission kepada dirinya sendiri.
4. Basic Admin tidak dapat mengubah role sistem.
5. Basic Admin tidak dapat mengelola akun Super Admin.
6. Permission harus diperiksa pada sisi database menggunakan RLS.
7. Menyembunyikan tombol pada frontend bukan mekanisme keamanan yang memadai.
8. Setiap perubahan permission harus dicatat.
9. Permission admin.manage dan permission.manage hanya dimiliki dan diberikan oleh Super Admin (keputusan owner, bagian 19 butir 23).
10. Basic Admin tidak dapat memberikan atau mencabut permission. Pemberian dan pencabutan permission hanya dilakukan oleh Super Admin. Pembatasan ini wajib ditegakkan di database (bagian 19 butir 31).
11. Akun Basic Admin yang dinonaktifkan kehilangan akses segera, termasuk sesi yang sedang aktif.
12. Klien publik dan akun admin tidak dapat mengubah status registrasi atau pembayaran secara langsung. Perubahan status hanya dilakukan melalui fungsi resmi yang memeriksa permission (lihat 8.4 butir 17).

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
- loading_at
- venue_id
- address_override (opsional; kosong berarti alamat mengikuti venues.address)
- category (enum: bazaar, exhibition, promotion, community_event, corporate_event)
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
- tenant_type (company atau individual, lihat bagian 19 butir 44)
- tenant_status (lihat 8.6)
- created_at
- updated_at

7. event_registrations

Menyimpan pendaftaran tenant untuk suatu event.

Tipe tenant dicatat pada tenants (lihat butir 6 dan bagian 19 butir 44). Field formulir tetap (lihat bagian 19 butir 26).

Atribut:

- id
- event_id
- tenant_id
- registration_code
- contact_email
- agreed_fee_amount (total biaya yang disepakati tenant dengan admin; disimpan sebagai numerik desimal, lihat bagian 19 butir 10)
- payment_plan (full_payment atau down_payment_then_balance)
- agreed_down_payment_amount (nominal DP yang disepakati; nullable untuk full_payment)
- stand_id (nullable; kosong jika event tanpa stand)
- registration_status
- stand_allocation_status (held, allocated, released; lihat bagian 19 butir 13)
- cancellation_window (tenant_over_7d, tenant_1_to_6d, system_unpaid_h7)
- cancelled_at
- cancellation_reason
- replacement_required (true jika pembatalan 1 sampai 6 hari memerlukan pengganti; lihat butir 47)
- replaces_registration_id (registrasi yang dibatalkan yang digantikan; unik; lihat butir 47)
- created_at
- updated_at

8. payments

Menyimpan informasi pembayaran.

Atribut:

- id
- registration_id
- amount
- payment_method (bank_transfer atau cash)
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

13. event category enum

Kategori event berupa enum tetap: bazaar, exhibition, promotion, community_event, corporate_event. Enum bukan entitas/tabel referensi.

14. tenant_type enum

Tipe tenant untuk pendaftaran: company (perusahaan) atau individual (perorangan). Tipe ini disimpan sebagai enum, bukan tabel.

15. registration_form_fields (ditunda ke P2, tidak digunakan di MVP)

Tidak digunakan di MVP karena formulir bersifat tetap (bagian 19 butir 26).

Atribut:

- id
- event_id
- tenant_type
- field_key
- label
- field_type
- is_required
- options
- sort_order

16. payment_status_history

Menyimpan riwayat perubahan status pembayaran secara terpisah dari activity_logs (FR-PAY-005).

Atribut:

- id
- payment_id
- from_status
- to_status
- changed_by
- reason
- created_at

17. payment_refunds (usulan)

Mencatat pengembalian dana manual, termasuk refund penuh ketika MG’S membatalkan event.

Atribut:

- id
- registration_id
- amount
- reason
- recorded_by
- refunded_at
- notes
- created_at

18. stands

Menyimpan stand per gedung (lihat bagian 19 butir 13).

Atribut:

- id
- venue_id
- stand_number
- created_at
- updated_at

  8.3 Database Relationship

Relasi utama:

- Satu event dapat memiliki banyak registration.
- Satu tenant dapat mengikuti banyak event.
- Satu registration dapat memiliki satu atau lebih catatan pembayaran sesuai kebijakan pembayaran.
- Satu registration dapat memiliki catatan refund apabila dana dikembalikan.
- Satu venue dapat digunakan oleh banyak event.
- Kategori event disimpan sebagai enum pada event.
- Pendaftaran tenant dibedakan menjadi perusahaan atau perorangan.
- Satu pembayaran memiliki banyak entri riwayat status.
- Satu admin dapat memiliki banyak permission.
- Satu permission dapat diberikan kepada banyak admin.
- Satu admin dapat menghasilkan banyak activity log.

  8.4 Database Constraints

1. Gunakan primary key untuk seluruh entitas.
2. Gunakan foreign key untuk menjaga integritas relasi.
3. Gunakan unique constraint pada slug event.
4. Gunakan unique constraint pada registration code.
5. Gunakan unique constraint gabungan pada event_id dan contact_email untuk mencegah pendaftaran ganda.
6. Gunakan constraint untuk mencegah nilai pembayaran negatif.
7. Gunakan timestamp untuk audit perubahan.
8. Gunakan transaksi untuk operasi yang memengaruhi kuota, stand, dan status pendaftaran.
9. Hindari penghapusan permanen pada data transaksi penting apabila masih diperlukan untuk audit.
10. Penghitungan kuota dan ketersediaan stand dilakukan di database melalui fungsi PostgreSQL dengan penguncian baris. Frontend tidak boleh menghitung ketersediaan secara terpisah.
11. Transisi status hanya diizinkan sesuai 8.6 dan ditegakkan di database.
12. Tabel activity_logs hanya dapat ditulis melalui trigger atau fungsi database, bukan langsung dari client, dan tidak dapat diubah atau dihapus oleh Basic Admin.
13. Tabel payment_status_history diisi otomatis saat status pembayaran berubah.
14. Job pembatalan otomatis hanya membatalkan registration jika jumlah pembayaran terverifikasi belum memenuhi kewajiban pembayaran yang tercatat; bukti yang baru diunggah tanpa verifikasi tidak dihitung sebagai pembayaran lunas.
15. Gunakan unique constraint pada stands(venue_id, stand_number). Satu stand hanya dapat dialokasikan kepada satu registration aktif per event, ditegakkan di database melalui unique constraint pada event_registrations(event_id, stand_id) untuk registration berstatus submitted, awaiting_payment, atau confirmed.
16. Nominal kesepakatan registrasi (agreed_fee_amount, payment_plan, agreed_down_payment_amount) tidak dapat diubah setelah ada pembayaran berstatus verified untuk registrasi tersebut (trigger guard_fee_after_verified; lihat butir 45).
17. Status registrasi dan pembayaran hanya dapat diubah melalui fungsi resmi. Klien tidak memiliki hak UPDATE langsung pada kolom status (lihat 7.3 butir 12).
18. Satu registrasi hanya dapat menjadi pengganti bagi satu registrasi yang dibatalkan, ditegakkan oleh unique constraint pada replaces_registration_id (lihat butir 47).

8.5 Storage Specification

Supabase Storage digunakan untuk:

- Logo perusahaan.
- Cover event.
- Dokumentasi event.
- Bukti pembayaran.
- Bukti produk tenant.
- File pendukung lainnya.

Bukti pembayaran harus disimpan pada bucket privat.

Akses file harus diberikan melalui kebijakan akses yang sesuai.

Bukti pembayaran hanya dapat diunggah oleh admin berwenang melalui dashboard, ke bucket privat, dengan tipe JPG/JPEG, PNG, atau PDF dan ukuran maksimum 10 MB. Pengguna publik/anonim tidak memiliki izin upload. Bukti produk tenant diterima melalui WhatsApp dan diunggah admin berwenang dengan aturan yang sama.

---

8.6 Status Definitions (Disetujui)

Nilai status berikut disetujui untuk implementasi berdasarkan FR-EVT, FR-REG, FR-PAY, FR-TEN, dan alur pada bagian 6.

event_status: draft, published, closed, cancelled.

- Transisi yang disetujui: draft ke published, published ke closed, published ke cancelled, closed ke cancelled.
- Transisi closed ke published (membuka kembali pendaftaran) disetujui untuk Super Admin dan Basic Admin yang berwenang (lihat bagian 19 butir 15).

registration_status: submitted, awaiting_payment, confirmed, rejected, cancelled.

- Seluruh event berbayar. Pendaftaran masuk ke awaiting_payment setelah data pendaftaran diterima; menjadi confirmed setelah pembayaran diverifikasi.
- Satu pembayaran terverifikasi, baik DP maupun parsial, sudah mengonfirmasi registrasi. Kewajiban pelunasan sebelum H-7 tetap berlaku (lihat butir 29 dan 46).
- Status tampilan web "menunggu verifikasi" untuk pendaftaran yang stand-nya ditahan dipetakan ke registration_status = awaiting_payment (lihat bagian 19 butir 13).

Transisi registration_status yang disetujui (bagian 19 butir 34): submitted ke awaiting_payment, submitted ke rejected, submitted ke cancelled, awaiting_payment ke confirmed, awaiting_payment ke rejected, awaiting_payment ke cancelled, dan confirmed ke cancelled. Status rejected dan cancelled merupakan status akhir. Transisi di luar daftar ini ditolak oleh database.

payment_status: pending, submitted, verified, rejected.

- Transisi: pending ke submitted (admin mencatat pembayaran dan mengunggah bukti), submitted ke verified, submitted ke rejected (alasan wajib), rejected ke submitted (admin mencatat pembayaran/bukti pengganti).

tenant_status: submitted, approved, rejected, inactive.

Aturan implementasi: nilai status dibatasi oleh constraint database. Transisi di luar daftar di atas ditolak oleh database, tidak hanya oleh frontend. Setiap perubahan status tercatat sesuai FR-AUD-001 dan riwayat pembayaran sesuai FR-PAY-005.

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

Identitas website utama menggunakan palet pastel yang lembut dengan pink, lavender, putih, dan gold sebagai referensi dari logo MG’S Majestic Grande. Arah visual brand menyeimbangkan kesan megah pada event dengan pengelolaan yang santai dan ramah. Lampiran schedule Bazaar 2027 menggunakan gaya visual navy, gold, dan putih sebagai tema kampanye event.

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

- NFR-SEC-UPL-01 — Bukti pembayaran dan bukti produk hanya dapat diunggah oleh admin berwenang melalui dashboard; pengguna publik/anonim tidak dapat mengunggahnya.
- NFR-SEC-UPL-02 — Batasi file ke JPG/JPEG, PNG, atau PDF dengan ukuran maksimum 10 MB.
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
- BR-GEN-09 — Tanggal dan waktu operasional ditampilkan dan ditafsirkan dalam WIB (Asia/Jakarta, UTC+07:00). Timestamp disimpan sebagai timestamptz (lihat bagian 19 butir 20).

  12.2 Registration Rules

- BR-REG-01 — Setiap pendaftaran harus memiliki kode unik.
- BR-REG-02 — Pendaftaran harus memenuhi validasi.
- BR-REG-03 — Satu alamat email hanya dapat digunakan untuk satu pendaftaran tenant pada event yang sama.
- BR-REG-04 — Pendaftaran harus terkait dengan event yang valid.
- BR-REG-05 — Kuota tidak boleh terlampaui.
- BR-REG-06 — Penanganan kuota harus aman terhadap pendaftaran bersamaan.

  12.3 Payment Rules

- BR-PAY-01 — Seluruh event berbayar; total tarif, nominal DP, dan skema (DP lalu pelunasan atau lunas sekaligus) dinegosiasikan khusus untuk setiap tenant melalui WhatsApp dan dicatat pada pendaftarannya. Pembayaran dilakukan manual (transfer atau cash) dengan koordinasi tenant dan admin MG’S. Bukti dan catatan setiap pembayaran diverifikasi admin melalui dashboard.
- BR-PAY-02 — Tenant mengirimkan bukti pembayaran kepada admin di luar website; admin berwenang yang mencatat pembayaran dan mengunggah buktinya melalui dashboard.
- BR-PAY-03 — Pembayaran harus diverifikasi oleh admin berwenang.
- BR-PAY-04 — Pembayaran yang ditolak harus memiliki alasan.
- BR-PAY-05 — Status pembayaran harus tercatat.
- BR-PAY-06 — Nilai biaya dinyatakan dalam rupiah dan disimpan sebagai nilai numerik desimal (lihat bagian 19 butir 10).
- BR-PAY-07 — Nominal kesepakatan registrasi tidak dapat diubah setelah ada pembayaran berstatus verified untuk registrasi tersebut (lihat butir 45).
- BR-PAY-08 — Satu pembayaran terverifikasi, baik DP maupun parsial, mengonfirmasi registrasi. Kewajiban pelunasan sesuai butir 29 tetap berlaku (lihat butir 46).

  12.4 Tenant Cancellation Rules

- BR-TEN-CAN-01 — Tujuh hari sebelum waktu loading event, sistem otomatis membatalkan pendaftaran yang belum lunas menurut total pembayaran yang diverifikasi admin di dashboard.
- BR-TEN-CAN-02 — Jika tenant membatalkan tujuh hari atau lebih sebelum loading (termasuk pada hari H-7 sampai pukul 00:00 WIB hari H-6), pembayaran tidak dikembalikan dan tenant tidak wajib mencari pengganti.
- BR-TEN-CAN-03 — Jika tenant membatalkan dalam rentang enam sampai satu hari sebelum loading, pembayaran DP/cash tidak dikembalikan dan tenant wajib mencari tenant pengganti.
- BR-TEN-CAN-04 — Jika MG’S membatalkan event, seluruh pembayaran yang sudah diterima dari tenant dikembalikan.
- BR-TEN-CAN-05 — Pembayaran dan verifikasinya tetap manual melalui admin dashboard. Human error pada pencatatan/verifikasi dapat memicu pembatalan otomatis yang keliru; catatan pembayaran harus dapat diaudit dan diperiksa sebelum/ketika pembatalan dijalankan. Tenggat DP/pelunasan, batas penggantian, dan definisi waktu kalender yang tepat harus ditentukan sebelum otomasi.
- BR-TEN-CAN-06 — Pengganti dikonfirmasi klien kepada admin melalui WhatsApp dan dicatat admin di dashboard. Satu registrasi yang dibatalkan hanya memiliki satu pengganti (lihat butir 47).
- BR-TEN-CAN-07 — Jika MGS membatalkan event, pengembalian dana dicatat pada hari pembatalan tersebut (lihat butir 48 dan 50).

  12.5 Budget Constraints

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

Alamat final yang dikonfirmasi owner (30 Desember 2026):
Jl. Haji R. Rasuna Said Kav. B 7, Setiabudi, Kuningan, Jakarta Selatan, 12910.

Gedung Pertamina (Wisma Tugu)

Alamat final yang dikonfirmasi:
Jl. H. R. Rasuna Said Kavling C No. 7-9, RT. 3/RW. 1, Kuningan, Karet Kuningan, Kecamatan Setiabudi, Kota Jakarta Selatan, Daerah Khusus Ibukota Jakarta 12940.

Gedung Graha Arda

Alamat lengkap yang dikonfirmasi:
Jalan HR. Rasuna Said Kavling B6, RT. 4/RW. 2, Kuningan, Setia Budi, Kecamatan Setiabudi, Kota Jakarta Selatan, Daerah Khusus Ibukota Jakarta 12910.

13.1a Venue Tambahan dari Memori Proyek

Wisma Kodel September

Alamat final yang dikonfirmasi owner (30 Desember 2026):
Jl. H. R. Rasuna Said Kavling B4, RT. 10/RW. 7, Kuningan, Karet Kuningan, Kecamatan Setiabudi, Kota Jakarta Selatan, Daerah Khusus Ibukota Jakarta 12910.
Kota: Jakarta Selatan.

Menara Duta

Alamat final yang dikonfirmasi owner (30 Desember 2026):
Jl. H. R. Rasuna Said Kav. B-9, Jakarta 12910.
Kota: Jakarta Selatan.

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

Alamat Wisma Tugu pada poster/proposal berbeda penulisannya; alamat final di atas telah dikonfirmasi dan menjadi data awal venue. Sistem tetap harus memungkinkan admin memperbarui data venue.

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
10. Admin berwenang dapat mencatat pembayaran dan mengunggah bukti yang diterima tenant melalui dashboard; pengguna publik tidak dapat mengunggah bukti.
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
23. Pendaftaran yang belum lunas otomatis dibatalkan tujuh hari sebelum loading berdasarkan jumlah pembayaran yang diverifikasi admin; bukti yang belum diverifikasi tidak dihitung lunas.
24. Pembatalan oleh tenant lebih dari tujuh hari sebelum loading tidak mendapat refund dan tidak wajib menyediakan pengganti; pembatalan 1–6 hari sebelumnya tidak mendapat refund dan wajib menyediakan pengganti.
25. Pembatalan event oleh MG’S mengembalikan seluruh pembayaran yang diterima dan dicatat untuk audit.
26. Catatan verifikasi pembayaran, pembatalan otomatis, dan refund dapat ditelusuri melalui actor, timestamp, alasan, serta jumlah pembayaran/refund terkait.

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
- Automated unpaid-registration cancellation and manual refund recording.
- Cancellation/refund rules by event loading date and verified payment total.
- Fungsi kuota pada database dengan pendaftaran paralel.
- Transisi status yang tidak diizinkan.
- Kunci nominal setelah pembayaran terverifikasi, dan alur pengganti (butir 45 dan 47).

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

Pengujian browser mengikuti daftar pada 9.4 (Google Chrome, Microsoft Edge, Mozilla Firefox, Safari) dan dijalankan di CI (bagian 19 butir 28).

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

Versi Node.js yang digunakan untuk pengembangan, pengujian, dan build adalah 18.20.8. Versi ini ditetapkan berdasarkan keputusan owner dan dikonfirmasi ulang pada 25 Desember 2026 (bagian 19 butir 27). Alasan utamanya: perangkat pengembangan menjalankan macOS Catalina 10.15.8, yang menurut owner hanya didukung hingga Node.js 18.20.8.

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
- Integrasi WhatsApp API dan automasi (tautan WhatsApp berisi template pesan untuk alur MVP bukan integrasi API).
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
- Pembayaran dilakukan secara manual melalui transfer atau cash; admin mengelola pencatatan dan verifikasi di dashboard.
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
Human error pada pencatatan/verifikasi admin| Pendaftaran lunas salah dianggap belum lunas dan dibatalkan otomatis| Validasi input, audit trail, dan rekonsiliasi pembayaran sebelum/ketika job pembatalan berjalan
Data personel| Risiko privasi| Publikasikan hanya kontak yang disetujui; telepon Dewi, Robert, dan Chelsy telah disetujui (3.2)
Kuota terlampaui| Masalah operasional| Validasi transaksi dan kuota
Perubahan layanan gratis| Biaya tambahan| Pemantauan kuota dan batas layanan
Eskalasi permission oleh Basic Admin| Akses data tidak sah| Aturan anti-eskalasi (7.3) dan pengujian security (15.4)
Spam pada inquiry publik| Gangguan operasional| Pilih rate limit dan mekanisme anti-spam (FR-PUB-008); upload bukti publik dinonaktifkan
Race condition pada kuota| Pendaftaran melebihi kuota| Penguncian baris pada fungsi database (8.4)
Node.js 18 sudah end-of-life| Tidak ada patch keamanan dari upstream| Pencatatan risiko, pemantauan, dan evaluasi upgrade (16.7)

---

19. DECISION LOG AND PENDING CONFIRMATION

Item 1-21 diperbarui berdasarkan konfirmasi owner pada 24 Desember 2026. Item 10, 11, 12, 13, 15, 18, 20, 22, 23, 24, 26, 27, dan 28 diperbarui pada 25 Desember 2026. Item 10, 31, 34, 35, dan 29 sampai 38 diperbarui atau ditambahkan pada 29 Desember 2026. Item 33 dan 38 diperbarui, dan item 42 sampai 43 ditambahkan, pada 30 Desember 2026. Item 44 ditambahkan, pada 1 Januari 2027. Item 45 sampai 51 ditambahkan, pada 2 Januari 2027.

1. **Dikonfirmasi** — Nama resmi perusahaan untuk kebutuhan administratif adalah MG’S Event Organizer.
2. **Dikonfirmasi** — Majestic Grande merupakan kepanjangan resmi MG’S.
3. **Dikonfirmasi** — Nomor kontak Om Ferry tidak tersedia; jangan mengarang atau memublikasikan nomor perkiraan.
4. **Dikonfirmasi** — Dewi, Robert, dan Chelsy menyetujui publikasi nomor telepon yang tercantum pada bagian 3.2.
5. **Dikonfirmasi** — Alamat Gedung Graha Arda tercantum pada bagian 13.1.
6. **Dikonfirmasi** — Alamat final Wisma Tugu tercantum pada bagian 13.1; data alamat awal poster/proposal digantikan untuk publikasi.
7. **Dikonfirmasi** — Pendaftaran sistem hanya mencakup tenant, bukan pengunjung.
8. **Dikonfirmasi** — Tenant dapat mendaftar online melalui website atau offline melalui janji temu/WhatsApp admin.
9. **Dikonfirmasi** — Semua event memiliki biaya pendaftaran.
10. **Dikonfirmasi** — Semua event berbayar; total tarif dan (jika dipilih) nominal DP dinegosiasikan per tenant melalui WhatsApp dan dicatat admin. Skema dapat berupa DP lalu pelunasan atau lunas sekaligus. Pembayaran manual (transfer atau cash) dicatat dan diverifikasi admin di dashboard; rekening tidak ditampilkan/dikunci pada website. DP dilakukan saat verifikasi ke admin melalui WhatsApp. Tenggat DP/pelunasan sama dengan tenggat pembatalan otomatis, yaitu tujuh hari sebelum loading. Nilai uang disimpan sebagai tipe numerik desimal NUMERIC(14,2), bukan float (dikonfirmasi owner).
11. **Dikonfirmasi** — Pendaftaran yang belum lunas dibatalkan otomatis tujuh hari sebelum loading berdasarkan data pembayaran yang diverifikasi admin; human error pada input/verifikasi dicatat sebagai risiko. Loading didefinisikan sebagai hari barang-barang masuk ke gedung event. Jika tenant membatalkan lebih dari tujuh hari sebelumnya, tidak ada refund dan tidak wajib mencari pengganti. Jika membatalkan 1–6 hari sebelumnya, tidak ada refund dan wajib mencari pengganti. Pembatalan oleh MG’S mengembalikan seluruh pembayaran. Pengganti disetujui melalui verifikasi WhatsApp, lalu admin memperbarui statusnya di situs web melalui dashboard.
12. **Dikonfirmasi** — Formulir membedakan tenant perusahaan dan perorangan. Formulir bersifat tetap (tidak dikonfigurasi per event) dengan dua variasi berdasarkan tipe tenant. Rincian field pada butir 26 (rekomendasi analis berdasarkan data SRS).
13. **Dikonfirmasi** — Tenant memilih stand dari stok yang masih kosong. Stand dikunci sebagai alokasi saat pembayaran DP atau pelunasan terverifikasi oleh admin. Stand pilihan dari pendaftaran yang belum terverifikasi ditahan dengan status menunggu verifikasi pada situs web, sampai tujuh hari sebelum loading; setelah itu stand dilepas bersamaan dengan pembatalan otomatis (FR-REG-007). Nomor stand unik per gedung dan dapat dipakai berulang pada setiap event di gedung tersebut. Satu stand hanya dapat dialokasikan kepada satu registration aktif per event.
14. **Dikonfirmasi** — Identitas utama website menggunakan warna pastel yang lembut, sesuai logo pink/lavender/putih/gold dan makna brand megah namun santai/ramah. Tema kampanye tiap event tetap dapat berbeda.
15. **Dikonfirmasi** — Nilai status pada bagian 8.6 disetujui. Event dapat dibuka kembali dari closed ke published oleh Super Admin maupun Basic Admin yang berwenang. Hak ini diberikan melalui permission event.update (dikonfirmasi owner).
16. **Dikonfirmasi** — Email menjadi identitas pencegahan pendaftaran ganda untuk event yang sama (FR-REG-006).
17. **Dikonfirmasi** — Status pendaftaran dicek menggunakan kode registrasi dan email (FR-REG-004).
18. **Dikonfirmasi** — Upload bukti pembayaran hanya dilakukan admin melalui dashboard; tenant mengirim bukti kepada admin di luar website. Mekanisme anti-spam inquiry publik: Cloudflare Turnstile dengan verifikasi di sisi server, honeypot field, dan rate limit per alamat IP pada endpoint inquiry (rekomendasi analis yang disetujui owner).
19. **Dikonfirmasi** — Bukti pembayaran berformat JPG/JPEG, PNG, atau PDF dengan ukuran maksimum 10 MB.
20. **Dikonfirmasi** — Zona operasional dan tampilan adalah WIB (Asia/Jakarta, UTC+07:00). Timestamp disimpan sebagai timestamptz dan ditampilkan dalam WIB.
21. **Dikonfirmasi** — Kategori event menggunakan enum tetap berdasarkan jenis kegiatan MG’S: bazaar, exhibition, promotion, community_event, corporate_event.
22. **Dikonfirmasi** — Event dapat memiliki alamat khusus yang berbeda dari venue. Secara default alamat mengikuti venue. Beberapa event dapat memakai gedung yang sama dengan timeline berbeda.
23. **Dikonfirmasi** — Permission admin.manage dan permission.manage hanya dimiliki dan diberikan oleh Super Admin (bagian 7.3 poin 9).
24. **Dikonfirmasi** — Prosedur bootstrap Super Admin pertama dilakukan melalui migration SQL. Akun dibuat melalui Supabase Auth, lalu role super_admin diset manual oleh maintainer. Owner juga menyatakan Super Admin memiliki akses penuh (ALL ACCESS) dan mengelola konten web (jadwal bazaar, informasi).
25. **Dikonfirmasi** — Riwayat status pembayaran menggunakan tabel payment_status_history terpisah dari activity_logs.
26. **Dikonfirmasi** (rekomendasi analis berdasarkan data SRS) — Pendaftar adalah tenant (perusahaan/perorangan). Formulir web tetap dengan field umum: nama penanggung jawab, nomor kontak (WhatsApp), email, nama usaha, kategori usaha (enum sesuai bagian 13.2: fashion, food & beverage, multi product, beauty, accessories, handmade), dan deskripsi usaha singkat. Tambahan untuk perusahaan: alamat usaha. Tambahan untuk perorangan: alamat domisili. Formulir tidak meminta NIK, tidak meminta NPWP tenant, dan tidak memiliki unggahan file; bukti produk dikirim melalui WhatsApp saat verifikasi lalu diunggah admin ke dashboard. Tenant perusahaan menggunakan NPWP Robert (co-owner), dikonfirmasi owner.
27. **Dikonfirmasi** — Node.js tetap 18.20.8 (keputusan owner, 25 Desember 2026) karena perangkat pengembangan macOS Catalina 10.15.8 hanya mendukung hingga versi tersebut. Risiko Node.js 18 end-of-life tetap dicatat (18.3). Upgrade hanya dievaluasi ulang jika perangkat pengembangan berubah (16.7).
28. **Dikonfirmasi** — Pengujian E2E lintas browser (Chromium, Edge, Firefox, Safari) dijalankan di CI, tidak di perangkat pengembangan macOS Catalina (16.7). Konfigurasi runner CI dan pemenuhan pengujian Safari masih perlu ditetapkan.

29. **Dikonfirmasi owner (29 Desember 2026)** - Pembatalan otomatis H-7 mensyaratkan pelunasan penuh berdasarkan total tagihan yang disepakati. DP saja tidak memenuhi syarat. Pemeriksaan dilakukan pada tanggal H-7 sesuai zona WIB (BR-TEN-CAN-01).
30. **Dikonfirmasi owner (29 Desember 2026)** - Pembatasan email unik per event bersifat literal dan berlaku juga untuk registrasi yang sudah dibatalkan (FR-REG-006). Tenant yang dibatalkan tidak dapat mendaftar ulang dengan email yang sama pada event yang sama.
31. **Dikonfirmasi owner (29 Desember 2026)** - Hanya Super Admin yang dapat memberikan atau mencabut permission. Basic Admin tidak memiliki jalur pemberian permission. Revisi bagian 7.3 butir 10 mengikuti keputusan ini.
32. **Dikonfirmasi owner (29 Desember 2026)** - Tenant merupakan data master usaha. Tenant dapat dipakai ulang untuk beberapa registrasi berdasarkan email.
33. **Dikonfirmasi owner (29 Desember 2026)** - Kedua daftar venue dinyatakan valid: venue dari memori proyek (Wisma Kodel September dan Menara Duta) dan venue dari bagian 13 (Gedung Lina, Gedung Pertamina (Wisma Tugu), dan Gedung Graha Arda). Nama dan alamat kedua venue tambahan telah dilengkapi pada bagian 13.1a dan butir 43.
34. **Dikonfirmasi owner (29 Desember 2026)** - Usulan transisi registration_status pada bagian 8.6 disetujui sebagaimana tertulis di bagian 8.6.
35. **Dikonfirmasi owner (29 Desember 2026)** - Enam permission usulan disetujui: payment.record, payment.refund, registration.create, registration.cancel, venue.manage, dan stand.manage. Permission ini ditambahkan pada bagian 7.2.
36. **Dikonfirmasi owner (29 Desember 2026)** - Tanggal loading boleh sama dengan tanggal mulai event.
37. **Dikonfirmasi owner (29 Desember 2026)** - Kode registrasi terdiri dari awalan MGS- dan 10 karakter huruf kapital atau angka.
38. **Dikonfirmasi owner (30 Desember 2026)** - Pembatalan oleh tenant pada hari H-7 sebelum loading diperlakukan sama dengan pembatalan tujuh hari atau lebih sebelum loading: pembayaran tidak dikembalikan dan tenant tidak wajib mencari pengganti. Jendela ini berakhir pada pukul 00:00 WIB hari H-6 (lihat BR-TEN-CAN-02 dan 03).
39. **Dikonfirmasi owner (29 Desember 2026)** - Jadwal pemeriksaan pembatalan otomatis H-7 dijalankan pukul 00:00 WIB. Keputusan ini menggantikan jadwal 08:00 WIB pada migrasi awal.
40. **Dikonfirmasi owner (29 Desember 2026)** - Registrasi tanpa nilai tagihan (agreed_fee_amount kosong) tidak dibatalkan otomatis. Registrasi tersebut dilewati dan dicatat ke activity log dengan alasan nilai tagihan belum tercatat (rekomendasi analis, disetujui owner).
41. **Dikonfirmasi owner (29 Desember 2026)** - Bukti pembayaran dan bukti produk dapat diunggah oleh semua admin aktif, yaitu super admin dan basic admin, tanpa syarat permission tambahan.
42. **Dikonfirmasi owner (30 Desember 2026)** - Tenant yang sudah lunas lalu membatalkan pada hari H-7 sebelum loading kehilangan seluruh pembayaran yang telah diterima dan tidak wajib mencari pengganti. Konsekuensi ini merupakan bagian dari butir 38.
43. **Dikonfirmasi owner (30 Desember 2026)** - Data awal venue Wisma Kodel September dan Menara Duta menggunakan alamat pada bagian 13.1a. Kota Wisma Kodel September adalah Jakarta Selatan. Kota Menara Duta adalah Jakarta Selatan.
44. **Dikonfirmasi owner (1 Januari 2027)** - Tipe tenant (company atau individual) merupakan atribut tenant master dan disimpan di tabel tenants. Tipe ditetapkan saat tenant pertama kali dibuat berdasarkan email (butir 32). Pendaftaran ulang dengan email yang sama tidak mengubah tipe tenant yang sudah tersimpan. Registrasi tidak lagi menyimpan tipe tenant sendiri.
45. **Dikonfirmasi owner (2 Januari 2027)** - Nominal kesepakatan (total biaya, skema pembayaran, dan nominal DP) hanya dapat diubah oleh admin yang berwenang, yaitu super admin atau basic admin dengan permission registration.update. Tenant dan klien publik tidak dapat mengubahnya. Setelah ada satu pembayaran berstatus verified untuk registrasi tersebut, nominal dan skema terkunci, dan database menolak perubahan (lihat 8.4 butir 16 dan BR-PAY-07).
46. **Dikonfirmasi owner (2 Januari 2027)** - Satu pembayaran terverifikasi, baik DP maupun pembayaran parsial, mengonfirmasi registrasi (status confirmed). Konfirmasi ini tidak menghapus kewajiban pelunasan. Tagihan wajib lunas penuh sebelum H-7 sesuai butir 29. Jika belum lunas pada H-7, registrasi dibatalkan otomatis.
47. **Dikonfirmasi owner (2 Januari 2027)** - Pengganti bagi tenant yang membatalkan pada jendela 1 sampai 6 hari sebelum loading dikonfirmasi klien kepada admin melalui WhatsApp. Admin kemudian mencatat pengganti di dashboard, dan sistem menghubungkan registrasi pengganti dengan registrasi yang dibatalkan. Satu registrasi yang dibatalkan hanya memiliki satu pengganti, dan satu registrasi hanya dapat menjadi pengganti untuk satu registrasi yang dibatalkan. Rekomendasi analis, menunggu konfirmasi owner: pengganti harus mendaftar pada event yang sama dan berstatus aktif.
48. **Dikonfirmasi owner (2 Januari 2027)** - Jika MGS membatalkan event, seluruh pembayaran yang telah diterima dikembalikan, dan admin mencatat pengembalian dana pada hari pembatalan tersebut. Ketepatan tanggal ini saat ini dijaga oleh prosedur admin, karena sistem belum menyimpan tanggal pembatalan event (lihat butir 50).
49. **Dikonfirmasi owner (2 Januari 2027)** - Aktivitas login dan logout admin dicatat dari sisi server aplikasi (Edge Function) ke activity_logs, dengan actor_id dari sesi yang telah diverifikasi. Klien tidak dapat menulis atau mengubah catatan tersebut, karena fungsi pencatat hanya dapat dieksekusi oleh service_role. Sumber internal auth.audit_log_entries tidak digunakan sebagai sumber audit utama karena tabel tersebut belum terverifikasi dan retensinya belum dipastikan. Rekomendasi analis, menunggu konfirmasi owner: percobaan login yang gagal dicatat apabila dapat ditangkap oleh server aplikasi. Kegagalan yang terjadi di luar aplikasi tidak tercatat, dan batasan ini harus dicantumkan di dokumen keamanan.
50. **Terbuka** - Pencatatan tanggal pembatalan event sebagai kolom sistem (events.cancelled_at), atau cukup melalui prosedur admin seperti pada butir 48. Keputusan ini belum boleh diimplementasikan sebagai aturan permanen.
51. **Terbuka** - Batas jumlah percobaan login gagal sebelum akun dikunci sementara, dan mekanisme pemberitahuan kepada admin. Belum ditetapkan oleh owner.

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
1.2.2| 24 December 2026| Penetapan Node.js 18.20.8 dikonfirmasi owner dengan alasan macOS Catalina 10.15.7 pada saat itu; pengunci versi dependency; pembatasan npm; dan butir 28 untuk pengujian E2E
1.2.3| 24 December 2026| Hasil uji Playwright di macOS Catalina: chromium-headless-shell ditolak pada mac10.15; pembaruan butir 28
1.2.4| 24 December 2026| Konfirmasi owner untuk identitas perusahaan, venue, pendaftaran tenant, alur pembayaran WhatsApp/manual, status, duplikasi email, upload bukti oleh admin, batas file, WIB, kategori enum, dan arah visual; decision log diperbarui
1.2.5| 24 December 2026| Klarifikasi kebijakan pembayaran manual transfer/cash, pembatalan otomatis pendaftaran belum lunas tujuh hari sebelum loading, refund/pengganti berdasarkan waktu pembatalan tenant, refund penuh apabila MG’S membatalkan, dan risiko human error verifikasi admin
1.2.6| 24 December 2026| Konfirmasi tarif dinegosiasikan per tenant melalui WhatsApp dan nominal kesepakatan dicatat admin pada pendaftaran; kebijakan DP/termin tetap terbuka
1.2.7| 24 December 2026| Konfirmasi pilihan skema pembayaran per tenant: DP lalu pelunasan atau lunas sekaligus; nominal DP dan tenggat pembayaran masih menunggu konfirmasi
1.2.8| 24 December 2026| Konfirmasi nominal DP dinegosiasikan per tenant bersama total biaya; tenggat pembayaran dan presisi nominal masih terbuka
1.2.9| 25 December 2026| Keputusan owner: alamat event (22), pemberi admin.manage dan permission.manage (23), Super Admin ALL ACCESS dan pengelolaan konten web (7.1, 7.3), formulir tanpa unggahan tenant dan bukti produk via WhatsApp (26), Node.js 18.20.8 (27), E2E di CI (28), timestamptz dan tampilan WIB (20), stand terkunci saat pembayaran terverifikasi dengan penahanan menunggu verifikasi (13); bootstrap Super Admin (24) via migration SQL dengan role diset manual, penahanan stand sampai H-7, nomor stand unik per gedung dan dapat dipakai ulang per event (13), tenggat pembayaran H-7 (10), definisi loading (11), reopen closed ke published (15), anti-spam Turnstile dan rate limit (18), desimal NUMERIC(14,2) (10), pengganti via WA (11), formulir tetap tanpa NIK/NPWP/unggahan dengan NPWP Robert untuk perusahaan (12, 26), reopen via event.update (15)
1.3.0| 29 December 2026| Keputusan owner atas pertanyaan terbuka (bagian 19 butir 29 sampai 38): pelunasan penuh untuk pembatalan H-7 (29), email unik literal termasuk batal (30), hanya Super Admin memberi permission (31), tenant master dipakai ulang per email (32), kedua daftar venue valid (33), transisi registrasi disetujui (34), enam permission usulan disetujui (35), loading boleh sama dengan tanggal mulai (36), format kode registrasi 10 karakter (37), jendela pembatalan tenant tepat H-7 belum ditetapkan (38), jadwal auto-cancel 00:00 WIB (39), registrasi tanpa nilai tagihan dilewati dan dicatat (40), upload bukti oleh admin aktif (41)
1.3.1| 30 December 2026| Penutupan butir 38 (jendela pembatalan H-7 tenant, BR-TEN-CAN-02 diperbarui); butir 42 (konsekuensi pembatalan H-7 untuk tenant lunas); butir 43 dan bagian 13.1a (alamat Gedung Lina final, Wisma Kodel September, dan Menara Duta); butir 33 diperbarui
1.3.2| 1 January 2027| Tipe tenant pindah dari event_registrations ke tenants (8.2 butir 6 dan 7; bagian 19 butir 44)
1.3.3| 2 January 2027| Butir 45 sampai 49 (kunci nominal, DP mengonfirmasi dengan kewajiban pelunasan, pengganti via WA, refund pada hari pembatalan MGS, audit login jalur server); butir 50 dan 51 terbuka; 7.3 butir 12; 8.2 entitas 7; 8.4 butir 16 sampai 18; 8.6; 12.3 BR-PAY-07 dan BR-PAY-08; 12.4 BR-TEN-CAN-06 dan BR-TEN-CAN-07; 15.2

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
