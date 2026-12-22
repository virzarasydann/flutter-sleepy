# photobooth-sleepy Flutter Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Membangun aplikasi mobile photobooth-sleepy dengan Flutter untuk Android (diutamakan) dan iOS, memporting semua role web-photobooth (Guest, User, Admin, Super Admin) dengan mengonsumsi API existing tanpa membuat ulang backend.

**Architecture:** Aplikasi feature-first dengan Riverpod untuk state, go_router untuk routing dan guard per role, Dio untuk HTTP. Backend NestJS dan database Neon yang sudah jalan tetap menjadi satu-satunya sumber data lewat `https://api-booth.prithalize.my.id`. Kamera memakai kamera device, editor template dibangun dengan Stack, GestureDetector, CustomPainter, dan porting flood fill deteksi slot dari web.

**Tech Stack:** Flutter, Dart, flutter_riverpod, go_router, dio, flutter_secure_storage, camera, image, cached_network_image, qr_flutter.

**Spec:** [[plan flutter/01-struktur-frontend-flutter]] dan [[plan flutter/02-struktur-backend-dan-api]]. Kedua note itu adalah spec plan ini, executor membaca ketiganya. Sumber porting adalah `~/Project/web-photobooth` di ThinkPad.

## Global Constraints

- Nama aplikasi: photobooth-sleepy. Android diutamakan, iOS dari codebase yang sama.
- Semua role diporting: Guest tanpa login, User, Admin, Super Admin. Nama role persis `Super Admin`, `Admin`, `User`.
- Backend tidak dibuat ulang, database tetap Neon. Base URL API `https://api-booth.prithalize.my.id`, dikonfigurasi per flavor, tidak ditulis menyebar di kode fitur.
- Token JWT disimpan di secure storage. Tidak ada refresh token, token berlaku 1 hari, 401 berarti hapus token dan kembali ke login.
- Kamera Canon `http://127.0.0.1:4001` diabaikan total, tidak ada kode Canon bridge di aplikasi.
- Template dan foto hasil diambil dari API dan folder uploads server, tidak dibundle ke assets.
- Koordinat slot selalu piksel asli gambar background. Skala layar hanya untuk menggambar.
- Nama user, role, dan template maksimal 20 karakter, password minimal 6 karakter, sesuai DTO backend.
- Upload gambar maksimal 50 MB, format jpg, jpeg, png, webp.
- Setiap task selesai dengan test yang lulus dan satu commit. Tidak ada task yang dianggap selesai dari tampilan saja.

## Review Focus

- Token kedaluwarsa di tengah sesi foto: foto yang sudah diambil tidak boleh hilang saat aplikasi memaksa login ulang.
- Template tanpa slotConfigs, slotConfigs kosong, atau background gagal dimuat: alur photobooth harus berhenti dengan pesan jelas, bukan crash atau kamera terbuka tanpa tujuan.
- Deteksi slot pada gambar background sangat besar: flood fill berjalan di isolate, UI tidak membeku, koordinat hasil tetap piksel asli.
- Response API yang bentuknya beda, terutama `GET /package` yang terbungkus `{ message, data }` dan daftar kosong: empty state tampil, bukan error.
- QR hasil dibuka guest sesudah 30 hari atau token salah: halaman hasil menampilkan pesan kedaluwarsa atau tidak ditemukan, bukan layar kosong.
- Izin kamera ditolak di Android dan iOS: aplikasi menjelaskan cara mengaktifkan izin, bukan menampilkan pratinjau hitam.

---

## File Structure

Struktur folder lengkap dan alasan tiap folder ada di [[plan flutter/01-struktur-frontend-flutter]]. Ringkasnya:

- `lib/core/` untuk config, network, storage, router, auth, theme, utils, errors.
- `lib/shared/widgets/` untuk komponen bersama dan app shell.
- `lib/features/public/`, `auth/`, `templates/`, `photobooth/`, `gallery/`, `share/`, `editor/`, `super_admin/`, masing-masing dengan `data/`, `domain/`, `presentation/`.
- `assets/images/`, `assets/icons/`, `assets/fonts/`, `assets/audio/` hanya untuk bawaan aplikasi.
- `test/unit/`, `test/widget/`, `integration_test/` untuk test.

