# Arabic Tour - Detailed Implementation Plan

**Aplikasi Panduan Wisata Ramah Muslim untuk Wisatawan Arab di Indonesia (MVP - High Priority)**

| Versi | Pengarang | Tanggal | Keterangan |
| ----- | --------- | ------- | ---------- |
| 1.0 | Tim Arabic Tour | 2026-10-05 | Blueprint end-to-end MVP berbasis SRS (High Priority), 3 developer paralel |

---

## 1. Tujuan Dokumen

Dokumen ini menjadi blueprint teknis end-to-end untuk mengubah hasil SRS dan desain database MVP Arabic Tour menjadi aplikasi yang dapat dikerjakan bertahap oleh 3 developer secara paralel.

Dokumen sengaja mengikuti pola **Phase -> Stage -> Business Logic -> Edge Cases -> Definition of Done** agar dapat dipakai sebagai tracker implementasi dan dasar PR.

### Referensi

- SRS Arabic Tour (fitur High Priority: FR-1, FR-2, FR-3, FR-4, FR-6, FR-10).
- Desain database MVP: 8 tabel + `auth.users` bawaan Supabase.
- Supabase (PostgreSQL, Auth, Storage) sebagai backend-as-a-service.
- `detail_implementation_plan.md` SalsabilaEduTrack sebagai referensi struktur dokumen, branching discipline, checklist, dan pola implementasi bertahap.

### Scope MVP

**Masuk scope (High Priority):**

| FR | Fitur | Owner |
| -- | ----- | ----- |
| FR-1 | User Registration / Login (Email, Google, Apple ID, Guest Mode), Profile | Dev 1 |
| FR-2 | Home Dashboard | Dev 1 |
| FR-3 | Tourist Attractions | Dev 2 |
| FR-4 | Halal Restaurant Finder | Dev 2 |
| FR-6 | Prayer & Mosque | Dev 3 |
| FR-10 | Emergency Assistance | Dev 3 |

**Ditunda / di luar scope MVP:**

```text
AI Assistant (ditunda sesuai keputusan tim)
hotels, guides, guide languages, guide availability, guide chat
bookings, favorites, reviews, shopping places
AI conversations, AI messages
```

> Catatan: fitur-fitur di atas berprioritas Medium di SRS (kecuali AI Assistant yang High tetapi sengaja ditunda). Jangan membuat tabel/route untuk fitur ini sebelum MVP selesai.

---

## 2. Fixed Architecture

```text
              +-----------------------------+
              |   Arabic Tour Client App    |
              |   (Mobile, multi-language)  |
              |                             |
              |  Auth UI / Guest Mode       |
              |  Home Dashboard             |
              |  Destinations / Restaurants |
              |  Prayer / Mosque / Qibla    |
              |  Emergency                  |
              |  i18n: ar (RTL) / en / id   |
              |  Device: GPS, Compass       |
              +--------------+--------------+
                             |
                             | HTTPS (Supabase client SDK / REST / RPC)
                             v
              +-----------------------------+
              |          SUPABASE           |
              |                             |
              |  Auth (Email/Google/Apple)  |
              |  PostgreSQL + PostGIS       |
              |  Row Level Security (RLS)   |
              |  Storage (media)            |
              |  DB Functions / RPC         |
              +-----------------------------+
                             ^
                             | (opsional, di luar client)
              +-----------------------------+
              |  Prayer Time API (eksternal)|
              |  -> sync ke prayer_schedules|
              +-----------------------------+
```

### Prinsip

- Satu client app + satu project Supabase. Tidak ada backend custom terpisah di MVP.
- Supabase Auth menangani identitas; tabel `profiles` menyimpan data tambahan user (relasi 1:1 ke `auth.users`).
- Authorization ditegakkan di database lewat **Row Level Security (RLS)**, bukan hanya di client.
- Home Dashboard **tidak punya tabel sendiri**: datanya diambil dari `destinations`, `restaurants`, `prayer_schedules`, dan `emergency_contacts`.
- Qibla compass dihitung di aplikasi berdasarkan lokasi/device; database hanya menyimpan koordinat dan (opsional) `qibla_direction_deg` pada `mosques`.
- Konten multi-bahasa memakai kolom per bahasa (`name_ar`, `name_en`, `name_id`, dst.); **Arab adalah bahasa utama** (`name_ar` NOT NULL).
- File media (foto/video/menu) disimpan di Supabase Storage; database hanya menyimpan path/URL.

