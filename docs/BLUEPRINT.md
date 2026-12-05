# Blueprint Analisis — Aplikasi Majelis Ta'lim Raudhatul Jannah

> Dokumen analisis pra-implementasi (10 output wajib sesuai Master Prompt).
> Status: **MENUNGGU VALIDASI** sebelum coding dimulai.

---

## 0. Kondisi Eksisting (Baseline Audit)

Project Flutter sudah berjalan dengan:

| Aspek | Kondisi Saat Ini | Catatan |
|---|---|---|
| Arsitektur | Flat (`lib/screens`, 25 file) | Perlu migrasi ke feature-first Clean Architecture |
| State | `flutter_riverpod` 2.6 | Sudah sesuai mandat |
| Routing | `go_router` 14.6 (flat, 24 route) | Perlu reorganisasi per-feature |
| Theme | Emerald `#0F766E`, Gold `#D4AF37`, Poppins / Plus Jakarta Sans / Amiri, radius 20 | **Terkunci — tidak boleh diubah** |
| Data | Semua screen masih mock/hardcode | Belum ada backend |
| Backend | Tidak ada | Appwrite + FCM + Cloudinary + Firebase = baru |

**Keputusan desain:** file desain final berupa logo (hijau–emas) di root project; token design system di `lib/theme/app_theme.dart` dipakai sebagai sumber kebenaran (warna, font, ukuran, spacing, radius tidak diubah).

---

## 1. Analisis Kebutuhan Sistem

### 1.1 Aktor & Kebutuhan

| Aktor | Kebutuhan Utama |
|---|---|
| **Jamaah / Masyarakat** (tanpa login juga bisa lihat konten publik) | Profil majelis, struktur, agenda, pengumuman, galeri, laporan kas, program donasi, notifikasi |
| **Pengurus** | Semua hak Jamaah + CRUD konten (agenda, pengumuman, galeri, struktur, kas, donasi) |
| **Ketua** | Semua hak Pengurus + verifikasi kas & donasi, laporan lengkap, statistik |
| **Super Admin** | Akses penuh + manajemen user & role |

### 1.2 Kebutuhan Fungsional (FR)

- FR-01 Registrasi terbuka + persetujuan keanggotaan (screen `pending` sudah ada → alur approval dipertahankan).
- FR-02 Autentikasi session Appwrite (email/password), sesi aman di secure storage.
- FR-03 RBAC 4 level (Jamaah / Pengurus / Ketua / Super Admin) + kapabilitas modul (Bendahara, Sekretaris).
- FR-04 CRUD 8 modul konten sesuai spesifikasi koleksi.
- FR-05 Saldo kas otomatis (pemasukan − pengeluaran, hanya transaksi terverifikasi yang dihitung publik).
- FR-06 Progress donasi + persentase otomatis + riwayat per program.
- FR-07 Push notification FCM (pengumuman baru, agenda terdekat, donasi baru).
- FR-08 Inbox notifikasi in-app (koleksi `notifications`).
- FR-09 Upload media ke Cloudinary dengan optimasi otomatis.
- FR-10 Share agenda (deep link + share sheet).
- FR-11 Reminder agenda (scheduled Appwrite Function).
- FR-12 Monitoring: Crashlytics + Analytics.

### 1.3 Kebutuhan Non-Fungsional (NFR)

- NFR-01 Ramah lansia: body text minimal 16sp (sudah di theme), kontras AA.
- NFR-02 Responsive: layout menyesuaikan phone/tablet (MediaQuery + breakpoint sederhana).
- NFR-03 Keamanan: RBAC server-side (Appwrite permissions), validasi input, validasi upload, error handling terpusat.
- NFR-04 Performa: paginasi list (Appwrite cursor pagination), `cached_network_image`, transformasi Cloudinary `f_auto,q_auto`.
- NFR-05 Offline-graceful: cache ringan via SharedPreferences, error state yang jelas saat offline.

### 1.4 Pemetaan Role Lama → Baru (Keputusan Penting)

