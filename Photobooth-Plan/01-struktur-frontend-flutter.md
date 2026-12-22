# Struktur Frontend Flutter — photobooth-sleepy

> Note pendukung dari [[plan flutter/00-main-plan]].
> Struktur backend dan kontrak API ada di [[plan flutter/02-struktur-backend-dan-api]].
> Sumber porting: `~/Project/web-photobooth/frontend` di ThinkPad (Vue 3 + Vite + Pinia + vue-router + Konva), dibaca 22 Desember 2026.

## Keputusan yang sudah dikunci

- Nama aplikasi: **photobooth-sleepy**.
- Platform: **Android diutamakan**, iOS menyusul dengan codebase yang sama.
- Semua role diporting: Guest (tanpa login), User/Member, Admin, Super Admin.
- Backend tidak dibuat ulang. Flutter hanya mengonsumsi `https://api-booth.prithalize.my.id`. Database tetap Neon.
- Token JWT disimpan di **secure storage** (`flutter_secure_storage`), bukan SharedPreferences biasa. Backend belum punya refresh token, token berlaku 1 hari, jadi sesi berakhir berarti login ulang.
- Kamera Canon di `http://127.0.0.1:4001` **diabaikan total**. Flutter memakai kamera device sendiri lewat package `camera`.
- Template diambil dari API (`GET /templates`), bukan dibundle ke assets.

## Pemetaan web ke Flutter

| Web (Vue)                                                                                  | Flutter                                                         | Catatan                                                                  |
| ------------------------------------------------------------------------------------------ | --------------------------------------------------------------- | ------------------------------------------------------------------------ |
| `src/views/LandingView.vue`, `HomeView.vue`, `AboutView.vue`                               | `features/public/`                                              | Landing disederhanakan jadi home mobile, bukan salinan halaman marketing |
| `src/views/PaketView.vue`                                                                  | `features/package/`                                             | Tampil paket saja, pembayaran belum ada di backend                       |
| `src/views/Auth/LoginView.vue`, `RegisterView.vue`                                         | `features/auth/`                                                | Nama maksimal 20 karakter, password minimal 6, sesuai DTO backend        |
| `src/views/Guest/PhotoboothGuest.vue`                                                      | `features/photobooth/` mode guest                               | Template accessLevel `guest` saja, dari API                              |
| `src/views/Member/PhotoboothMember.vue`                                                    | `features/photobooth/` mode member                              | Komponen sama, beda daftar template dan simpan galeri                    |
| `src/components/photobooth/CameraPhotobooth.vue`                                           | `features/photobooth/presentation/photobooth_screen.dart`       | Orkestrasi pilih template, capture per slot, hasil                       |
| `src/components/photobooth/LiveCamera.vue`                                                 | `features/photobooth/presentation/widgets/camera_preview.dart`  | Diganti kamera device, tanpa Canon bridge                                |
| `src/components/photobooth/TemplatePhoto.vue`                                              | `features/photobooth/presentation/widgets/template_canvas.dart` | Composite foto ke slot, export PNG                                       |
| `src/components/photobooth/ListTemplateModal.vue`                                          | `features/templates/presentation/template_picker_sheet.dart`    | Bottom sheet pemilih template                                            |
| `src/views/Member/GaleriView.vue`                                                          | `features/gallery/`                                             | Galeri milik user login                                                  |
| `src/views/HasilFotoView.vue` (`/hasil/:token`)                                            | `features/share/`                                               | Deep link hasil foto publik, token 30 hari                               |
| `src/views/EditorView.vue` + `utils/useKonvaEditor.js`                                     | `features/editor/`                                              | Lihat bab Editor di bawah, ini bagian tersulit                           |
| `src/views/TemplatePreviewView.vue`                                                        | `features/editor/presentation/template_preview_screen.dart`     | Admin dan Super Admin                                                    |
| `src/views/SuperAdmin/ManajemenAkunView.vue`                                               | `features/super_admin/users/`                                   | CRUD user, assign role Admin/User                                        |
| `src/views/SuperAdmin/RoleView.vue`                                                        | `features/super_admin/roles/`                                   | CRUD role                                                                |
| `src/views/SuperAdmin/ManajemenMenuView.vue`                                               | `features/super_admin/menus/`                                   | CRUD menu + assign menu ke role                                          |
| `src/views/SuperAdmin/ManagementPaketView.vue`                                             | `features/super_admin/packages/`                                | CRUD paket                                                               |
| `src/views/SuperAdmin/HistoryLogView.vue`                                                  | `features/super_admin/history_log/`                             | Riwayat log AI, Super Admin saja                                         |
| `src/router/index.js` + `authGuard.js`                                                     | `core/router/` (go_router + redirect guard)                     | Meta web `guestOnly`, `requiresAuth`, `roles` jadi aturan redirect       |
| `src/config/authConfig.js`                                                                 | `core/auth/role.dart`                                           | Nama role harus sama persis: `Super Admin`, `Admin`, `User`              |
| `src/utils/apiClient.js`                                                                   | `core/network/api_client.dart` (Dio + interceptor)              | Header Authorization, parsing error, 401 berarti sesi berakhir           |
| `src/utils/authToken.js` (localStorage)                                                    | `core/storage/secure_token_storage.dart`                        | Secure storage, bukan localStorage                                       |
| `src/utils/templatesApi.js`, `galleriesApi.js`, `authApi.js`, `menusApi.js`, `rolesApi.js` | `features/*/data/*_repository.dart`                             | Satu repository per modul backend                                        |
| `src/utils/slotRegionDetect.js`                                                            | `features/editor/domain/slot_region_detect.dart`                | Porting flood fill, lihat bab Editor                                     |
| `src/utils/useCanonBridge.js`                                                              | tidak diporting                                                 | Constraint: abaikan Canon                                                |
| `src/stores/photoboothAudio.js`                                                            | `features/photobooth/` state lokal                              | Suara countdown/shutter bila masih dipakai                               |
| `src/layouts/AuthenticatedRoleLayout.vue`, sidebar/topbar                                  | `shared/widgets/app_shell.dart`                                 | Bottom navigation di mobile, isi menu dari `GET /menus/me`               |