---

## 3. Repository Structure

Struktur root menyesuaikan framework client yang dipilih tim (lihat **Open Decisions**). Struktur berikut adalah target internal yang direkomendasikan, framework-agnostic.

```text
arabic-tour/
├── app/                         # client app (struktur sesuai framework terpilih)
│   ├── core/
│   │   ├── config/              # env, supabase client init
│   │   ├── i18n/                # ar.json (RTL), en.json, id.json
│   │   ├── theme/
│   │   └── utils/               # distance, formatter, locale helper
│   ├── features/
│   │   ├── auth/                # Dev 1
│   │   ├── home/                # Dev 1
│   │   ├── destinations/        # Dev 2
│   │   ├── restaurants/         # Dev 2
│   │   ├── prayer/              # Dev 3
│   │   ├── mosques/             # Dev 3
│   │   └── emergency/           # Dev 3
│   └── shared/                  # widget/komponen bersama
├── supabase/
│   ├── migrations/              # SQL versioned schema
│   ├── seed/                    # data awal (destinasi, restoran, masjid, kontak darurat)
│   ├── policies/                # RLS (atau digabung di migrations)
│   └── functions/               # edge function (mis. sync jadwal salat), jika dibutuhkan
├── docs/
│   ├── srs/
│   ├── erd/
│   └── detail_implementation_plan.md
├── tests/
│   ├── unit/
│   ├── integration/
│   └── e2e/
├── .env.example
└── README.md
```

Jangan membuat repository terpisah per developer. Satu repository, dipisahkan oleh folder `features/` dan branch per fitur.

---

## 4. Git Strategy - Simplified GitFlow

### 4.1 Branch Rules

```text
main              -> production / release
                     hanya menerima PR dari develop atau hotfix/*

develop           -> integration / staging
                     basis utama seluruh pengerjaan fitur

feat/<feature>    -> fitur baru, dibuat dari develop
fix/<bug>         -> perbaikan bug dari develop
chore/<task>      -> setup, docs, dependency, refactor kecil
hotfix/<issue>    -> incident production, dibuat dari main
```

**Aturan wajib**

- `main` protected. Tidak ada direct push ke `main`.
- `develop` protected. Tidak ada direct push ke `develop` kecuali kebijakan tim secara eksplisit mengizinkan.
- Semua fitur dimulai dari `develop` terbaru.
- Feature PR selalu menuju `develop`.
- Release PR adalah `develop -> main`.
- `hotfix/*` dibuat dari `main`, setelah merge wajib di-back-merge ke `develop`.
- **Perubahan schema database hanya lewat file migration** (jangan ubah schema langsung di dashboard Supabase tanpa migration yang merepresentasikannya).

### 4.2 Workflow Per Fitur

```bash
git checkout develop
git pull origin develop
git checkout -b feat/destinations

# implement
# test
# commit kecil dan terarah

git push -u origin feat/destinations
```

PR:

```text
feat/destinations -> develop
```

Setelah review + test: merge/squash ke `develop`. Setelah release candidate stabil: `develop -> main`.

### Conventional Commit

```text
feat: tambah daftar destinasi wisata
fix: perbaiki filter status halal
chore: tambah migration tabel mosques
refactor: pisahkan service pencarian terdekat
docs: update detail implementation plan
test: tambah test RLS emergency_contacts
```

### 4.3 Branch Catalog

| Stage | Branch | Owner |
| ----- | ------ | ----- |
| Foundation | `chore/project-foundation` | Semua (Dev 1 memimpin) |
| Database foundation | `chore/database-foundation` | Semua (Dev 1 memimpin) |
| Authentication | `feat/authentication` | Dev 1 |
| Profile | `feat/user-profile` | Dev 1 |
| Home dashboard | `feat/home-dashboard` | Dev 1 |
| Destinations | `feat/destinations` | Dev 2 |
| Destination media | `feat/destination-media` | Dev 2 |
| Restaurants | `feat/halal-restaurants` | Dev 2 |
| Restaurant menu | `feat/restaurant-menu` | Dev 2 |
| Prayer schedule | `feat/prayer-schedule` | Dev 3 |
| Mosques | `feat/nearby-mosques` | Dev 3 |
| Emergency | `feat/emergency-assistance` | Dev 3 |
| Localization | `feat/localization-rtl` | Dev 1 |
| Final integration | `chore/release-readiness` | Semua |