Aplikasi eksisting punya 6 role; Master Prompt menetapkan 4. Diputuskan:

| Role Master Prompt | Implementasi |
|---|---|
| Jamaah | role = `jamaah` |
| Pengurus | role = `pengurus` (+ flag `bendahara` → hak kelola kas/donasi, flag `sekretaris` → hak kelola pengumuman/agenda) |
| Ketua | role = `ketua` |
| Super Admin | role = `super_admin` |

Kapabilitas modul diturunkan dari kombinasi role + flag (disimpan di koleksi `user_profiles`), sehingga screen eksisting (Ketua, Kas Donasi, dll.) tetap terpakai tanpa duplikasi role.

---

## 2. ERD Database Appwrite

```
┌──────────────────┐        ┌──────────────────────┐
│  (Appwrite Auth  │ 1    1 │   user_profiles      │
│   account/users) │────────│ PK: $id (=userId)    │
└──────────────────┘        │ name, role, flags    │
        │                   │ fcm_token, status    │
        │ 1                 └──────────────────────┘
        │ created_by            │ 1
        │                       │
        │ N                     │ N
┌───────▼────────────┐   ┌──────▼──────────────┐
│ majelis_profile    │   │ notifications       │
│ organization_      │   │ (user_id → profile) │
│   structure        │   │ type + reference_id │
│ events             │   │  → polymorphic ref  │
│ announcements      │   └─────────────────────┘
│ galleries          │
│ cash_transactions  │   ┌─────────────────────┐
│ donation_programs  │   │ donation_programs   │
└────────────────────┘ 1 │ (collected_amount   │
                       N │  denormalized)      │
┌────────────────────┐───└─────────────────────┘
│ donations          │
│ (riwayat donasi    │
│  per program)      │
└────────────────────┘
```

Relasi:
- `user_profiles.$id` = Appwrite `account.$id` (1:1 dengan Auth).
- Semua koleksi konten punya `created_by → user_profiles.$id` (wajib per spesifikasi).
- `donations.program_id → donation_programs.$id` (1:N); `donation_programs.collected_amount` di-denormalisasi dan dihitung server-side (Appwrite Function) agar tahan race condition.
- `notifications.type` + `reference_id` = referensi polimorfik (announcement / event / program / transaction).
- `event_registrations.event_id → events.$id` dan `event_registrations.user_id → Appwrite account` (N:M pendaftaran kehadiran kegiatan).

---

## 3. Struktur Collection Appwrite

> Konvensi: semua koleksi punya `$createdAt`, `$updatedAt` (bawaan Appwrite) + atribut eksplisit `created_at`, `updated_at` (datetime) dan `created_by` (string 64) sesuai mandat.

### 3.1 `majelis_profile` (1 dokumen, permission: read any)
| Atribut | Tipe | Wajib |
|---|---|---|
| title | string 256 | ✓ |
| description | string 10000 | ✓ |
| address | string 500 | ✓ |
| phone | string 32 | ✓ |
| map_link | string 1000 (URL) | ✓ |
| image_url | string 1000 (URL) | — |
| created_at / updated_at | datetime | ✓ |
| created_by | string 64 | ✓ |

### 3.2 `organization_structure`
name 256 • position 128 • photo_url 1000 • period 32 (mis. "2024–2028") • sorting_order integer • created_at • updated_at • created_by.
Index: `sorting_order` (ASC) untuk urutan tampil.

### 3.3 `events`
title 256 • description 10000 • category enum {kajian, rapat, bakti_sosial, santunan, qurban, lainnya} • banner_url 1000 • location 256 • start_date datetime • end_date datetime • status enum {draft, published, selesai, dibatalkan} • created_at • updated_at • created_by.
Index: `start_date ASC`, `status`, `category`.

### 3.4 `announcements`
title 256 • content 10000 • attachment_url 1000 • publish_date datetime • created_at • updated_at • created_by.
Index: `publish_date DESC`.