---

### Task 0: Scaffold proyek dan fondasi build

**Files:**

- Create: proyek Flutter `photobooth-sleepy/` dengan target Android dan iOS
- Create: `lib/main.dart`, `lib/app.dart`
- Create: `lib/core/config/app_config.dart`
- Test: `test/widget/app_smoke_test.dart`

**Interfaces:**

- Consumes: keputusan nama aplikasi, platform, base URL API dari Global Constraints.
- Produces: `AppConfig.apiBaseUrl`, `AppConfig.publicResultBaseUrl`, aplikasi yang bisa dianalisis, ditest, dan dibuild debug Android.
- [ ] **Step 1: Buat proyek Flutter**

Run: `flutter create --org id.my.prithalize --project-name photobooth_sleepy photobooth-sleepy`
Expected: folder proyek terbentuk dengan `android/` dan `ios/`. ApplicationId dan bundle id dicatat di README proyek, diganti sebelum rilis publik bila perlu.

- [ ] **Step 2: Pasang dependensi inti**

Tambahkan flutter_riverpod, go_router, dio, flutter_secure_storage, camera, image, cached_network_image, qr_flutter. Kunci versi lewat `pubspec.lock`.
Run: `flutter pub get`
Expected: dependensi terpasang tanpa konflik versi.

- [ ] **Step 3: Tulis test asap yang gagal**

```dart
testWidgets('aplikasi membuka layar awal', (tester) async {
  await tester.pumpWidget(const ProviderScope(child: PhotoboothSleepyApp()));
  expect(find.text('photobooth-sleepy'), findsOneWidget);
});
```

Run: `flutter test test/widget/app_smoke_test.dart`
Expected: FAIL karena aplikasi belum ada.

- [ ] **Step 4: Implementasikan entry point dan konfigurasi**

`AppConfig` membaca base URL API dan base URL halaman hasil publik dari `--dart-define`, dengan nilai bawaan API live. `main.dart` menjalankan aplikasi di dalam ProviderScope, `app.dart` memasang MaterialApp.router dengan locale id_ID.
Run: `flutter test test/widget/app_smoke_test.dart`
Expected: PASS.

- [ ] **Step 5: Verifikasi fondasi**

Run: `flutter analyze && flutter test && flutter build apk --debug`
Expected: analyze bersih, test lulus, APK debug terbentuk.

- [ ] **Step 6: Commit**

```bash
git add .
git commit -m "feat: scaffold photobooth-sleepy flutter app"
```

### Task 1: Core network, secure storage, tema, dan router guard

**Files:**

- Create: `lib/core/network/api_client.dart`, `lib/core/network/api_exception.dart`
- Create: `lib/core/storage/secure_token_storage.dart`
- Create: `lib/core/auth/role.dart`
- Create: `lib/core/router/app_router.dart`
- Create: `lib/core/theme/app_theme.dart`
- Create: `lib/core/utils/asset_url.dart`
- Test: `test/unit/api_exception_test.dart`, `test/unit/asset_url_test.dart`, `test/widget/router_guard_test.dart`

**Interfaces:**

- Consumes: `AppConfig.apiBaseUrl` dari Task 0.
- Produces: `ApiClient.get/post/patch/put/delete` dengan header Authorization otomatis, `SecureTokenStorage.read/write/clear`, `enum Role { guest, user, admin, superAdmin }` dengan nama backend persis, `resolveAssetUrl(String?) -> String`, router dengan guard guestOnly, requiresAuth, dan roles.
- [ ] **Step 1: Tulis test pemetaan error dan resolver URL**