---

## 5. Global Engineering Standards

### 5.1 Source-of-Truth Order

Jika terjadi perbedaan antara dokumen:

```text
SRS (Functional Requirement)
        ↓
ERD / desain database MVP
        ↓
Confirmed team architecture
        ↓
Implementation detail
```

Perubahan requirement harus diperbarui pada dokumen sumber terkait sebelum kode dibuat.

### 5.2 Validation

- Validasi dilakukan di dua lapis: client (feedback awal) dan **database** (CHECK constraint, NOT NULL, UNIQUE, FK). Database tetap menjadi keputusan akhir.
- Constraint wajib: `preferred_language IN ('ar','en','id')`, `rating_avg` 0-5, `review_count >= 0`, `ticket_price >= 0`, `price >= 0`, `priority > 0`, `qibla_direction_deg` 0 sampai <360, `media_type IN ('photo','video')`, `UNIQUE(city, schedule_date, timezone)`.
- Nilai enum teks (`destination_type`, `halal_status`, `contact_type`) divalidasi dengan CHECK constraint.

### 5.3 Authorization (RLS)

| Aktor | Hak akses |
| ----- | --------- |
| Guest (anon) | Baca konten publik aktif (`is_active = true`): destinations, media, restaurants, menu, mosques, prayer_schedules, emergency_contacts |
| User login | Hak Guest + baca/ubah **profil sendiri** (`profiles.id = auth.uid()`) |
| Admin/service role | Kelola konten (insert/update/delete) lewat dashboard Supabase atau seed; tidak lewat client |

- Aktifkan RLS pada **semua** tabel.
- Client tidak pernah memakai `service_role` key.
- Emergency contacts harus bisa dibaca tanpa login (kondisi darurat).

### 5.4 Database

- Supabase PostgreSQL adalah data store utama; aktifkan ekstensi **PostGIS** untuk kolom `GEOGRAPHY(POINT,4326)`.
- Gunakan migration SQL sebagai versioned schema.
- Pencarian "terdekat" memakai fungsi/RPC berbasis PostGIS (`ST_DWithin`, `ST_Distance`) dan index GiST pada kolom `location`.
- Trigger `updated_at` pada semua tabel yang punya kolom tersebut.
- Trigger pembuatan baris `profiles` otomatis saat user baru terdaftar di `auth.users`.

### 5.5 Data Privacy

- Data pribadi (nama, telepon, kewarganegaraan, avatar) hanya bisa diakses pemiliknya (RLS).
- Token/secret tidak masuk Git; hanya `anon key` yang boleh ada di client.
- Izin lokasi (GPS) diminta dengan penjelasan jelas dan aplikasi tetap berfungsi bila izin ditolak.
- Guest Mode tidak menyimpan data pribadi.

### 5.6 Localization

- Tiga bahasa: **Arab (`ar`, default, RTL)**, Inggris (`en`), Indonesia (`id`).
- Seluruh layout wajib mendukung RTL.
- Fallback konten: jika `name_en`/`name_id` kosong, tampilkan `name_ar`.
- Format angka, tanggal, dan mata uang (IDR) mengikuti locale.

### 5.7 UI Feedback

Setiap layar data-driven harus memiliki state:

```text
loading -> success
loading -> empty
loading -> error -> retry
submit -> submitting -> success/error
offline -> tampilkan pesan + data cache (jika ada)
```

---

## 6. Phase 0 - Requirement Freeze

### Objective

Menyamakan keputusan bisnis dan teknis sebelum migration dan UI dikerjakan terlalu jauh.

### Checklist

- [ ] Scope MVP dikunci (FR-1, FR-2, FR-3, FR-4, FR-6, FR-10); AI Assistant resmi ditunda.
- [ ] 8 tabel + `auth.users` dikunci.
- [ ] Metode login yang masuk MVP dikunci (Email, Google, Apple ID, Guest Mode).
- [ ] Kebijakan Guest Mode dikunci (apa yang bisa/tidak bisa diakses).
- [ ] Framework client dan state management dikunci.
- [ ] Sumber data konten (destinasi, restoran, masjid, kontak darurat) dikunci.
- [ ] Sumber & metode hitung jadwal salat dikunci.
- [ ] Radius default pencarian terdekat dikunci.
- [ ] Nilai enum `destination_type`, `halal_status`, `contact_type` dikunci.
- [ ] Ownership fitur per developer disepakati (Dev 1 / Dev 2 / Dev 3).

