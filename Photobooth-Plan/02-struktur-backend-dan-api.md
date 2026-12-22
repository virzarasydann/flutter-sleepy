# Struktur Backend dan Dokumentasi API — photobooth-sleepy

> Note pendukung dari [[plan flutter/00-main-plan]].
> Struktur frontend Flutter ada di [[plan flutter/01-struktur-frontend-flutter]].
> Sumber: `~/Project/web-photobooth/backend` di ThinkPad (NestJS + Prisma 8), dibaca 22 Desember 2026, plus cek live `https://api-booth.prithalize.my.id` pada hari yang sama.

## Keputusan yang sudah dikunci

- **Backend tidak dibuat ulang dan tidak diporting.** Flutter hanya mengonsumsi API yang sudah jalan di `https://api-booth.prithalize.my.id`.
- Database tetap **Neon** (PostgreSQL), diakses backend lewat Prisma.
- Note ini adalah peta struktur backend existing dan kontrak API yang harus diketahui saat porting Flutter. Mengubah backend bukan bagian plan ini, kecuali ditemukan bug yang menghalangi mobile, dan itu keputusan terpisah.

## Struktur folder backend existing

```text
backend/
  src/
    main.ts                 Bootstrap: CORS, ValidationPipe, folder uploads, static /uploads/
    app.module.ts           Merangkai semua modul
    app.controller.ts       GET / , wajib login
    auth/                   Register, login, profil saya, guard JWT, guard role
      constants/            Nama role dan pengaturan JWT
      decorators/           @Public, @OptionalPublic, @Roles, @CurrentUser
      dto/                  Bentuk body register dan login
      guards/               JwtAuthGuard global, RolesGuard, OptionalJwtAuthGuard
      strategies/           Strategi JWT Passport, payload { sub, role }
      utils/                Hash dan verifikasi password bcrypt
    users/                  CRUD akun, Super Admin saja
    roles/                  CRUD role, Super Admin saja
    menus/                  Menu sidebar per role, dan CRUD menu Super Admin
    templates/              Template photobooth, slot, upload background
    galleries/              Foto hasil, galeri user, share QR hasil
    package/                Paket harga, tampil publik, CRUD Super Admin
    histories-log-ai/       Riwayat log AI, Super Admin saja
    prisma/                 Klien Prisma dan contract.prisma dari skema Neon
  uploads/
    templates/              File background template hasil upload editor
    galleries/              File foto hasil dan foto share QR
  migrations/               Migrasi database
  test/                     Test e2e backend
```

Pola tiap modul sama: `*.controller.ts` menerima HTTP dan menentukan siapa boleh masuk, `*.service.ts` berisi aturan dan query database, `dto/` menentukan bentuk dan validasi body, `entities/` bentuk data keluar. Flutter tidak perlu meniru pola ini, Flutter hanya perlu tahu kontrak HTTP-nya.

## Folder uploads dan file statis

- `uploads/templates/` menyimpan background template yang diupload Admin atau Super Admin lewat editor. Nama file dibuat server, contoh pola `template-<timestamp>-<acak>.png`. Kolom `backgroundUrl` di database menyimpan path relatif seperti `uploads/templates/template-....png`.
- `uploads/galleries/` menyimpan foto hasil. Upload galeri biasa dan upload share QR sama-sama mendarat di sini, nama file pola `foto-<timestamp>-<acak>.png`. Untuk share, ada juga varian terkompresi `*.compressed.jpg` di samping file aslinya.
- `main.ts` menyajikan folder `uploads` sebagai file statis pada prefix `/uploads/`. Jadi URL lengkap background template adalah `https://api-booth.prithalize.my.id/uploads/templates/<nama-file>`.
- Flutter harus menyelesaikan path relatif menjadi URL lengkap di satu tempat: bila `backgroundUrl` diawali `uploads/`, tempelkan base URL API di depannya. Ini meniru `resolveTemplateAssetUrl` di web. Jangan menyebar logika ini ke banyak widget.
- Batas upload 50 MB per file. Format gambar yang diterima jpg, jpeg, png, webp. Di luar itu server menolak dengan pesan bahasa Indonesia.