Test mengunci: pesan validasi array digabung satu kalimat, 401 menjadi sesi berakhir, `uploads/templates/a.png` menjadi URL lengkap domain API, URL https dibiarkan, nilai kosong menjadi string kosong.
Run: `flutter test test/unit/`
Expected: FAIL karena fungsi belum ada.

- [ ] **Step 2: Implementasikan ApiClient dan secure storage**

Interceptor Dio menambahkan `Authorization: Bearer` bila token ada, termasuk ke endpoint opsional seperti `GET /templates`. Endpoint publik login dan register tidak mengirim token lama. Jawaban 401 pada request bertoken menghapus token dan memberi sinyal sesi berakhir ke router.
Run: `flutter test test/unit/`
Expected: PASS.

- [ ] **Step 3: Tulis test guard router per role**

Test mengunci: guest membuka galeri diarahkan ke login, User membuka editor diarahkan ke home User, Admin membuka editor lolos, Super Admin membuka manajemen akun lolos, user login membuka login diarahkan ke home role-nya.
Run: `flutter test test/widget/router_guard_test.dart`
Expected: FAIL sebelum guard ada.

- [ ] **Step 4: Implementasikan router dan tema**

Route mengikuti pemetaan web ke mobile di spec frontend. Tema memakai warna dan tipografi Sleepy Ruben dari web, bukan tema bawaan Flutter.
Run: `flutter test test/widget/router_guard_test.dart && flutter analyze`
Expected: PASS dan analyze bersih.

- [ ] **Step 5: Commit**

```bash
git add lib/core test
git commit -m "feat: add core network storage router and theme"
```

### Task 2: Model domain dan repository semua modul API

**Files:**

- Create: `lib/features/auth/domain/app_user.dart`, `lib/features/auth/data/auth_repository.dart`
- Create: `lib/features/templates/domain/template.dart`, `lib/features/templates/domain/slot_config.dart`, `lib/features/templates/data/templates_repository.dart`
- Create: `lib/features/gallery/domain/gallery_photo.dart`, `lib/features/gallery/data/galleries_repository.dart`
- Create: `lib/features/public/domain/package_item.dart`, `lib/features/public/data/package_repository.dart`
- Create: `lib/shared/models/menu_item.dart`, `lib/features/super_admin/data/admin_repository.dart`
- Test: `test/unit/repository_parsing_test.dart`

**Interfaces:**

- Consumes: `ApiClient` dari Task 1, kontrak API lengkap di [[plan flutter/02-struktur-backend-dan-api]].
- Produces: model `AppUser`, `PhotoboothTemplate`, `SlotConfig`, `GalleryPhoto`, `PackageItem`, `MenuItem` dan repository dengan method sesuai endpoint: auth register/login/me, templates list/mine/manage/detail/create/update/delete, galleries share/metadata/upload/list/detail/update/delete, package list/detail/create/update/delete, menus me/list/create/update/setRoles/delete, users, roles, histories log AI.
- [ ] **Step 1: Tulis test parsing dari contoh response asli**

Fixture JSON meniru response backend persis, termasuk `slotConfigs`, `accessLevel`, `isOverlay`, `backgroundUrl` relatif, dan `GET /package` terbungkus `{ message, data }`. Test mengunci daftar kosong menghasilkan list kosong, bukan error.
Run: `flutter test test/unit/repository_parsing_test.dart`
Expected: FAIL karena model belum ada.

- [ ] **Step 2: Implementasikan model dan repository**

Multipart template mengirim field file `background` dan `slotConfigs` sebagai JSON string. Multipart galeri dan share memakai field file `file`. Repository tidak mengirim `idUsers` pada galeri karena pemilik diambil backend dari token.
Run: `flutter test test/unit/repository_parsing_test.dart`
Expected: PASS.

- [ ] **Step 3: Buktikan kontrak multipart ke API uji**

Dengan akun Admin uji, buat template draft lewat repository dari test integrasi atau skrip Dart, baca kembali lewat `GET /templates/mine`, lalu hapus template uji itu. Catat hasil di catatan task.
Expected: template draft terbaca dengan slotConfigs yang sama persis, lalu terhapus bersih. Bila `slotConfigs` JSON string ditolak backend, berhenti dan laporkan, jangan menebak format lain diam-diam.