> Jangan menebak bagian yang tercantum pada **Section 15 - Open Decisions** di dalam kode.

---

## 7. Phase 1 - Foundation

### Stage 1.1 - Project and Supabase Setup

**branch:** `chore/project-foundation`

**Tasks**

- Inisialisasi repository, struktur folder, README, `.env.example`.
- Buat project Supabase (development; staging/production bila diperlukan).
- Aktifkan ekstensi PostGIS.
- Konfigurasi Supabase client di client app melalui environment variable.
- Siapkan Supabase CLI untuk menjalankan migration dan seed secara lokal.
- Siapkan i18n dasar (ar/en/id) dan dukungan RTL.
- Siapkan linting, formatting, dan CI sederhana (lint + test).
- Siapkan bucket Supabase Storage untuk media (destinasi, menu, avatar).

**Definition of Done**

- Client app dapat berjalan dan terkoneksi ke Supabase.
- Query sederhana ke Supabase berhasil.
- Migration dapat dijalankan pada database development.
- Secret/environment tidak masuk Git.
- Layout RTL (Arab) dan LTR (en/id) dapat berpindah tanpa crash.

---

## 8. Phase 2 - Database and Core Domain

> Dikerjakan bersama di awal agar 3 developer dapat bekerja paralel. Tiap developer menulis migration untuk tabel miliknya, dengan urutan merge yang diatur agar tidak konflik.

### Stage 2.1 - Authentication Identity

**branch:** `feat/authentication` (bagian database: `chore/database-foundation`)

```text
auth.users (Supabase)
    │
    └── 1 : 1 ── profiles
```

**Tabel `profiles`**

| Attribute | Type | Constraint |
| --------- | ---- | ---------- |
| `id` | UUID | PK, FK -> `auth.users.id` |
| `full_name` | TEXT | NULL |
| `phone` | TEXT | NULL |
| `nationality` | TEXT | NULL |
| `avatar_url` | TEXT | NULL |
| `preferred_language` | TEXT | DEFAULT `'ar'`, CHECK IN (`ar`,`en`,`id`) |
| `is_active` | BOOLEAN | DEFAULT true |
| `created_at` / `updated_at` | TIMESTAMPTZ | DEFAULT now() |

**DoD**

- Trigger membuat `profiles` otomatis saat user baru mendaftar.
- RLS: user hanya dapat membaca/mengubah profil miliknya.
- Constraint bahasa teruji.

### Stage 2.2 - Content Tables

**Relationship**

```text
destinations (1) -> (N) destination_media
restaurants  (1) -> (N) restaurant_menu_items
mosques, prayer_schedules, emergency_contacts : tabel mandiri
```

| Tabel | Owner | Catatan utama |
| ----- | ----- | ------------- |
| `destinations` | Dev 2 | `destination_type` (destination/attraction/culture/nature/other), `location` GEOGRAPHY, `ticket_price`, `opening_hours` JSONB, `rating_avg`, `review_count`, `is_featured`, `is_active` |
| `destination_media` | Dev 2 | `media_type` (photo/video), `storage_path`, `sort_order`, `is_primary` |
| `restaurants` | Dev 2 | `halal_status` (certified/self_claimed/unknown), `halal_certificate`, `price_range`, `location`, `opening_hours` |
| `restaurant_menu_items` | Dev 2 | FK -> restaurants, `price >= 0`, `is_available` |
| `mosques` | Dev 3 | `location`, `qibla_direction_deg`, `women_prayer_area`, `ablution_facility` |
| `prayer_schedules` | Dev 3 | `fajr/sunrise/dhuhr/asr/maghrib/isha` TIME, `UNIQUE(city, schedule_date, timezone)` |
| `emergency_contacts` | Dev 3 | `contact_type` (police/ambulance/fire_department/embassy/hospital/tourist_police/other), `priority > 0` |

**DoD**