## Database Neon, tabel yang relevan untuk mobile

- `users`: id UUID, name maksimal 20 karakter, email, password terhash, `id_role`, `is_active`, waktu buat dan ubah.
- `roles`: id UUID, name maksimal 20 karakter, status `Aktif` atau `Tidak Aktif`. Nama role yang dipakai kode adalah persis `Super Admin`, `Admin`, dan `User`. Guest tidak punya baris role, guest adalah pengunjung tanpa login.
- `templates`: id, name maksimal 20 karakter, description, `background_url`, `slot` jumlah slot, `slot_configs` JSON berisi daftar slot, status `draft`/`published`/`disabled`, `access_level` `guest`/`user`, `owner_id` pemilik template, `is_overlay`.
- `galleries`: id, `id_users` pemilik, `id_templates` template yang dipakai, `path` file foto, `share_token_hash`, `share_expires_at`, width, height. Token share asli tidak disimpan, yang disimpan hash SHA-256-nya.
- `package`: id, name, description, status `AKTIF`/`NON_AKTIF`, populer, harga bilangan bulat rupiah, satuan, catatan.
- `menus` dan `role_menus`: menu navigasi per role, berisi code, label, path web, icon, section, urutan, badge, dan daftar path aktif.
- `histories_log_ai`: prompt dan responses AI per user, hanya dibaca Super Admin di mobile.

Bentuk satu slot di dalam `slot_configs`, koordinat dalam piksel asli gambar background:

```json
{
  "slotIndex": 1,
  "shape": "rect",
  "x": 120,
  "y": 340,
  "width": 600,
  "height": 450
}
```

`shape` bernilai `rect` untuk persegi dan `circle` untuk lingkaran. Urutan foto saat photobooth mengikuti `slotIndex`.

## Autentikasi dan otorisasi

- Login mengembalikan `access_token` JWT dan data user. Payload token hanya `{ sub: idUser, role: namaRole }`.
- Token berlaku **1 hari** secara bawaan dan **tidak ada refresh token**. Di Flutter token disimpan di secure storage. Bila API menjawab 401, aplikasi menghapus token dan mengembalikan user ke login dengan pesan sesi berakhir.
- Request wajib login mengirim header `Authorization: Bearer <token>`.
- Tiga tingkat akses endpoint:
  - Publik: tanpa token boleh, contoh register, login, daftar paket, metadata share.
  - Opsional: token boleh ada boleh tidak, dan hasil berubah mengikuti siapa yang bertanya. Contoh `GET /templates`: guest hanya melihat template published untuk guest, user login melihat lebih banyak. Flutter harus tetap mengirim token bila ada, jangan menahan token di endpoint opsional.
  - Wajib login dan role tertentu: guard backend menolak 401 bila belum login dan 403 bila role tidak cukup.
- Register otomatis memberi role `User`. Menaikkan user menjadi Admin dilakukan Super Admin lewat `PATCH /users/:id`, ini jalur promo paket sewa yang sekarang masih manual.

## Format error

Error NestJS berbentuk `{ "message": "...", "error": "...", "statusCode": 400 }`. Pesan validasi bisa berupa array string, gabungkan jadi satu kalimat untuk ditampilkan, meniru `apiClient.js` web. Kode yang harus ditangani Flutter: 400 data tidak valid, 401 sesi berakhir, 403 tidak punya akses, 404 tidak ditemukan, 409 data sudah terdaftar, 500 kesalahan server, dan kegagalan jaringan tanpa status.

## Dokumentasi API

Base URL: `https://api-booth.prithalize.my.id`. Semua path di bawah relatif terhadap base URL itu. Kolom Akses: Publik berarti tanpa token, Opsional berarti token mengubah hasil, Login berarti semua role yang sudah login, lalu nama role berarti hanya role itu.

### Auth