- [ ] **Step 4: Commit**

```bash
git add lib/features lib/shared test
git commit -m "feat: add api models and repositories"
```

### Task 3: Auth, sesi, home per role, dan menu dinamis

**Files:**

- Create: `lib/features/auth/presentation/login_screen.dart`, `register_screen.dart`, `session_provider.dart`
- Create: `lib/shared/widgets/app_shell.dart`
- Create: `lib/core/router/menu_route_map.dart`
- Test: `test/widget/auth_flow_test.dart`, `test/unit/menu_route_map_test.dart`

**Interfaces:**

- Consumes: `AuthRepository`, `SecureTokenStorage`, guard router dari Task 1 dan 2.
- Produces: `SessionState` berisi status guest atau user dan role, layar login dan register, app shell dengan navigasi dari `GET /menus/me`, pemetaan path menu web ke route mobile.
- [ ] **Step 1: Tulis test alur auth dengan fake repository**

Test mengunci: login berhasil menyimpan token dan masuk home sesuai role, login gagal menampilkan pesan server, register dengan nama lebih dari 20 karakter ditolak form sebelum request, membuka aplikasi dengan token tersimpan memulihkan sesi lewat `GET /auth/me`, token ditolak server mengembalikan ke login.
Run: `flutter test test/widget/auth_flow_test.dart`
Expected: FAIL sebelum layar ada.

- [ ] **Step 2: Implementasikan login, register, dan pemulihan sesi**

Form memvalidasi email, nama maksimal 20, password minimal 6. Logout menghapus token dari secure storage.
Run: `flutter test test/widget/auth_flow_test.dart`
Expected: PASS.

- [ ] **Step 3: Implementasikan app shell dan menu dinamis**

Menu dari `GET /menus/me` dipetakan dari path web ke route mobile di satu tabel. Path tidak dikenal disembunyikan dan dicatat di log debug, aplikasi tidak crash. Guest mendapat navigasi publik tetap: home, photobooth, paket, login.
Run: `flutter test test/unit/menu_route_map_test.dart && flutter analyze`
Expected: PASS dan analyze bersih.

- [ ] **Step 4: Commit**

```bash
git add lib/features/auth lib/shared lib/core test
git commit -m "feat: add auth session and role navigation"
```

### Task 4: Halaman publik, paket, katalog template, dan hasil share

**Files:**

- Create: `lib/features/public/presentation/home_screen.dart`, `about_screen.dart`, `package_screen.dart`
- Create: `lib/features/templates/presentation/template_catalog_screen.dart`, `template_picker_sheet.dart`, `template_preview_screen.dart`
- Create: `lib/features/share/presentation/shared_result_screen.dart`
- Test: `test/widget/public_pages_test.dart`

**Interfaces:**

- Consumes: repository package, templates, galleries dari Task 2, sesi dari Task 3.
- Produces: home publik, daftar paket dengan empty state, katalog template sesuai hak penanya, pemilih template untuk photobooth, halaman hasil publik dari token.
- [ ] **Step 1: Tulis test halaman publik**

Test mengunci: paket kosong menampilkan empty state, paket terisi menampilkan nama dan harga rupiah, katalog guest hanya menampilkan template dari API tanpa menyaring ulang di aplikasi, token share kedaluwarsa menampilkan pesan kedaluwarsa.
Run: `flutter test test/widget/public_pages_test.dart`
Expected: FAIL sebelum halaman ada.

- [ ] **Step 2: Implementasikan halaman publik dan katalog**

Thumbnail template memakai URL hasil resolver, dengan placeholder saat gagal dimuat. Katalog tidak menyaring accessLevel sendiri, backend yang menentukan daftar.
Run: `flutter test test/widget/public_pages_test.dart`
Expected: PASS.

