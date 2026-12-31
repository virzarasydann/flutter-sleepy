import '../config/app_config.dart';

final _uuidV4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$', caseSensitive: false);

bool isUuidV4(String? value) => value != null && _uuidV4.hasMatch(value);

String publicResultUrl(String token, {String baseUrl = AppConfig.publicResultBaseUrl}) {
  final base = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
  return '$base/hasil/${Uri.encodeComponent(token)}';
}