| Method | Path             | Akses  | Body                                                           | Hasil                                          |
| ------ | ---------------- | ------ | -------------------------------------------------------------- | ---------------------------------------------- |
| POST   | `/auth/register` | Publik | JSON `{ name, email, password }`, name maks 20, password min 6 | `{ message, user }`, user langsung berole User |
| POST   | `/auth/login`    | Publik | JSON `{ email, password }`                                     | `{ access_token, user }`                       |
| GET    | `/auth/me`       | Login  | -                                                              | User saat ini `{ id, name, email, role }`      |

### Templates

| Method | Path                | Akses              | Body                                                                                                                                                  | Hasil                                            |
| ------ | ------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------ |
| GET    | `/templates`        | Opsional           | -                                                                                                                                                     | Array template yang boleh dilihat penanya        |
| GET    | `/templates/mine`   | Admin, Super Admin | -                                                                                                                                                     | Array template milik sendiri                     |
| GET    | `/templates/manage` | Super Admin        | -                                                                                                                                                     | Array semua template untuk pengelolaan           |
| GET    | `/templates/:id`    | Opsional           | -                                                                                                                                                     | Satu template bila boleh dilihat, selain itu 404 |
| POST   | `/templates`        | Admin, Super Admin | Multipart: field file `background` opsional, plus `name`, `description`, `slot`, `slotConfigs`, `status`, `accessLevel`, `isOverlay`, `backgroundUrl` | Template yang dibuat                             |
| PATCH  | `/templates/:id`    | Admin, Super Admin | Multipart sama seperti POST, semua opsional                                                                                                           | Template sesudah diubah                          |
| DELETE | `/templates/:id`    | Admin, Super Admin | -                                                                                                                                                     | `{ message }`                                    |

Catatan templates:

- `slotConfigs` dikirim sebagai JSON string di dalam multipart, karena multipart tidak bisa membawa array objek secara langsung. Flutter harus `jsonEncode` daftar slot sebelum mengirim, dan ini harus dibuktikan dengan test integrasi terhadap API, bukan diasumsikan.
- Field response memakai nama `slotConfigs`, `accessLevel`, `isOverlay`, `backgroundUrl`, `ownerId`. Web mengubahnya menjadi `slotsConfig` untuk komponennya. Flutter memakai nama backend apa adanya supaya tidak ada dua nama untuk hal yang sama.
- `slot` harus sama dengan jumlah isi `slotConfigs`. Aplikasi menghitungnya dari daftar slot, bukan meminta Admin mengetik angka terpisah.

### Galleries dan share QR

| Method | Path                               | Akses                | Body                                                                      | Hasil                                                              |
| ------ | ---------------------------------- | -------------------- | ------------------------------------------------------------------------- | ------------------------------------------------------------------ |
| POST   | `/galleries/share`                 | Opsional             | Multipart field file `file` wajib, `idTemplates` opsional                 | `{ token, expiresAt, width, height, originalReady, ... }` untuk QR |
| POST   | `/galleries/share/:token/original` | Publik dengan secret | Multipart field file `file`, header `x-share-upload-secret`               | Konfirmasi file asli PNG terpasang                                 |
| GET    | `/galleries/share/:token`          | Publik               | -                                                                         | Metadata foto share, termasuk `expiresAt` dan status file asli     |
| GET    | `/galleries/share/:token/file`     | Publik               | Query `variant=original` atau `compressed`, `download=1` untuk unduh      | File gambar langsung                                               |
| POST   | `/galleries/upload`                | Login                | Multipart field file `file` wajib, `idTemplates` opsional                 | Baris galeri milik user login                                      |
| POST   | `/galleries`                       | Login                | Multipart field file `file` opsional atau JSON `path`, plus `idTemplates` | Baris galeri milik user login                                      |
| GET    | `/galleries`                       | Login                | -                                                                         | Array galeri milik user login                                      |
| GET    | `/galleries/:id`                   | Login                | -                                                                         | Satu galeri milik sendiri                                          |
| PATCH  | `/galleries/:id`                   | Login                | JSON field galeri yang diubah                                             | Galeri sesudah diubah                                              |
| DELETE | `/galleries/:id`                   | Login                | -                                                                         | Galeri yang dihapus                                                |