- Semua tabel punya PK UUID, FK, CHECK constraint, dan default sesuai desain.
- Index GiST pada setiap kolom `location`; index pada `city`, `is_active`, `is_featured`, `schedule_date`.
- Trigger `updated_at` aktif.
- RLS aktif: publik baca-saja untuk baris `is_active = true`; tulis hanya untuk admin/service role.
- Seed data minimal tersedia (lihat Stage 4.1).

---

## 9. Phase 3 - Feature Implementation

### Stage 3.1 - Authentication and Profile (Dev 1)

**branch:** `feat/authentication`, `feat/user-profile`

**Business Logic**

1. User memilih metode: Email, Google, Apple ID, atau Guest Mode.
2. Registrasi/login diproses oleh Supabase Auth.
3. Profil dibuat otomatis (trigger); user dapat melengkapi nama, telepon, kewarganegaraan, avatar, dan bahasa.
4. Guest Mode masuk tanpa akun dengan akses baca konten publik.
5. Logout mengakhiri session.
6. Bahasa pilihan disimpan di `profiles.preferred_language` (login) atau local storage (guest).

**Edge Cases**

- Email sudah terdaftar / format salah / password lemah.
- Login Google/Apple dibatalkan atau gagal.
- Session kedaluwarsa -> kembali ke layar login atau ke mode guest.
- Guest mencoba mengakses fitur yang mensyaratkan login.
- Upload avatar gagal / ukuran terlalu besar.
- Tidak ada koneksi saat login.

**DoD**

- Register/login Email, Google, Apple, dan Guest Mode lulus.
- Logout teruji.
- Edit profil dan ganti bahasa teruji.
- RLS profil teruji (user A tidak bisa membaca profil user B).

---

### Stage 3.2 - Home Dashboard (Dev 1)

**branch:** `feat/home-dashboard`

Dashboard menampilkan (FR-2):

```text
Popular destinations
Nearby attractions
Halal restaurants
Prayer times
Emergency button
```

**Business Logic**

- Tidak ada tabel `home_dashboard`; data dari tabel milik Dev 2 dan Dev 3.
- Popular destinations: `destinations` dengan `is_featured = true` / `rating_avg` tertinggi.
- Nearby attractions: query PostGIS berdasarkan lokasi device.
- Halal restaurants: restoran terdekat/unggulan dengan `halal_status` tertinggi.
- Prayer times: jadwal salat hari ini untuk kota user.
- Emergency button: pintasan ke layar emergency.
- Setiap blok memuat state loading/empty/error **sendiri** agar satu blok gagal tidak merusak seluruh layar.

**Edge Cases**

- Izin lokasi ditolak -> fallback ke kota default / daftar unggulan.
- Jadwal salat hari ini belum tersedia.
- Salah satu section kosong -> sembunyikan atau tampilkan empty state.
- Koneksi lambat -> skeleton loading.

**DoD**

- Semua blok tampil dengan data nyata dari tabel sumber.
- Navigasi dari dashboard ke tiap fitur berfungsi.
- Dashboard tetap berfungsi dalam Guest Mode.
- Berfungsi pada layout RTL.

> Dependensi: finalisasi integrasi menunggu fitur Dev 2 dan Dev 3 (gunakan mock/seed sementara).

---

### Stage 3.3 - Tourist Attractions (Dev 2)

**branch:** `feat/destinations`, `feat/destination-media`

**Scope (FR-3):** daftar destinasi, detail destinasi, foto, video, deskripsi, harga tiket, jam buka, rating, navigasi.

**Business Logic**

- Daftar destinasi: filter berdasarkan `destination_type`, kota, dan jarak; urut berdasarkan rating/jarak.
- Detail: nama & deskripsi sesuai bahasa aktif (fallback ke Arab), galeri dari `destination_media` (urut `sort_order`, `is_primary` sebagai cover).
- Harga tiket ditampilkan dengan `currency` (default IDR); nilai 0 ditampilkan sebagai gratis.
- Jam buka dibaca dari `opening_hours` (JSONB) dan menampilkan status buka/tutup saat ini.
- Rating: hanya menampilkan `rating_avg` dan `review_count` (fitur review lengkap di luar MVP).
- Navigasi: membuka `navigation_url` atau peta eksternal berdasarkan `location`.

**Edge Cases**

