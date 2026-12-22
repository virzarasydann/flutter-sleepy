# Checklist Paritas Web ke Mobile

Diisi 22 Desember 2026, di akhir Task 9.

Checklist ini mencatat apa yang **sudah dibuktikan**, bukan apa yang sudah ditulis kodenya.
Fitur yang kodenya ada tetapi belum pernah dijalankan di HP ditulis "belum diuji di device".

## Arti tanda

| Tanda | Arti |
| --- | --- |
| ✅ Device | Pemilik project menjalankannya di HP Android dan melaporkan berjalan baik. |
| 🧪 Otomatis | Dibuktikan oleh widget test atau unit test (`flutter test`), tanpa HP dan tanpa server. |
| 🌐 Live | Dibuktikan oleh test ke server live `https://api-booth.prithalize.my.id` dari komputer, bukan dari HP. |
| ⬜ Belum | Belum diuji di device. |

Catatan tentang laporan uji device:

- Laporan dari pemilik project singkat ("semua aman"). Model HP, versi Android, dan role akun yang dipakai tidak dicatat.
- Akun uji yang tersedia hanya **Super Admin**. Akun User dan Admin asli belum pernah dipakai di device.

## Ringkasan per fitur dan role

| Fitur | Guest | User | Admin | Super Admin |
| --- | --- | --- | --- | --- |
| Login dan logout | — | 🧪 ⬜ | 🧪 ⬜ | 🧪 ⬜ |
| Menu dari `GET /menus/me` | — | 🧪 ⬜ | 🧪 ⬜ | 🧪 ⬜ |
| Katalog template | 🧪 ⬜ | 🧪 ⬜ | 🧪 ⬜ | 🧪 ⬜ |
| Photobooth (kamera dan capture) | ✅ Device (Task 5) | ✅ Device (Task 5) | ⬜ | ⬜ |
| Hasil dan QR share | 🧪 🌐 ⬜ | 🧪 🌐 ⬜ | 🧪 ⬜ | 🧪 ⬜ |
| Simpan ke galeri HP | 🧪 ⬜ | 🧪 ⬜ | 🧪 ⬜ | 🧪 ⬜ |
| Galeri akun | — | 🧪 ⬜ | 🧪 ⬜ | 🧪 ⬜ |
| Editor template | — | — | 🧪 ⬜ | ✅ Device (Task 7) |
| Pengelolaan (akun, role, menu, paket, log AI) | — | — | — | 🧪 ⬜ |

Photobooth Task 5 diuji pemilik project di HP sesudah perbaikan izin kamera. Role yang dipakai tidak dicatat,
jadi kolom Guest dan User di baris itu berarti alurnya sama untuk keduanya, bukan dua uji terpisah.

## Rincian

### Login, sesi, dan menu (Task 3)

- 🧪 Login, simpan token, restore sesi, sesi berakhir (401), logout, redirect sesuai role, guard halaman.
- 🧪 Navigasi bawah dibangun dari `GET /menus/me`; menu yang path-nya tidak dikenal mobile tidak ditampilkan.
- ⬜ Login dengan akun asli di HP.

### Katalog template dan paket (Task 4)

- 🧪 Katalog menampilkan `GET /templates` apa adanya, tanpa disaring aplikasi (keputusan PM).
- 🧪 Halaman paket memakai `GET /package`.
- ⬜ Belum diuji di device.
- Data live per 22 Desember 2026: belum ada template published untuk guest dan daftar paket kosong.
  Alur guest dan paket baru bisa dibuktikan penuh sesudah data itu disiapkan di server.

### Photobooth (Task 5)

- ✅ Device: kamera terbuka, countdown, capture per slot, foto ulang slot.
- 🧪 Urutan slot, retake, ganti template, kamera gagal dibuka, izin ditolak.

### Hasil, QR, dan galeri (Task 6)

- 🧪 Composite PNG sesuai slot (persegi dan lingkaran, overlay dan non-overlay).
- 🌐 Live: upload JPG ke `POST /galleries/share`, QR berisi `https://prithalize.my.id/hasil/<token>`,
  lalu upload PNG asli dengan `x-share-upload-secret`. Data uji dihapus sesudahnya.
- 🧪 Simpan ke galeri HP (package `gal`), izin ditolak membuka pengaturan.
- 🧪 Galeri akun: daftar, simpan, hapus.
- ⬜ Belum diuji di device: QR, simpan ke galeri HP, galeri akun.
- ⬜ Deep link `https://prithalize.my.id/hasil/<token>` belum terverifikasi. Domain web belum menyediakan
  `/.well-known/assetlinks.json` (Android) dan `apple-app-site-association` (iOS), jadi link dibuka di browser
  kecuali pengguna mengaktifkan "Buka link yang didukung" secara manual.

### Editor template (Task 7)

- ✅ Device: pemilik project menguji editor dan melaporkan aman. Model HP tidak dicatat.
- 🧪 Deteksi slot otomatis (flood fill seperti web), tambah, geser, ubah ukuran, duplikat, hapus slot, simpan multipart.
- "Template Saya" memakai `GET /templates` (get all), sesuai keputusan PM selama fitur web masih berjalan.

### Pengelolaan Super Admin (Task 8)

- 🧪 Akun, role, menu, paket, kelola template, riwayat log AI.
- ⬜ Belum diuji di device.
- Di web, halaman paket dan riwayat log AI masih mockup yang membaca JSON statis. Mobile memakai API
  `/package` dan `/histories-log-ai`; bentuk respons kedua endpoint itu belum diverifikasi ke server (ditunda PM).

### Alur utama end to end (Task 9)

- Ditulis di `integration_test/app_flow_test.dart`: guest membuka katalog, login sebagai User, photobooth
  satu template sampai hasil, simpan ke galeri HP dan galeri akun, logout.
- Server diganti FakeApi dan kamera diganti kamera palsu, jadi test ini tidak menulis data live.
- ⬜ Belum dijalankan di device: saat Task 9 dikerjakan tidak ada HP Android yang tersambung dan tidak ada emulator.
  Jalankan dengan HP tersambung:

  ```bash
  flutter test integration_test/app_flow_test.dart
  ```

## Platform

### Android

- Izin akhir: `INTERNET`, `CAMERA`, `WRITE_EXTERNAL_STORAGE` dan `READ_EXTERNAL_STORAGE` hanya sampai Android 9 (API 28),
  ditambah `ACCESS_NETWORK_STATE` dari plugin. `RECORD_AUDIO` dari plugin kamera dibuang karena aplikasi tidak merekam suara.
- Nama tampil "Photobooth Sleepy" dan ikon aplikasi sendiri.
- Signing rilis membaca `android/key.properties` (tidak ikut git). Tanpa file itu, build rilis memakai kunci debug:
  boleh untuk uji, **tidak boleh** diunggah ke Play Store.
- APK dan AAB rilis: lihat hasil build di laporan Task 9.
- ⬜ APK rilis belum dipasang dan dijalankan di HP.

### iOS

- `Info.plist` berisi `NSCameraUsageDescription`, `NSPhotoLibraryAddUsageDescription`, dan `NSPhotoLibraryUsageDescription`
  dalam bahasa Indonesia. Nama tampil "Photobooth Sleepy", deployment target iOS 15.0.
- ⬜ Build iOS belum pernah dijalankan: tidak ada Mac dan tidak ada CI iOS.