Halaman web `/test` dan `/capture` tidak diporting sebagai halaman terpisah. `/capture` melebur ke alur photobooth, `/test` adalah halaman uji internal.

## Struktur folder Flutter

```text
photobooth-sleepy/
  android/                  Konfigurasi Android: izin kamera, applicationId, signing
  ios/                      Konfigurasi iOS: NSCameraUsageDescription, photo library
  assets/
    images/                 Logo dan ilustrasi bawaan aplikasi saja
    icons/                  Ikon kustom yang tidak ada di Material Icons
    fonts/                  Font Poppins bila dibundle, jangan ambil dari Google Fonts saat runtime
    audio/                  Suara countdown dan shutter
  lib/
    main.dart               Entry point, inisialisasi binding dan ProviderScope
    app.dart                MaterialApp.router, tema, locale id_ID
    core/
      config/               Base URL API per flavor, konstanta aplikasi
      network/              Dio client, interceptor auth, pemetaan error API
      storage/              Secure storage untuk token, cache ringan non-rahasia
      router/               Definisi route go_router dan guard per role
      auth/                 Enum role, aturan akses area, tujuan home per role
      theme/                Warna, tipografi, bentuk tombol dan kartu Sleepy Ruben
      utils/                Format tanggal, format rupiah, resolve URL uploads
      errors/               Tipe failure yang ditampilkan ke user
    shared/
      widgets/              Tombol, kartu, skeleton, empty state, app shell, dialog konfirmasi
      models/               Model yang dipakai lintas fitur, misal MenuItem
    features/
      public/               Home, tentang, daftar paket publik
      auth/                 Login, register, sesi, logout
      templates/            Katalog template, preview, pemilih template
      photobooth/           Kamera device, capture per slot, composite, hasil, QR
      gallery/              Galeri foto milik user
      share/                Halaman hasil publik dari token QR
      editor/               Editor template Admin dan Super Admin
      super_admin/          Users, roles, menus, packages, history log AI
  test/
    unit/                   Test domain dan repository dengan fake API
    widget/                 Test layar dan guard per role
  integration_test/         Alur ujung ke ujung di device atau emulator
```

Setiap folder fitur memakai pola yang sama supaya gampang dicari:

```text
features/<fitur>/
  data/           Repository dan pemanggilan API, parsing JSON
  domain/         Model dan aturan murni tanpa Flutter, misal SlotConfig
  presentation/   Screen, widget, dan state Riverpod fitur itu
```

Alasan pola ini: file yang berubah bersama tinggal bersama. Fitur editor dan photobooth sama-sama memakai model slot, jadi model slot tinggal di `features/templates/domain/` dan diimpor keduanya, bukan diduplikasi.

## Isi folder assets, dan yang tidak boleh masuk assets