### 3.5 `cash_transactions`
transaction_type enum {pemasukan, pengeluaran} • description 500 • amount float (rupiah, >=0) • transaction_date datetime • created_by string 64 • verification_status enum {pending, verified, rejected} • verified_by string 64 (opsional) • verified_at datetime • created_at • updated_at.
Index: `transaction_date DESC`, `verification_status`, composite `(verification_status, transaction_date)`.

### 3.6 `donation_programs`
title 256 • description 10000 • banner_url 1000 • target_amount float • collected_amount float (denormalisasi, server-side) • account_number 32 • account_name 128 • status enum {aktif, selesai, ditutup, draft} • start_date • end_date • created_at • updated_at • created_by.
Index: `status`, `start_date DESC`.

### 3.7 `donations` (pendukung FR riwayat donasi)
program_id string 64 • donor_name 128 • amount float • donation_date datetime • status enum {menunggu, terverifikasi} • note 500 • created_by • created_at • updated_at.
Index: `program_id`, `donation_date DESC`.

### 3.8 `galleries`
title 256 • image_url 1000 • category enum {kajian, santunan, qurban, ramadhan, lainnya} • uploaded_by string 64 • created_at • updated_at • created_by.
Index: `category`, `created_at DESC`.

### 3.9 `notifications`
user_id string 64 • title 256 • message 1000 • type enum {pengumuman, agenda, donasi, kas, sistem} • reference_id string 64 • is_read boolean (default false) • created_at • updated_at • created_by.
Index: `(user_id, created_at DESC)`, `(user_id, is_read)`.

### 3.10 `user_profiles`
user_id string 64 (unik) • name 128 • role enum {jamaah, pengurus, ketua, super_admin} • is_bendahara boolean • is_sekretaris boolean • status enum {pending, aktif, nonaktif} • fcm_token 512 • created_at • updated_at • created_by.
Index: `user_id` (unique), `status`.

### 3.11 `event_registrations` (koleksi tambahan — pendaftaran kehadiran kegiatan)
event_id string 64 • user_id string 64 • user_name string 128 • created_at • updated_at • created_by.
Index: composite unique `(event_id, user_id)`, `event_id`, `user_id`.
Permission: dibuat client dengan permission per-dokumen (pola sama dengan `donations`): R/U/D `user:<id>`; R team pembuat bila pembuat ikut team (jamaah tanpa team → hanya pemilik). Duplikasi dicegah di client (cek dulu sebelum create).

---

## 4. Security Permission Matrix

Legend: **C**reate / **R**ead / **U**pdate / **D**elete. Appwrite permission ditetapkan di level koleksi + dokumen (role via Teams).

| Koleksi | Jamaah | Pengurus | Ketua | Super Admin | Anonim |
|---|---|---|---|---|---|
| majelis_profile | R | R, U | R, U | CRUD | R |
| organization_structure | R | CRUD | R, D | CRUD | R |
| events | R (status=published) | C, R, U | R, D | CRUD | R (published) |
| announcements | R | C, R, U | R, D | CRUD | R |
| cash_transactions | R (verified only) | C, R, U (pending miliknya) | C, R, U, D + verifikasi | CRUD | — |
| donation_programs | R | C, R, U | R, D, verifikasi | CRUD | R |
| donations | C (input donasi sendiri), R (miliknya) | C, R, U | R semua + verifikasi | CRUD | — |
| galleries | R | C, R, U, D | R, D | CRUD | R |
| notifications | R miliknya, update is_read | R miliknya | R miliknya | R semua | — |
| user_profiles | R diri sendiri, U data diri | R daftar (untuk struktur internal) | R semua | CRUD + ubah role | — |
| event_registrations | C (miliknya), D (miliknya), R (miliknya) | R | R | CRUD | — |

