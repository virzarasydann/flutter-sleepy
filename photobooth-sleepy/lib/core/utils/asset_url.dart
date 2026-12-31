import '../config/app_config.dart';

String resolveAssetUrl(String? path, {String baseUrl = AppConfig.apiBaseUrl}) {
  final value = path?.trim() ?? '';
  if (value.isEmpty) return '';
  if (value.startsWith('http://') || value.startsWith('https://')) return value;

  final base = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
  final relative = value.startsWith('/') ? value.substring(1) : value;
  return '$base/$relative';
}