- `assets/images/`: logo Sleepy Ruben, ilustrasi home, gambar placeholder saat template gagal dimuat. Ambil dari `frontend/src/assets/` web yang memang dipakai, bukan semua file.
- `assets/icons/`: hanya ikon kustom. Ikon umum pakai Material Icons bawaan.
- `assets/fonts/`: Poppins bila diputuskan dibundle. Web memuat Poppins dari Google Fonts, di mobile lebih baik dibundle supaya tampilan tidak berubah saat offline.
- `assets/audio/`: bunyi countdown dan shutter dari `photoboothAudio` web bila masih diinginkan.
- **Template photobooth tidak masuk assets.** Background template ada di server pada `uploads/templates/` dan diambil lewat API. Membundle template membuat aplikasi harus rilis ulang setiap template berubah, dan template milik Admin tidak akan pernah muncul.
- Foto hasil user juga tidak masuk assets. Foto hasil disimpan di galeri device dan diupload ke `uploads/galleries/` lewat API.

## State, routing, dan guard per role

- State memakai **Riverpod**. Sesi login adalah satu provider sumber kebenaran: token ada atau tidak, user siapa, role apa.
- Routing memakai **go_router** dengan redirect yang meniru `authGuard.js` web:
  - Belum login membuka halaman wajib login: diarahkan ke login.
  - Sudah login membuka login/register: diarahkan ke home sesuai role.
  - Role tidak cukup, misal User membuka editor: diarahkan ke home role itu, bukan halaman error kosong.
- Tujuan home per role meniru `ROLE_HOME` web: Super Admin ke area Super Admin, Admin ke photobooth admin, User ke photobooth member. Guest langsung ke photobooth guest dan katalog publik.
- Menu navigasi diambil dari `GET /menus/me` supaya sama dengan web. Path menu dari backend berbentuk path web seperti `/galeri` dan `/editor`, jadi aplikasi memetakan path web ke route mobile di satu tabel pemetaan. Path yang tidak dikenal disembunyikan, bukan membuat aplikasi crash.
- Guard di aplikasi hanya untuk tampilan. Keamanan sebenarnya tetap di backend lewat guard JWT dan role, jadi menyembunyikan tombol tidak pernah dianggap pengaman.

## Kamera dan alur photobooth

Alur yang diporting dari `CameraPhotobooth.vue`:

1. Muat daftar template dari `GET /templates`. Guest menerima template published accessLevel `guest`, user login menerima yang lebih luas sesuai aturan backend.
2. User memilih template. Jumlah foto yang harus diambil sama dengan jumlah slot pada `slotConfigs` template itu.
3. Kamera device dibuka, kamera depan sebagai bawaan, dengan pratinjau yang aspect ratio-nya mengikuti slot aktif supaya hasil crop tidak mengejutkan.
4. Countdown, lalu foto diambil untuk slot aktif. User bisa retake slot tertentu tanpa mengulang semua slot.
5. Setelah semua slot terisi, foto di-composite ke background template pada ukuran piksel asli template, lalu diexport sebagai PNG.
6. Hasil ditampilkan dengan pilihan: simpan ke galeri device, upload untuk QR hasil, dan untuk member simpan ke galeri akun.

Hal yang harus diputuskan di kode, bukan ditebak saat runtime:

- Foto kamera depan di-mirror atau tidak pada hasil akhir. Pratinjau kamera depan terasa seperti cermin, hasil foto biasanya tidak. Plan mengunci: pratinjau mirror, hasil akhir tidak mirror, dan ini diuji di device asli.
- Orientasi: aplikasi dikunci portrait untuk alur photobooth, template landscape tetap ditampilkan utuh dengan letterbox, bukan dipotong.
- Crop foto ke slot memakai mode cover: foto diperbesar sampai slot tertutup penuh, tengah foto yang dipertahankan. Slot bentuk `circle` di-clip lingkaran, bentuk `rect` persegi.
- Template `isOverlay` true berarti background digambar di atas foto, false berarti background di bawah foto. Urutan gambar ini menentukan hasil dan harus sama dengan web.

## Editor template dan pengganti Konva

Ini pertanyaan intinya: di web, Admin mengupload gambar bingkai, mengaktifkan mode deteksi, lalu mengklik area putih atau transparan pada gambar. `slotRegionDetect.js` menjalankan flood fill dari titik klik, menemukan kotak pembatas area putih/transparan itu, dan Konva menggambar rectangle di kotak tersebut. Rectangle itulah yang disimpan sebagai `slotConfigs` dan dipakai sebagai acuan posisi foto saat photobooth berjalan.