Aturan penguat:
1. **Verifikasi kas/donasi hanya Ketua** → di-enforce di Appwrite Function (client tidak pernah update `verification_status`/`collected_amount` langsung; permission update field sensitif ditutup, fungsi memakai API key server).
2. **Registrasi terbuka** → akun dibuat dengan `user_profiles.status = pending`; login tetap bisa, tapi role efektif = jamaah-pending (screen `Pending` yang sudah ada).
3. **Role tidak pernah ditentukan client** → hanya Super Admin (via fungsi server dengan API key) yang boleh mengubah `role`.
4. Semua list pakai query server-side + permission `users` scope; jamaah tidak pernah menerima dokumen `pending`/`draft` (Appwrite permission per dokumen atau filter status).
5. Validasi input di client **dan** di Appwrite Function (panjang, enum, amount >= 0).

---

## 5. Arsitektur Flutter

Clean Architecture feature-first, 3 layer per feature:

```
┌──────────────────────────────────────────────────────────┐
│ PRESENTATION      pages/  widgets/  providers/ (Riverpod)│
│        │ watch state, dispatch intent                    │
├────────▼─────────────────────────────────────────────────┤
│ DOMAIN           entities/  repositories/ (abstract)     │
│                  usecases/                                │
│        │ pure Dart, tanpa dependensi Flutter/Appwrite    │
├────────▼─────────────────────────────────────────────────┤
│ DATA             repositories/ (impl)                    │
│                  data_sources/ (remote: Appwrite,        │
│                   local: SharedPreferences/SecureStorage)│
│                  models/ (DTO + mapper ↔ entity)         │
└──────────────────────────────────────────────────────────┘
          ▲
SERVICES (cross-cutting): appwrite_service, fcm_service,
cloudinary_service, local_storage_service, analytics_service
CORE: theme (existing app_theme.dart), router, constants,
error/failure, utils, validators
SHARED: widget umum (card, empty state, loading, button)
```

Aturan dependensi: `presentation → domain → data`; `domain` tidak mengimpor `data`/`services` (dependency inversion via abstract repository).

State management: Riverpod `Notifier`/`AsyncNotifier` per fitur; `go_router` redirect berbasis `authProvider` (status login + role + status approval).

---

## 6. Struktur Folder Flutter

```
lib/
├── main.dart                      # bootstrap: Firebase, session restore, ProviderScope
├── core/
│   ├── theme/app_theme.dart       # EKSISTING — dipindah tanpa mengubah token
│   ├── router/app_router.dart     # dari main.dart, reorganisasi per-feature
│   ├── constants/  (api, enums, asset)
│   ├── error/      (failure.dart, exception.dart)
│   └── utils/      (validators, formatters, date)
├── shared/
│   └── widgets/   (section_header, empty_state, error_view,
│                    majelis_logo_widget, bottom_nav — eksisting)
├── services/
│   ├── appwrite_service.dart      # init Client, session
│   ├── fcm_service.dart           # token, topic, foreground handler
│   ├── cloudinary_service.dart    # upload + URL transformasi
│   └── local_storage_service.dart # SharedPreferences + SecureStorage
├── features/
│   ├── auth/          (pages, providers, domain, data)
│   ├── beranda/
│   ├── profil_majelis/
│   ├── struktur/
│   ├── agenda/
│   ├── pengumuman/
│   ├── kas_infak/
│   ├── donasi/
│   ├── galeri/
│   └── notifikasi/
└── (contoh isi satu feature:)
    features/agenda/
    ├── pages/agenda_page.dart, agenda_detail_page.dart, agenda_form_page.dart
    ├── widgets/…
    ├── providers/agenda_providers.dart
    ├── domain/
    │   ├── entities/event_entity.dart
    │   ├── repositories/event_repository.dart   (abstract)
    │   └── usecases/… 
    └── data/
        ├── models/event_model.dart
        ├── data_sources/event_remote_data_source.dart
        └── repositories/event_repository_impl.dart
```

25 screen eksisting dipetakan: tiap file `lib/screens/*.dart` menjadi `pages/*.dart` di feature terkait, lalu dipecah presentation/logic. Screen `ustadz`, `jamaah`, `inventaris`, `laporan` dipertahankan (di luar 9 modul Master Prompt) sebagai fitur internal Pengurus. Screen `absensi` dihapus (placeholder tanpa sumber data; kehadiran dicakup oleh pendaftaran `event_registrations`).

---

