// Gerbang QR ujung ke ujung ke API LIVE (Task 6 Step 4). Menulis satu foto share uji
// lalu mencoba menghapusnya. Hanya berjalan bila akun diberikan lewat --dart-define:
//
//   flutter test test/live/share_qr_live_test.dart \
//     --dart-define=LIVE_ADMIN_EMAIL=... --dart-define=LIVE_ADMIN_PASSWORD=...
//
// Upload share memakai token Super Admin supaya baris galerinya tercatat milik akun itu
// dan bisa dihapus lewat DELETE /galleries/:id. Backend tidak punya endpoint hapus share.
//
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 3))
library;

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:photobooth_sleepy/core/auth/role.dart';
import 'package:photobooth_sleepy/core/config/app_config.dart';
import 'package:photobooth_sleepy/core/network/api_client.dart';
import 'package:photobooth_sleepy/core/network/api_exception.dart';
import 'package:photobooth_sleepy/core/utils/share_link.dart';
import 'package:photobooth_sleepy/features/auth/repositories/auth_repository.dart';
import 'package:photobooth_sleepy/features/gallery/repositories/galleries_repository.dart';
import 'package:photobooth_sleepy/features/photobooth/models/composite_photo.dart';
import 'package:photobooth_sleepy/features/templates/models/slot_config.dart';

import '../helpers/fake_api.dart';

const _email = String.fromEnvironment('LIVE_ADMIN_EMAIL');
const _password = String.fromEnvironment('LIVE_ADMIN_PASSWORD');

// Ukuran khas supaya baris galeri uji mudah dikenali saat dibersihkan.
const _width = 301;
const _height = 451;

Uint8List _solid(int width, int height, int r, int g, int b) {
  return img.encodePng(img.fill(img.Image(width: width, height: height), color: img.ColorRgb8(r, g, b)));
}