Catatan galleries:

- Pemilik foto selalu diambil dari token, bukan dari body. Flutter tidak mengirim `idUsers`, walaupun DTO menerimanya, supaya tidak ada dua sumber kebenaran.
- Alur QR hasil: aplikasi mengupload PNG hasil composite ke `POST /galleries/share`, menerima `token`, lalu menggambar QR berisi URL halaman hasil publik. URL hasil publik adalah halaman web `/hasil/:token` pada domain frontend, bukan domain API. Domain frontend persisnya harus dikunci di konfigurasi aplikasi sebelum rilis, karena QR yang salah domain tidak bisa diperbaiki sesudah dicetak atau dibagikan.
- Share berlaku 30 hari. Sesudah itu metadata dan file menjawab tidak ditemukan, halaman hasil mobile harus menampilkan pesan kedaluwarsa yang jelas.
- Varian `compressed` untuk pratinjau cepat, `original` untuk unduhan kualitas penuh. File asli bisa belum siap sesaat sesudah upload, metadata memberi tahu lewat `originalPending`.

### Package

| Method | Path           | Akses       | Body                                                                  | Hasil                                                        |
| ------ | -------------- | ----------- | --------------------------------------------------------------------- | ------------------------------------------------------------ |
| GET    | `/package`     | Publik      | -                                                                     | `{ message, data: [...] }`, terbungkus, bukan array langsung |
| GET    | `/package/:id` | Publik      | -                                                                     | Satu paket                                                   |
| POST   | `/package`     | Super Admin | JSON `{ name, description, status, populer, harga, satuan, catatan }` | Paket yang dibuat                                            |
| PATCH  | `/package/:id` | Super Admin | JSON sebagian field paket                                             | Paket sesudah diubah                                         |
| DELETE | `/package/:id` | Super Admin | -                                                                     | `{ message }`                                                |

Perhatian: `GET /package` satu-satunya daftar yang terbungkus `{ message, data }`, daftar lain mengembalikan array langsung. Parser Flutter harus menangani bungkus ini secara eksplisit dan test harus mengunci bentuknya.

### Menus

| Method | Path               | Akses       | Body                                                                                                            | Hasil                                           |
| ------ | ------------------ | ----------- | --------------------------------------------------------------------------------------------------------------- | ----------------------------------------------- |
| GET    | `/menus/me`        | Login       | -                                                                                                               | Array menu untuk role user login, sudah terurut |
| GET    | `/menus`           | Super Admin | -                                                                                                               | Array semua menu beserta role yang terhubung    |
| POST   | `/menus`           | Super Admin | JSON `{ code, label, path, icon, section, sortOrder, badgeText, badgeVariant, activePaths, isActive, roleIds }` | Menu yang dibuat                                |
| PATCH  | `/menus/:id`       | Super Admin | JSON sebagian field menu                                                                                        | Menu sesudah diubah                             |
| PUT    | `/menus/:id/roles` | Super Admin | JSON `{ roleIds: [...] }`                                                                                       | Menu dengan role terbaru                        |
| DELETE | `/menus/:id`       | Super Admin | -                                                                                                               | `{ message }`                                   |

`section` hanya boleh `utama`, `admin`, atau `superadmin`. `path` berbentuk path web, Flutter memetakannya ke route mobile.

### Users, Roles, Histories Log AI