## 7. Flow Notifikasi FCM

```
A) Registrasi token
App start → FcmService.getToken() → simpan ke user_profiles.fcm_token
→ subscribe topic:
   "all" (semua user), "role_pengurus", "role_ketua"
Uninstall/logout → unsubscribe + hapus token.

B) Pengumuman baru (event-driven)
Pengurus create dokumen `announcements`
→ Appwrite Database Event (databases.*.collections.announcements.documents.*.create)
→ Appwrite Function "push-announcement" (API key server)
   ├─ tulis dokumen ke `notifications` (inbox in-app)
   └─ POST ke FCM HTTP v1 (service account) topic "all"
      payload: title, body, data {type: "pengumuman", reference_id}

C) Reminder agenda (scheduled)
Appwrite Function "agenda-reminder" (CRON harian, 06:00 WIB)
→ query events start_date = besok & status = published
→ push topic "all" + tulis notifications.

D) Donasi/kas baru
Donasi terverifikasi (function verifikasi Ketua) → push ke topic "role_pengurus"
+ notifications.

E) Sisi client
- foreground: tampilkan in-app banner (flutter_local_notifications), update inbox badge
- background/terminated: system tray → tap → go_router deep link:
  /pengumuman/:id, /agenda/:id, /donasi/:id, /kas
```

Keputusan: push dikirim dari **Appwrite Function** (bukan dari client) karena membutuhkan kredensial service account; topic-based (bukan per-token) agar murah dan sederhana.

---

## 8. Flow Upload Cloudinary

```
Pilih gambar (image_picker, maks 5 MB, jpeg/png/webp)
→ validasi client (ekstensi + ukuran +AspectRatio opsional)
→ upload UNSIGNED ke Cloudinary:
    cloud_name + upload_preset "majelis_unsigned"
    folder: majelis/{modul}/  (banner, struktur, galeri, profil)
    resource_type: image
→ Cloudinary auto-compress & auto-resize (preset: q_auto, f_auto, width maks 1600)
→ respons secure_url (https) + public_id
→ simpan secure_url ke atribut Appwrite (banner_url / photo_url / image_url)
→ tampilan pakai URL transformasi derived:
    .../upload/f_auto,q_auto,w_800/{public_id}.jpg   (thumbnail list)
    .../upload/f_auto,q_auto/{public_id}             (detail)
```

Mitigasi keamanan upload unsigned: preset dikunci (folder tetap, format di-whitelist, ukuran maks, `use_filename=false`), tanpa eager abuse karena URL bersifat immutable. Jika kebutuhan naik (hapus/rename media), berpindah ke **signed upload via Appwrite Function** (signature server-side) — signature API secret tidak pernah menyentuh client.

---

## 9. Rencana Sprint Implementasi

| Sprint | Isi | Deliverable / Exit Criteria |
|---|---|---|
| **S0 — Fondasi** (1 mgg) | Tambah dependency (appwrite, firebase_core, firebase_messaging, firebase_crashlytics, firebase_analytics, cloudinary, flutter_secure_storage, shared_preferences, cached_network_image, image_picker, intl, fl_chart); setup project Firebase + Appwrite (project, Teams, API key); refactor folder ke core/shared/features tanpa mengubah perilaku UI; `flutter analyze` + test hijau | Skeleton clean arch berjalan, UI eksisting identik |
| **S1 — Auth & RBAC** (1 mgg) | Koleksi `user_profiles`; auth feature (login, register, pending, session restore secure storage); router redirect per role; guard navigasi | Login nyata ke Appwrite; role menu benar; pending flow jalan |
| **S2 — Beranda, Profil, Struktur** (1 mgg) | koleksi majelis_profile, organization_structure; repository + usecase + provider; halaman read-only jalan dengan data nyata | Beranda menampilkan data Appwrite |
| **S3 — Agenda & Pengumuman** (1–2 mgg) | CRUD Pengurus; detail + share; FCM flow B & C (function push-announcement + agenda-reminder); inbox notifications | Push diterima di device; CRUD berfungsi |
| **S4 — Kas Infak & Donasi** (1–2 mgg) | cash_transactions + donation_programs + donations; saldo otomatis (function); laporan bulanan; verifikasi Ketua (function); progress bar donasi | Saldo & verifikasi benar; progress % akurat |
| **S5 — Galeri & Notifikasi Center** (1 mgg) | Cloudinary upload (S8 flow); galeri kategori + paginasi; layar notifikasi (is_read, badge) | Upload media nyata; inbox lengkap |
| **S6 — Ketua & Super Admin, Hardening** (1 mgg) | Statistik aplikasi (Analytics), manajemen user/role, audit permission matrix, error handling terpusat, QA (unit + widget test usecase & provider), rilis internal | Semua FR terverifikasi; siap UAT |