- [ ] **Step 3: Implementasikan halaman hasil share**

Route hasil menerima token, memuat metadata share, menampilkan varian compressed untuk pratinjau, dan tombol unduh memakai varian original. Deep link dari QR web `/hasil/:token` diarahkan ke layar ini bila aplikasi terpasang.
Run: `flutter analyze && flutter test`
Expected: analyze bersih, semua test lulus.

- [ ] **Step 4: Commit**

```bash
git add lib/features/public lib/features/templates lib/features/share test
git commit -m "feat: add public pages template catalog and shared result"
```

### Task 5: Kamera device dan capture per slot

**Files:**

- Create: `lib/features/photobooth/presentation/photobooth_screen.dart`
- Create: `lib/features/photobooth/presentation/widgets/camera_preview.dart`, `countdown_overlay.dart`, `slot_strip.dart`
- Create: `lib/features/photobooth/domain/capture_session.dart`
- Test: `test/unit/capture_session_test.dart`, `test/widget/photobooth_screen_test.dart`

**Interfaces:**

- Consumes: template terpilih dan `SlotConfig` dari Task 2 dan 4.
- Produces: `CaptureSession` berisi template, daftar foto per slotIndex, slot aktif, kemampuan retake satu slot, dan status semua slot terisi. Layar photobooth untuk guest dan member dari komponen yang sama.
- [ ] **Step 1: Tulis test sesi capture**

Test mengunci: jumlah foto yang dibutuhkan sama dengan jumlah slot, foto masuk ke slot aktif lalu slot aktif maju, retake mengganti foto slot itu saja, sesi tidak bisa lanjut ke hasil sebelum semua slot terisi, mengganti template mengosongkan foto lama.
Run: `flutter test test/unit/capture_session_test.dart`
Expected: FAIL sebelum domain ada.

- [ ] **Step 2: Implementasikan domain sesi dan layar kamera**

Kamera depan sebagai bawaan, bisa ganti kamera belakang. Aspect ratio pratinjau mengikuti slot aktif. Countdown sebelum jepret, bunyi shutter bila audio dipakai. Izin kamera ditolak menampilkan penjelasan dan tombol ke pengaturan.
Run: `flutter test test/unit/capture_session_test.dart test/widget/photobooth_screen_test.dart`
Expected: PASS.

- [ ] **Step 3: Uji di device Android asli**

Jalankan di HP Android: buka photobooth guest, ambil foto semua slot satu template, retake satu slot, putar device, kunci dan buka lagi aplikasi di tengah sesi.
Expected: pratinjau tidak terbalik membingungkan, foto hasil tidak mirror, aplikasi tidak crash, foto yang sudah diambil tetap ada. Catat model device dan hasil di catatan task.

- [ ] **Step 4: Commit**

```bash
git add lib/features/photobooth test
git commit -m "feat: add device camera capture per slot"
```

### Task 6: Composite hasil, simpan galeri, upload, dan QR

**Files:**

- Create: `lib/features/photobooth/domain/composite_photo.dart`
- Create: `lib/features/photobooth/presentation/result_screen.dart`
- Create: `lib/features/gallery/presentation/gallery_screen.dart`
- Test: `test/unit/composite_photo_test.dart`, `test/widget/result_screen_test.dart`

**Interfaces:**

- Consumes: `CaptureSession` terisi penuh dari Task 5, galleries repository dari Task 2.
- Produces: `compositePhoto(template, photos) -> Uint8List` PNG ukuran piksel asli template, layar hasil dengan simpan ke galeri device, upload share dan QR, simpan ke galeri akun untuk member, layar galeri user.
- [ ] **Step 1: Tulis test composite dengan gambar buatan**

Test memakai background dan foto warna polos ukuran kecil. Test mengunci: ukuran PNG hasil sama dengan ukuran background, piksel di dalam slot rect berasal dari foto, piksel di dalam slot circle berasal dari foto dan sudut lingkaran tetap background, template isOverlay menggambar background di atas foto, template bukan overlay menggambar foto di atas background.
Run: `flutter test test/unit/composite_photo_test.dart`
Expected: FAIL sebelum composite ada.