| Method | Path                    | Akses       | Body                                               | Hasil                            |
| ------ | ----------------------- | ----------- | -------------------------------------------------- | -------------------------------- |
| POST   | `/users`                | Super Admin | JSON `{ name, email, password, idRole, isActive }` | User yang dibuat, tanpa password |
| GET    | `/users`                | Super Admin | -                                                  | Array semua user                 |
| GET    | `/users/:id`            | Super Admin | -                                                  | Satu user                        |
| PATCH  | `/users/:id`            | Super Admin | JSON sebagian field user, password opsional        | User sesudah diubah              |
| DELETE | `/users/:id`            | Super Admin | -                                                  | User yang dihapus                |
| POST   | `/roles`                | Super Admin | JSON `{ name, status }`                            | Role yang dibuat                 |
| GET    | `/roles`                | Super Admin | -                                                  | Array semua role                 |
| GET    | `/roles/:id`            | Super Admin | -                                                  | Satu role                        |
| PATCH  | `/roles/:id`            | Super Admin | JSON sebagian field role                           | Role sesudah diubah              |
| DELETE | `/roles/:id`            | Super Admin | -                                                  | Role yang dihapus                |
| POST   | `/histories-log-ai`     | Super Admin | JSON `{ prompt, responses }`                       | Log yang dibuat                  |
| GET    | `/histories-log-ai`     | Super Admin | -                                                  | Array log AI                     |
| GET    | `/histories-log-ai/:id` | Super Admin | -                                                  | Satu log AI                      |
| PATCH  | `/histories-log-ai/:id` | Super Admin | JSON sebagian field log                            | Log sesudah diubah               |
| DELETE | `/histories-log-ai/:id` | Super Admin | -                                                  | Log yang dihapus                 |

Role yang boleh diberikan Super Admin lewat users adalah Admin dan User. Super Admin lain tidak dibuat dari aplikasi.

## Hasil cek live 22 Desember 2026

- `GET https://api-booth.prithalize.my.id/package` menjawab 200 dengan `{ "message": "Tidak ada data package", "data": [] }`. Artinya saat dicek belum ada data paket di database live, halaman paket mobile harus punya empty state yang benar, bukan menganggap error.
- `GET https://api-booth.prithalize.my.id/templates` tanpa token menjawab 200 dengan `[]`. Artinya saat dicek belum ada template published untuk guest di database live, atau template yang ada belum berstatus published accessLevel guest. Alur guest mobile tidak bisa diuji ujung ke ujung sebelum ada template guest yang published, ini pekerjaan data, bukan pekerjaan kode Flutter.
- `GET https://api-booth.prithalize.my.id/` tanpa token menjawab 401. Itu perilaku yang benar karena root wajib login, bukan tanda API mati.

## Gap dan risiko yang harus diketahui porting

1. **Tidak ada refresh token.** Sesi mobile berakhir maksimal 1 hari sesudah login. Aplikasi harus menangani 401 di tengah alur, termasuk saat user sedang di tengah sesi foto, tanpa menghilangkan foto yang sudah diambil.
2. **Bentuk response tidak seragam.** `/package` terbungkus, daftar lain tidak. Parser per endpoint, jangan membuat parser daftar generik yang mengasumsikan satu bentuk.
3. **Path file relatif.** `backgroundUrl` dan `path` galeri bisa relatif terhadap domain API. Selalu selesaikan lewat satu fungsi resolver.
4. **Menu memakai path web.** Pemetaan path web ke route mobile adalah tanggung jawab Flutter, dan menu baru dari Super Admin bisa membawa path yang belum dikenal aplikasi.
5. **Nama dibatasi 20 karakter** untuk user, role, dan template. Form mobile harus membatasi dan memberi pesan sebelum mengirim, bukan menunggu ditolak server.
6. **QR hasil pernah bermasalah di live.** Tautan hasil yang dibagikan pernah menampilkan foto tidak ditemukan untuk guest. Sebelum QR mobile dianggap selesai, alur upload share, buka metadata, dan unduh file harus dibuktikan ujung ke ujung di API live dengan template dan foto uji.
7. **Upload besar dari mobile.** Batas server 50 MB, tapi foto composite PNG ukuran penuh bisa besar di jaringan seluler. Aplikasi mengompresi pratinjau, menunjukkan progres upload, dan tidak mengupload ulang file yang sama saat retry.
8. **CORS tidak relevan untuk mobile**, tapi izin kamera, galeri, dan penyimpanan adalah urusan platform Android dan iOS yang harus diuji di device asli.