- Nama/deskripsi bahasa terpilih kosong -> fallback ke Arab.
- Destinasi tanpa media / video gagal dimuat.
- `location` NULL -> sembunyikan jarak dan tombol navigasi.
- Format `opening_hours` tidak valid.
- Tidak ada hasil pencarian -> empty state.
- Destinasi `is_active = false` tidak boleh tampil.

**DoD**

- List, filter, dan detail lulus.
- Galeri foto/video berjalan.
- Pencarian terdekat akurat (diuji dengan koordinat sampel).
- State loading/empty/error/retry tersedia.
- Tampil benar pada ar (RTL), en, id.

---

### Stage 3.4 - Halal Restaurant Finder (Dev 2)

**branch:** `feat/halal-restaurants`, `feat/restaurant-menu`

**Scope (FR-4):** daftar restoran, restoran terdekat, filter, status halal, rating, menu, navigasi.

**Business Logic**

- Daftar & terdekat memakai pola query yang sama dengan destinasi (PostGIS).
- Filter: `halal_status`, kota, `price_range`, jarak.
- Badge status halal: `certified` (bersertifikat, tampilkan `halal_certificate`), `self_claimed`, `unknown`. Tampilan harus membedakan ketiganya dengan jelas.
- Menu dari `restaurant_menu_items` (hanya `is_available = true` secara default), harga dengan `currency`.
- Navigasi seperti destinasi.

**Edge Cases**

- Restoran tanpa menu -> tampilkan pesan "menu belum tersedia".
- `halal_status = unknown` -> beri penanda agar wisatawan berhati-hati.
- Gambar menu kosong -> placeholder.
- Harga menu 0 / tidak valid.
- `location` NULL.

**DoD**

- List, nearby, filter, dan detail lulus.
- Menu tampil dan sesuai bahasa aktif.
- Status halal tampil konsisten di list dan detail.
- State loading/empty/error/retry tersedia.

---

### Stage 3.5 - Prayer and Mosque (Dev 3)

**branch:** `feat/prayer-schedule`, `feat/nearby-mosques`

**Scope (FR-6):** jadwal salat otomatis, Qibla compass, masjid terdekat, informasi masjid, pengingat Adhan.

**Business Logic**

- **Jadwal salat:** ambil dari `prayer_schedules` berdasarkan kota + tanggal + timezone. Bila data belum ada, sinkronisasi dari Prayer API lalu simpan (upsert) mengikuti `UNIQUE(city, schedule_date, timezone)`.
- Tampilkan waktu salat berikutnya dan hitung mundur.
- **Qibla compass:** dihitung di aplikasi dari lokasi + sensor kompas device; tidak butuh tabel khusus. `mosques.qibla_direction_deg` hanya data pendukung.
- **Masjid terdekat:** query PostGIS dari `mosques`; tampilkan fasilitas (`women_prayer_area`, `ablution_facility`) dan navigasi.
- **Pengingat Adhan:** notifikasi lokal terjadwal berdasarkan jadwal hari itu; dapat diaktifkan/nonaktifkan per waktu salat.

**Edge Cases**

- Kota user tidak punya jadwal -> fallback ke kota terdekat / sinkronisasi API.
- Perpindahan zona waktu / pergantian hari saat aplikasi terbuka.
- Sensor kompas tidak tersedia atau perlu kalibrasi.
- Izin lokasi/notifikasi ditolak.
- Tidak ada masjid dalam radius -> perbesar radius atau empty state.
- API jadwal salat gagal -> gunakan data cache/terakhir yang valid.

**DoD**

- Jadwal salat hari ini tampil benar untuk kota sampel (dibandingkan dengan sumber resmi).
- Waktu salat berikutnya dan countdown akurat.
- Qibla compass berfungsi di device nyata.
- Masjid terdekat dan detail lulus.
- Pengingat Adhan berbunyi sesuai jadwal.

---

### Stage 3.6 - Emergency Assistance (Dev 3)

**branch:** `feat/emergency-assistance`

**Scope (FR-10):** kontak darurat Police, Ambulance, Fire Department, Embassy, Hospital, Tourist Police.

**Business Logic**