- [ ] **Step 2: Implementasikan composite di isolate**

Crop foto mode cover ke tiap slot, clip circle untuk slot lingkaran, gambar sesuai isOverlay, encode PNG. Pekerjaan piksel berjalan di isolate supaya UI tidak membeku.
Run: `flutter test test/unit/composite_photo_test.dart`
Expected: PASS.

- [ ] **Step 3: Implementasikan layar hasil dan galeri**

Simpan ke galeri device meminta izin yang benar di Android dan iOS. Upload share menampilkan progres, menerima token, menggambar QR ke URL hasil publik dari konfigurasi. Member bisa menyimpan hasil ke galeri akun dan melihatnya di layar galeri, termasuk hapus foto sendiri.
Run: `flutter test test/widget/result_screen_test.dart && flutter analyze`
Expected: PASS dan analyze bersih.

- [ ] **Step 4: Buktikan QR ujung ke ujung di API live**

Dengan foto uji, upload share, buka metadata token sebagai guest, unduh file varian compressed dan original, lalu buka URL QR dari browser tanpa login.
Expected: foto yang sama tampil dan bisa diunduh. Ini gerbang wajib karena tautan hasil pernah gagal di live. Bila gagal, task berhenti di sini dan kegagalan dilaporkan dengan token uji dan waktu, bukan ditutup dengan QR yang belum terbukti.

- [ ] **Step 5: Commit**

```bash
git add lib/features/photobooth lib/features/gallery test
git commit -m "feat: add photo composite gallery and qr share"
```

### Task 7: Editor template dengan deteksi slot putih dan transparan

**Files:**

- Create: `lib/features/editor/domain/slot_region_detect.dart`
- Create: `lib/features/editor/domain/editor_state.dart`
- Create: `lib/features/editor/presentation/editor_screen.dart`
- Create: `lib/features/editor/presentation/widgets/editor_canvas.dart`, `slot_handle.dart`, `slot_list_panel.dart`
- Create: `lib/features/editor/presentation/my_templates_screen.dart`, `manage_templates_screen.dart`
- Test: `test/unit/slot_region_detect_test.dart`, `test/unit/editor_state_test.dart`, `test/widget/editor_screen_test.dart`

**Interfaces:**

- Consumes: templates repository dari Task 2, aturan deteksi persis dari `slotRegionDetect.js` web.
- Produces: `detectLightOrTransparentBox(pixels, width, height, clickX, clickY) -> SlotRect?`, editor untuk Admin dan Super Admin: upload background, klik area putih atau transparan menjadi slot rectangle, tambah slot rect dan circle manual, drag, resize dengan handle, duplikat, hapus, toggle isOverlay, simpan draft atau published dengan accessLevel, daftar template saya dan pengelolaan Super Admin.
- [ ] **Step 1: Tulis test deteksi slot**

Test memakai gambar buatan di memori. Test mengunci: klik di kotak putih menghasilkan kotak pembatas yang tepat, klik di area transparan menghasilkan kotak yang tepat, klik di area berwarna ditolak, kotak lebih kecil dari 8x8 ditolak, area putih menutupi hampir seluruh gambar ditolak, klik di luar gambar ditolak.
Run: `flutter test test/unit/slot_region_detect_test.dart`
Expected: FAIL sebelum porting flood fill ada.

- [ ] **Step 2: Porting flood fill ke Dart dan jalankan di isolate**

Aturan sama persis dengan web: putih terang RGB 220 ke atas, transparan alpha di bawah 40, toleransi warna 35, flood fill 4 arah, batas ukuran sama. Decode piksel dengan package image, deteksi di isolate lewat compute.
Run: `flutter test test/unit/slot_region_detect_test.dart`
Expected: PASS.

- [ ] **Step 3: Tulis test state editor**

