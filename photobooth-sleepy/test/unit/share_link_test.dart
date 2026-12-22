import 'package:flutter_test/flutter_test.dart';
import 'package:photobooth_sleepy/core/utils/share_link.dart';

void main() {
  test('URL QR memakai domain frontend dan path /hasil/<token>', () {
    expect(publicResultUrl('abc123'), 'https://prithalize.my.id/hasil/abc123');
    expect(publicResultUrl('abc', baseUrl: 'https://contoh.id//'), 'https://contoh.id/hasil/abc');
    expect(publicResultUrl('a/b c', baseUrl: 'https://contoh.id'), 'https://contoh.id/hasil/a%2Fb%20c');
  });

  test('idTemplates hanya dikirim untuk UUID v4, sama dengan web', () {
    expect(isUuidV4('3f1c2a7e-8b4d-4c1a-9e2f-5a6b7c8d9e01'), isTrue);
    expect(isUuidV4('3F1C2A7E-8B4D-4C1A-9E2F-5A6B7C8D9E01'), isTrue);
    expect(isUuidV4('t1'), isFalse);
    expect(isUuidV4(null), isFalse);
    // Versi selain 4 ditolak.
    expect(isUuidV4('3f1c2a7e-8b4d-1c1a-9e2f-5a6b7c8d9e01'), isFalse);
  });
}