- Daftar dari `emergency_contacts` diurutkan berdasarkan `priority` (angka kecil = lebih penting).
- Filter berdasarkan `contact_type`; tombol panggil langsung (`phone`, `secondary_phone`).
- Kontak berlokasi (rumah sakit, kantor kedutaan) dapat diurutkan berdasarkan jarak dan punya navigasi.
- Harus dapat diakses **tanpa login** dan idealnya tersedia offline (cache lokal).

**Edge Cases**

- Tidak ada koneksi -> tampilkan data cache terakhir.
- Perangkat tidak mendukung panggilan telepon.
- Kontak `is_active = false` tidak tampil.
- Data kontak darurat usang -> proses verifikasi data berkala.

**DoD**

- Daftar, filter, dan tombol panggil berfungsi.
- Dapat diakses dalam Guest Mode dan saat offline (cache).
- Urutan prioritas benar.
- Dapat dicapai maksimal dalam 2 tap dari Home.

---

## 10. Phase 4 - Integration and Quality

### Stage 4.1 - End-to-End Integration

**branch:** `chore/release-readiness`

**Checklist**

- [ ] Data seed realistis tersedia (destinasi, media, restoran, menu, masjid, jadwal salat, kontak darurat).
- [ ] Guest Mode -> Home -> setiap fitur berfungsi.
- [ ] Login -> profil -> ganti bahasa -> seluruh layar mengikuti bahasa.
- [ ] Home menampilkan data dari fitur Dev 2 dan Dev 3.
- [ ] Data konten diubah di Supabase -> perubahan muncul di aplikasi.
- [ ] Pengujian RLS untuk Guest, user login, dan akses lintas user.
- [ ] Error state dan retry diuji (mode pesawat, API gagal).
- [ ] Layout RTL diuji pada semua layar.

### Stage 4.2 - Testing

**Unit Test**

- Helper jarak/format, fallback bahasa, logika waktu salat berikutnya, perhitungan status buka/tutup.
- Validasi constraint (rating, harga, bahasa, prioritas).

**Integration / Database Test**

- Policy RLS tiap tabel (anon, authenticated, user lain).
- Fungsi/RPC pencarian terdekat.
- Trigger pembuatan profil dan `updated_at`.

**UI / E2E Test**

- Loading, empty, error, retry.
- Layout RTL vs LTR.
- Alur login, guest, ganti bahasa.
- Responsif pada beberapa ukuran layar.

**Smoke Test Sebelum PR**

```text
1. Buka aplikasi (Guest Mode)
2. Buka Home dashboard
3. Buka satu detail (destinasi / restoran / masjid)
4. Ganti bahasa ke Arab (cek RTL)
5. Buka Emergency
```

---

## 11. Phase 5 - Production Readiness

**Checklist**

- [ ] Environment production terpisah; secret tidak masuk Git.
- [ ] Hanya `anon key` di client; `service_role` tidak pernah di client.
- [ ] RLS aktif di seluruh tabel dan storage bucket tervalidasi.
- [ ] Migration production tervalidasi.
- [ ] Backup database dikonfigurasi.
- [ ] Error logging / crash reporting aktif.
- [ ] Konfigurasi OAuth Google & Apple (redirect URL, bundle ID) untuk production.
- [ ] Izin lokasi & notifikasi sesuai kebijakan store.
- [ ] Build/deploy dapat direproduksi.
- [ ] `main` hanya berisi code yang sudah merge dari `develop` atau `hotfix`.

---

## 12. Dependency Map

```text
[develop]
   |
   +--> chore/project-foundation
   |        |
   |        +--> chore/database-foundation (PostGIS, profiles, RLS dasar)
   |                 |
   |                 +--> feat/authentication ---> feat/user-profile
   |                 |                                  |
   |                 |                                  +--> feat/localization-rtl
   |                 |
   |                 +--> feat/destinations ---> feat/destination-media     (Dev 2)
   |                 +--> feat/halal-restaurants ---> feat/restaurant-menu  (Dev 2)
   |                 +--> feat/prayer-schedule                              (Dev 3)
   |                 +--> feat/nearby-mosques                               (Dev 3)
   |                 +--> feat/emergency-assistance                         (Dev 3)
   |
   +--> feat/home-dashboard   (setelah destinations, restaurants,
                               prayer-schedule, emergency tersedia)

All feature branches
   |
   +--> PR -> develop
            |
            +--> integration smoke test
                      |
                      +--> PR -> main
```

