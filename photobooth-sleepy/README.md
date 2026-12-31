# photobooth-sleepy

Aplikasi mobile photobooth (Flutter) untuk Android dan iOS. Aplikasi ini memporting web-photobooth
dan mengambil semua data dari API online `https://api-booth.prithalize.my.id`.

## Identitas aplikasi

| Platform | ID                                   |
| -------- | ------------------------------------ |
| Android  | `id.my.prithalize.photobooth_sleepy` |
| iOS      | `id.my.prithalize.photoboothSleepy`  |

ID ini dibuat dari `flutter create --org id.my.prithalize`. Ganti sebelum rilis publik bila perlu.

## Konfigurasi URL

URL server hanya ditulis di `lib/core/config/app_config.dart` dan bisa diganti lewat `--dart-define`:

| Kunci                    | Bawaan                               | Fungsi                                     |
| ------------------------ | ------------------------------------ | ------------------------------------------ |
| `API_BASE_URL`           | `https://api-booth.prithalize.my.id` | Base URL API backend                       |
| `PUBLIC_RESULT_BASE_URL` | `https://prithalize.my.id`           | Domain halaman hasil `/hasil/:token` di QR |
| `DEMO_PAKET`             | `false`                              | `true` menampilkan data paket contoh       |

Contoh:

```bash
flutter run --dart-define=PUBLIC_RESULT_BASE_URL=https://prithalize.my.id
```

## Perintah

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```
