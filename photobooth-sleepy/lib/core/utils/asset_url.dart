import '../config/app_config.dart';

/// Mengubah path file dari API (misal `uploads/templates/a.png`) menjadi URL lengkap.
///
/// Satu-satunya tempat logika ini ditulis; widget jangan menyusun URL sendiri.
/// URL yang sudah lengkap (http/https) dikembalikan apa adanya, nilai kosong
/// menjadi string kosong supaya widget bisa langsung menampilkan placeholder.
String resolveAssetUrl(String? path, {String baseUrl = AppConfig.apiBaseUrl}) {
  final value = path?.trim() ?? '';
  if (value.isEmpty) return '';
  if (value.startsWith('http://') || value.startsWith('https://')) return value;

  final base = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
  final relative = value.startsWith('/') ? value.substring(1) : value;
  return '$base/$relative';
}