Test mengunci: slot hasil deteksi masuk daftar dengan slotIndex berurutan, duplikat menghasilkan ukuran sama di bawah slot asal bila muat, hapus slot merapikan slotIndex, koordinat tersimpan dalam piksel asli walaupun layar diperkecil, jumlah slot yang dikirim sama dengan isi daftar.
Run: `flutter test test/unit/editor_state_test.dart`
Expected: FAIL sebelum state ada.

- [ ] **Step 4: Implementasikan kanvas editor**

Stack berisi background fit-to-screen dan slot Positioned. Tap background saat mode deteksi aktif mengubah koordinat layar ke piksel asli lalu memanggil deteksi. Drag memindah slot, handle sudut mengubah ukuran, slot terpilih terlihat jelas. Panel daftar slot menampilkan nomor, bentuk, dan koordinat.
Run: `flutter test test/widget/editor_screen_test.dart && flutter analyze`
Expected: PASS dan analyze bersih.

- [ ] **Step 5: Implementasikan simpan dan daftar template**

Form nama maksimal 20 karakter, deskripsi, status, accessLevel, isOverlay. Simpan memakai POST untuk template baru dan PATCH untuk template lama, background hanya diupload ulang bila diganti. Admin melihat template saya, Super Admin melihat pengelolaan semua template dan bisa menghapus.
Run: `flutter test`
Expected: semua test lulus.

- [ ] **Step 6: Uji editor di device Android asli**

Upload bingkai PNG berlubang transparan dan bingkai kotak putih dari galeri HP, klik lubangnya, pastikan rectangle muncul tepat di lubang, geser dan ubah ukurannya, simpan sebagai draft, buka lagi untuk diedit, lalu publish dan pakai di photobooth.
Expected: slot yang disimpan sama posisinya saat dipakai photobooth. Catat device dan hasil.

- [ ] **Step 7: Commit**

```bash
git add lib/features/editor test
git commit -m "feat: add template editor with slot detection"
```

### Task 8: Super Admin lengkap

**Files:**

- Create: `lib/features/super_admin/presentation/users_screen.dart`, `roles_screen.dart`, `menus_screen.dart`, `packages_screen.dart`, `history_log_screen.dart`
- Create: `lib/features/super_admin/presentation/widgets/admin_form_sheet.dart`
- Test: `test/widget/super_admin_test.dart`

**Interfaces:**

- Consumes: admin repository dari Task 2, guard Super Admin dari Task 1.
- Produces: CRUD users dengan assign role Admin atau User dan status aktif, CRUD roles, CRUD menus dengan assign role, CRUD package, daftar dan detail histories log AI.
- [ ] **Step 1: Tulis test layar Super Admin**

Test dengan fake repository mengunci: daftar user tampil tanpa password, mengubah role user mengirim idRole yang benar, menghapus meminta konfirmasi dulu, menu bisa dihubungkan ke role, paket harga negatif ditolak form, log AI hanya tampil untuk Super Admin.
Run: `flutter test test/widget/super_admin_test.dart`
Expected: FAIL sebelum layar ada.

- [ ] **Step 2: Implementasikan kelima layar pengelolaan**

Pola sama untuk semua: daftar dengan pencarian, tambah dan edit lewat form sheet, hapus dengan konfirmasi, pesan error server ditampilkan apa adanya. Form menghormati batas backend, termasuk nama maksimal 20 dan section menu hanya utama, admin, superadmin.
Run: `flutter test test/widget/super_admin_test.dart && flutter analyze`
Expected: PASS dan analyze bersih.

- [ ] **Step 3: Commit**

```bash
git add lib/features/super_admin test
git commit -m "feat: add super admin management screens"
```

### Task 9: Android rilis, iOS, dan paritas akhir

**Files:**

- Modify: `android/app/src/main/AndroidManifest.xml`, konfigurasi signing Android
- Modify: `ios/Runner/Info.plist`
- Create: `integration_test/app_flow_test.dart`
- Create: `docs/parity-checklist.md` di repo aplikasi