Total ± 6–7 minggu. Setiap sprint ditutup dengan `flutter analyze` + `flutter test` + build APK debug.

---

## 10. Risiko dan Mitigasi

| # | Risiko | Dampak | Likelihood | Mitigasi |
|---|---|---|---|---|
| 1 | Race condition saldo/collected_amount saat input paralel | Angka kas salah | Sedang | Hitung denormalisasi via Appwrite Function (server, atomic per request); sumber kebenaran = agregasi transaksi, denormalisasi hanya cache |
| 2 | Push FCM gagal (kredensial/kuota) | Jamaah tak dapat info penting | Sedang | Inbox in-app selalu ada (notifications collection); push = nice-to-have; retry + log di Function |
| 3 | Abuse upload unsigned Cloudinary | Biaya storage | Rendah–Sedang | Preset terkunci (folder/format/ukuran); upload hanya dari screen Pengurus; rotasi preset bila terekspos |
| 4 | Eskalasi role dari client | Akses ilegal | Rendah | Role hanya bisa diubah Appwrite Function (API key server); permission koleksi server-side; audit matrix di S6 |
| 5 | Migrasi 25 screen memicu regresi UI | Desain berubah | Sedang | Prinsip "pindah dulu, pecah kemudian" (S0): refactor struktur tanpa mengubah widget; bandingkan screenshot sebelum/sesudah |
| 6 | Konflik google_fonts vs font lokal | Font berubah tak sengaja | Rendah | Font sudah bundel lokal (assets/fonts) — pertahankan bundel, nonaktifkan fetch runtime `google_fonts` |
| 7 | Appwrite free tier limit (bandwidth/function exec) | Layanan terhenti | Sedang | Paginasi + caching, transformasi Cloudinary mengurangi bandwidth Appwrite; monitoring kuota tiap sprint |
| 8 | Data dummy eksisting tercampur data nyata | Kebingungan user | Tinggi | Feature flag/paginasi: tiap fitur dialihkan mock→real hanya setelah repo implement selesai |
| 9 | Jam & timezone agenda (WIB vs device) | Agenda tampil salah waktu | Sedang | Simpan UTC di Appwrite, format `intl` locale `id_ID`, unit test konversi |
| 10 | Token FCM kedaluwarsa/berubah | Push tidak sampai | Tinggi | Refresh token on token stream; simpan terakhir; Function menangani error token lama |

---

## Keputusan Terbuka (perlu konfirmasi sebelum S0)

1. **Desain final** — hanya logo yang tersedia; token `app_theme.dart` dipakai sebagai design source of truth. Jika ada mockup tambahan, mohon dilampirkan sebelum Sprint 2.
2. **Sub-role Bendahara/Sekretaris** — dipertahankan sebagai flag di `user_profiles` (dipakai screen eksisting). Konfirmasi bila ingin disederhanakan ke 4 role murni.
3. **Konten publik tanpa login** — diasumsikan jamaah/masyarakat dapat melihat konten tanpa akun (read-only). Konfirmasi bila semua modul harus di belakang login.
4. **Koleksi tambahan** di luar Master Prompt: `donations` (riwayat per program), `user_profiles` (RBAC + token), `event_registrations` (pendaftaran kehadiran kegiatan). Konfirmasi bila tidak diinginkan.