Di Flutter ada library canvas seperti **flutter_fabric** (terinspirasi Fabric.js, ada select, drag, scale, rotate, export PNG, https://pub.dev/packages/flutter_fabric). Tapi tidak ada library Flutter yang melakukan deteksi area putih dari titik klik. Bagian itu tetap harus diporting sendiri dari `slotRegionDetect.js`, apa pun library canvas yang dipilih.

Rekomendasi plan: **tidak memakai library canvas pihak ketiga untuk editor**, bangun dengan bawaan Flutter:

- `Stack` berisi gambar background template yang diskalakan fit-to-screen, dengan faktor skala yang diketahui persis.
- Setiap slot adalah widget `Positioned` di atas background, digambar dengan `CustomPainter` atau `Container` berborder, bentuk persegi atau lingkaran.
- `GestureDetector` menangani tap untuk memilih slot, drag untuk memindah, dan handle sudut untuk resize. Ini pengganti Transformer Konva.
- Tap pada background saat mode deteksi aktif: koordinat tap layar diubah ke koordinat piksel asli gambar, lalu flood fill Dart berjalan di atas piksel gambar yang didecode dengan package `image`. Hasil kotak pembatas menjadi slot baru, persis perilaku web.
- Semua koordinat slot disimpan dalam **piksel asli gambar background**, bukan piksel layar. Layar hanya mengalikan dengan faktor skala saat menggambar. Ini aturan yang sama dengan web dan yang membuat slot tetap benar di device dengan ukuran layar berbeda.
- Aturan deteksi meniru web persis: titik klik harus putih terang (RGB masing-masing 220 ke atas) atau transparan (alpha di bawah 40), flood fill 4 arah dengan toleransi warna 35, kotak hasil minimal 8x8, dan ditolak bila menutupi 90 persen gambar atau lebih.
- Fitur editor lain yang ikut diporting: tambah slot persegi manual, tambah slot lingkaran, duplikat slot dengan ukuran sama, hapus slot, daftar slot dengan koordinatnya, toggle `isOverlay`, atur nama, deskripsi, status draft/published/disabled, accessLevel guest/user, lalu simpan lewat `POST /templates` atau `PATCH /templates/:id` dengan multipart field `background`.
- Flood fill gambar besar tidak boleh jalan di UI thread. Jalankan di isolate dengan `compute`, tampilkan indikator proses, dan batasi ukuran decode untuk deteksi bila gambar sangat besar, dengan koordinat hasil diskalakan kembali ke piksel asli.

Alasan tidak memakai flutter_fabric sebagai fondasi: kebutuhan editor ini sempit dan presisi, hanya rectangle dan lingkaran di atas satu gambar dengan koordinat piksel asli. Library canvas umum membawa model objek, toolbar, dan format serialisasi sendiri yang harus dilawan supaya cocok dengan `slotConfigs` backend. Kode sendiri lebih sedikit daripada adaptasi itu, dan tidak bergantung pada jadwal rilis library kecil. flutter_fabric tetap dicatat sebagai alternatif bila nanti editor butuh teks, stiker, dan rotasi bebas.

## Paket Flutter yang direncanakan

- `flutter_riverpod` untuk state.
- `go_router` untuk routing dan guard.
- `dio` untuk HTTP, multipart upload, dan interceptor.
- `flutter_secure_storage` untuk token JWT.
- `camera` untuk kamera device Android dan iOS.
- `image` untuk decode piksel, flood fill, crop, composite, dan encode PNG.
- `cached_network_image` untuk thumbnail template dan galeri.
- `qr_flutter` untuk menggambar QR hasil.
- `gal` atau `image_gallery_saver_plus` untuk simpan hasil ke galeri device, dipilih saat implementasi berdasarkan dukungan Android dan iOS terbaru.
- `permission_handler` hanya bila package kamera dan galeri tidak cukup menangani izin.

Versi persis dikunci di `pubspec.lock` saat scaffold, bukan ditulis di note ini supaya tidak basi.

## Yang sengaja tidak diporting

- Kamera Canon dan `useCanonBridge.js`.
- Halaman `/test` dan komponen sisa template Vue seperti HelloWorld dan TheWelcome.
- Data dummy JSON di `frontend/src/config/DataSource/`, semua data datang dari API.
- Pembayaran. Backend belum punya endpoint pembayaran, jadi paket hanya ditampilkan.
- ChatWidget, kecuali nanti diputuskan lain. Di web komponen itu ada di folder photobooth, tapi bukan bagian alur foto.