void main() {
  test(
    'QR hasil: upload share, metadata sebagai guest, unduh compressed dan original, buka URL publik',
    () async {
      final startedAt = DateTime.now().toUtc();
      final adminStorage = FakeTokenStorage();
      final adminApi = ApiClient(tokenStorage: adminStorage);
      final guestApi = ApiClient(tokenStorage: FakeTokenStorage());
      addTearDown(adminApi.dispose);
      addTearDown(guestApi.dispose);
      final adminGalleries = GalleriesRepository(adminApi);
      final guestGalleries = GalleriesRepository(guestApi);
      final download = Dio(BaseOptions(responseType: ResponseType.bytes, validateStatus: (_) => true));
      addTearDown(download.close);

      final login = await AuthRepository(adminApi).login(email: _email, password: _password);
      expect(login.user.role, Role.superAdmin);
      await adminStorage.write(login.accessToken);

      // Foto uji buatan sendiri: background putih, satu slot biru, satu slot lingkaran hijau.
      final png = composeTemplatePng(
        background: _solid(_width, _height, 255, 255, 255),
        slots: const [
          SlotConfig(slotIndex: 1, shape: SlotShape.rect, x: 20, y: 20, width: 261, height: 180),
          SlotConfig(slotIndex: 2, shape: SlotShape.circle, x: 75, y: 240, width: 150, height: 150),
        ],
        photos: [_solid(40, 30, 0, 0, 255), _solid(30, 30, 0, 160, 0)],
        isOverlay: false,
      );
      final jpg = encodeShareJpeg(png);

      final upload = await adminGalleries.uploadShare(jpg, filename: 'photobooth-strip.jpg');
      print('[live] share uji dibuat: token=${upload.token} originalReady=${upload.originalReady} '
          'expiresAt=${upload.expiresAt?.toIso8601String()} at=${DateTime.now().toIso8601String()}');

      var cleaned = false;
      Future<void> cleanup() async {
        if (cleaned) return;
        cleaned = true;
        final rows = await adminGalleries.list();
        final candidates = rows.where((row) {
          final created = row.createdAt;
          final recent = created == null || created.isAfter(startedAt.subtract(const Duration(minutes: 5)));
          return recent && row.width == _width && row.height == _height;
        }).toList();
        print('[live] GET /galleries Super Admin: ${rows.length} baris, kandidat uji: '
            '${candidates.map((row) => '${row.id} ${row.path}').toList()}');
        if (candidates.isEmpty) {
          print('[live] PERHATIAN: baris share uji tidak ada di galeri akun, tidak bisa dihapus lewat API. '
              'Share berakhir sendiri pada ${upload.expiresAt?.toIso8601String()}.');
          return;
        }
        for (final row in candidates) {
          await adminGalleries.delete(row.id);
          print('[live] baris galeri uji dihapus: ${row.id}');
        }
        try {
          await guestGalleries.shareMetadata(upload.token);
          print('[live] PERHATIAN: metadata share masih bisa dibuka setelah baris dihapus.');
        } on ApiException catch (error) {
          print('[live] setelah dihapus, metadata share menjawab ${error.statusCode}: ${error.message}');
        }
      }

      addTearDown(() async {
        try {
          await cleanup();
        } catch (error) {
          print('[live] GAGAL membersihkan share uji token=${upload.token}: $error');
        }
      });

      if (upload.needsOriginalUpload) {
        await adminGalleries.uploadShareOriginal(
          token: upload.token,
          uploadSecret: upload.uploadSecret!,
          pngBytes: png,
        );
        print('[live] PNG asli diunggah dengan upload secret');
      }

      // Metadata dibuka sebagai guest; file asli bisa masih diproses sebentar.
      var metadata = await guestGalleries.shareMetadata(upload.token);
      for (var i = 0; i < 10 && !metadata.hasOriginal && metadata.originalPending; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        metadata = await guestGalleries.shareMetadata(upload.token);
      }
      print('[live] metadata guest: hasOriginal=${metadata.hasOriginal} hasCompressed=${metadata.hasCompressed} '
          'originalPending=${metadata.originalPending} ${metadata.width}x${metadata.height} '
          'originalBytes=${metadata.originalBytes} compressedBytes=${metadata.compressedBytes}');
      expect(metadata.hasOriginal, isTrue);

      for (final variant in ShareVariant.values) {
        final url = guestGalleries.shareFileUrl(upload.token, variant: variant, download: true);
        final response = await download.get<List<int>>(url);
        final bytes = Uint8List.fromList(response.data ?? const []);
        final decoded = img.decodeImage(bytes);
        print('[live] unduh ${variant.name} tanpa login: HTTP ${response.statusCode} '
            '${response.headers.value('content-type')} ${bytes.length} byte '
            '${decoded == null ? 'TIDAK bisa didecode' : '${decoded.width}x${decoded.height}'}');
        expect(response.statusCode, 200, reason: 'file ${variant.name} harus bisa diunduh guest');
        expect(decoded, isNotNull);
        if (variant == ShareVariant.original) {
          expect((decoded!.width, decoded.height), (_width, _height));
          // Piksel di tengah slot biru tetap biru: foto yang sama, bukan file lain.
          final pixel = decoded.getPixel(150, 100);
          expect((pixel.r, pixel.g, pixel.b), (0, 0, 255));
        }
      }

      final qrUrl = publicResultUrl(upload.token);
      final page = await download.get<List<int>>(qrUrl);
      print('[live] URL QR $qrUrl -> HTTP ${page.statusCode} ${page.headers.value('content-type')}');
      expect(page.statusCode, 200);
      print('[live] Base URL frontend dari konfigurasi: ${AppConfig.publicResultBaseUrl}');

      await cleanup();
    },
    skip: _email.isEmpty || _password.isEmpty ? 'Butuh LIVE_ADMIN_EMAIL dan LIVE_ADMIN_PASSWORD' : false,
  );
}
