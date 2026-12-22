import 'package:flutter_test/flutter_test.dart';
import 'package:photobooth_sleepy/core/config/app_config.dart';
import 'package:photobooth_sleepy/core/utils/asset_url.dart';

void main() {
  group('resolveAssetUrl', () {
    test('path uploads relatif menjadi URL lengkap domain API', () {
      expect(
        resolveAssetUrl('uploads/templates/a.png'),
        '${AppConfig.apiBaseUrl}/uploads/templates/a.png',
      );
    });

    test('path relatif berawalan garis miring tidak menghasilkan garis ganda', () {
      expect(
        resolveAssetUrl('/uploads/galleries/foto-1.png'),
        '${AppConfig.apiBaseUrl}/uploads/galleries/foto-1.png',
      );
    });

    test('base URL dengan garis miring di akhir tetap rapi', () {
      expect(
        resolveAssetUrl('uploads/templates/a.png', baseUrl: 'https://contoh.test/'),
        'https://contoh.test/uploads/templates/a.png',
      );
    });

    test('URL https dan http dibiarkan', () {
      expect(
        resolveAssetUrl('https://cdn.contoh.test/a.png'),
        'https://cdn.contoh.test/a.png',
      );
      expect(
        resolveAssetUrl('http://cdn.contoh.test/a.png'),
        'http://cdn.contoh.test/a.png',
      );
    });

    test('nilai kosong menjadi string kosong', () {
      expect(resolveAssetUrl(null), '');
      expect(resolveAssetUrl(''), '');
      expect(resolveAssetUrl('   '), '');
    });
  });
}