**Interfaces:**

- Consumes: semua fitur Task 3 sampai 8.
- Produces: APK dan AAB release Android yang terpasang dan berjalan, konfigurasi iOS siap build di Mac atau CI, checklist paritas web ke mobile yang terisi hasil uji, bukan janji.
- [ ] **Step 1: Kunci izin dan identitas aplikasi**

Android: izin kamera, tanpa izin penyimpanan luas yang tidak perlu. iOS: NSCameraUsageDescription dan NSPhotoLibraryAddUsageDescription dengan kalimat bahasa Indonesia yang jelas. Ikon dan nama tampil photobooth-sleepy di kedua platform.
Run: `flutter build apk --release && flutter build appbundle --release`
Expected: APK dan AAB release terbentuk.

- [ ] **Step 2: Tulis dan jalankan integration test alur utama**

Alur: guest membuka katalog, login sebagai User, photobooth satu template sampai hasil, simpan galeri, logout. Kamera di integration test memakai fake, capture asli sudah dibuktikan manual di Task 5 dan 7.
Run: `flutter test integration_test/app_flow_test.dart`
Expected: PASS di emulator atau device Android.

- [ ] **Step 3: Isi checklist paritas per role**

Untuk Guest, User, Admin, Super Admin, centang hanya yang benar-benar diuji di device: login, menu, katalog, photobooth, hasil QR, galeri, editor, pengelolaan. Tulis yang belum teruji sebagai belum teruji, termasuk build iOS bila belum ada Mac atau CI iOS.
Expected: checklist jujur, tidak ada centang untuk yang belum dijalankan.

- [ ] **Step 4: Verifikasi akhir**

Run: `flutter analyze && flutter test`
Expected: analyze bersih, semua test lulus.

- [ ] **Step 5: Commit**

```bash
git add android ios integration_test docs
git commit -m "chore: prepare android release ios config and parity checklist"
```

---

## Urutan dan gerbang

Task dikerjakan berurutan 0 sampai 9 karena interface-nya saling bergantung. Dua gerbang tidak boleh dilewati: bukti kontrak multipart template di Task 2 Step 3, dan bukti QR ujung ke ujung di Task 6 Step 4. Bila salah satu gagal karena backend, pekerjaan berhenti di gerbang itu dan dilaporkan, bukan dilanjutkan dengan asumsi.

Data live saat plan ini ditulis, 22 Desember 2026: daftar paket live masih kosong dan belum ada template published untuk guest. Alur guest dan paket baru bisa dibuktikan penuh sesudah data itu ada, jadi menyiapkan satu template guest published dan satu paket aktif adalah pekerjaan pendamping di luar kode Flutter.

## Catatan eksekusi

- Plan ini disetujui pemilik project pada 22 Desember 2026.
- Metode eksekusi yang dipilih: **subagent-driven** (superpowers:subagent-driven-development), yaitu satu implementer subagent segar per task, review spec dan kualitas sesudah tiap task, dan review menyeluruh di akhir.
- Eksekusi **tidak dilakukan sekarang dan tidak dilakukan oleh Muse**. Pemilik project akan mengeksekusi plan ini di AI lain. Note ini adalah catatan keputusannya, supaya AI pelaksana tidak perlu menebak metode eksekusi.
- AI pelaksana membaca tiga note di folder `plan flutter` ini sebelum mulai: main plan ini, [[plan flutter/01-struktur-frontend-flutter]], dan [[plan flutter/02-struktur-backend-dan-api]].
- Keadaan saat catatan ini ditulis: belum ada kode aplikasi, folder proyek photobooth-sleepy belum dibuat di mesin mana pun. ThinkPad pemilik project punya Android SDK dan Java 17 tetapi belum ada Flutter. Sumber porting ada di `~/Project/web-photobooth` di ThinkPad, skill writing-plans dan subagent-driven-development ada di `~/.agents/skills/` di ThinkPad.