### Pembagian Developer

| Developer | Fitur | Tabel |
| --------- | ----- | ----- |
| **Dev 1** | Authentication, Guest Mode, Profile, Home Dashboard, Localization | `auth.users`, `profiles` |
| **Dev 2** | Tourist Attractions + Halal Restaurant Finder | `destinations`, `destination_media`, `restaurants`, `restaurant_menu_items` |
| **Dev 3** | Prayer & Mosque + Emergency Assistance | `mosques`, `prayer_schedules`, `emergency_contacts` |

> Aturan kolaborasi: satu tabel = satu owner. Perubahan pada tabel milik developer lain dilakukan lewat diskusi + PR ke owner, bukan ubah langsung.

---

## 13. Feature Priority

| Priority | Stage | Feature |
| -------- | ----- | ------- |
| MUST | 1.1 | Foundation + Supabase + i18n/RTL |
| MUST | 2.1 - 2.2 | Database, RLS, seed |
| MUST | 3.1 | Authentication (Email, Google, Apple, Guest) + Profile |
| MUST | 3.2 | Home Dashboard |
| MUST | 3.3 | Tourist Attractions |
| MUST | 3.4 | Halal Restaurant Finder |
| MUST | 3.5 | Prayer & Mosque |
| MUST | 3.6 | Emergency Assistance |
| MUST | 4.1 - 4.2 | Integration + Testing |
| SHOULD | 5 | Observability, offline cache lanjutan |
| LATER | - | Hotels, Guides, Booking, Favorites, Reviews, Shopping, AI Assistant |

---

## 14. Definition of Done - Release

Release candidate boleh dipromosikan dari `develop` ke `main` hanya jika:

- [ ] Semua feature PR wajib sudah merge ke `develop`.
- [ ] Tidak ada known blocker.
- [ ] Seluruh FR High Priority yang masuk scope lulus.
- [ ] RLS dan permission (Guest / user login) lulus.
- [ ] Migration database lulus di environment staging.
- [ ] State loading/error/empty/success lulus di semua layar.
- [ ] Tampilan Arab (RTL), Inggris, dan Indonesia lulus.
- [ ] Izin lokasi, kompas, dan notifikasi teruji di device nyata.
- [ ] Smoke test end-to-end lulus.
- [ ] Tidak ada direct push yang bypass review pada `main`.

---

## 15. Open Decisions - Do Not Guess

Bagian berikut masih membutuhkan keputusan tim sebelum implementasi final:

| Topik | Kondisi |
| ----- | ------- |
| Framework client & state management | Belum ditetapkan di dokumen ini |
| Kebijakan Guest Mode | Fitur apa saja yang boleh diakses tanpa login belum dikunci |
| Sumber & metode hitung jadwal salat | Prayer API yang dipakai dan `calculation_method` belum ditentukan |
| Sinkronisasi jadwal salat | Dijalankan oleh siapa/kapan (edge function terjadwal, manual, atau saat dibuka) belum diputuskan |
| Sumber data konten & proses input | Siapa mengisi destinasi/restoran/masjid/kontak darurat dan lewat apa (dashboard Supabase, seed, CSV) belum diputuskan |
| Radius default "terdekat" | Belum ditetapkan (mis. untuk atraksi, restoran, masjid) |
| Asal nilai `rating_avg` / `review_count` | Review ada di luar MVP; belum jelas apakah diisi manual/seed |
| Verifikasi status halal | Cara memvalidasi `certified` vs `self_claimed` belum didefinisikan |
| Format `opening_hours` (JSONB) | Struktur JSON final belum dikunci |
| Format penyimpanan media | Bucket publik/privat, batas ukuran, dan penyimpanan video (Storage vs link eksternal) belum diputuskan |
| Offline support | Cakupan cache offline (terutama emergency & jadwal salat) belum dikunci |
| Apple ID login | Membutuhkan akun Apple Developer; kesiapan akun belum dikonfirmasi |
| Panel admin | Belum jelas apakah MVP memakai dashboard Supabase saja atau perlu panel admin |

> **Aturan implementasi:** jangan mengisi gap di atas dengan asumsi diam-diam. Tambahkan keputusan ke SRS/ERD dan dokumen ini sebelum migration atau fitur terkait dianggap final.
