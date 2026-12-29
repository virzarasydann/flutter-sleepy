/// Konfigurasi aplikasi yang dibaca saat build.
///
/// Nilai bisa diganti per flavor lewat `--dart-define`, contoh:
/// `flutter run --dart-define=API_BASE_URL=https://api-booth.prithalize.my.id`.
/// Jangan menulis URL server di kode fitur, selalu ambil dari kelas ini.
class AppConfig {
  const AppConfig._();

  /// Base URL API backend (NestJS) yang sudah berjalan online.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api-booth.prithalize.my.id',
  );

  /// Base URL halaman hasil publik di web (`/hasil/:token`), dipakai untuk isi QR.
  /// Ini domain frontend, bukan domain API.
  static const String publicResultBaseUrl = String.fromEnvironment(
    'PUBLIC_RESULT_BASE_URL',
    defaultValue: 'https://prithalize.my.id',
  );

  // mode demo log AI
  static const bool demoLogAi = bool.fromEnvironment('DEMO_LOG_AI');
}
