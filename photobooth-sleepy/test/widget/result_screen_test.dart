import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:photobooth_sleepy/app.dart';
import 'package:photobooth_sleepy/core/network/api_client.dart';
import 'package:photobooth_sleepy/core/router/app_router.dart';
import 'package:photobooth_sleepy/core/storage/secure_token_storage.dart';
import 'package:photobooth_sleepy/core/utils/app_settings.dart';
import 'package:photobooth_sleepy/features/auth/repositories/auth_repository.dart';
import 'package:photobooth_sleepy/features/auth/models/app_user.dart';
import 'package:photobooth_sleepy/features/photobooth/repositories/photo_camera.dart';
import 'package:photobooth_sleepy/features/photobooth/repositories/result_io.dart';
import 'package:photobooth_sleepy/features/photobooth/models/composite_photo.dart';
import 'package:photobooth_sleepy/features/photobooth/ui/capture_session_provider.dart';
import 'package:photobooth_sleepy/features/photobooth/ui/result_providers.dart';
import 'package:photobooth_sleepy/features/templates/models/slot_config.dart';
import 'package:photobooth_sleepy/features/templates/models/template.dart';
import 'package:photobooth_sleepy/shared/widgets/app_shell.dart';
import 'package:photobooth_sleepy/shared/widgets/network_thumbnail.dart';

import '../helpers/fake_api.dart';
import '../helpers/fake_camera.dart';

const templateUuid = '3f1c2a7e-8b4d-4c1a-9e2f-5a6b7c8d9e01';

class _FakeAuth implements AuthRepository {
  @override
  Future<AppUser> me() async => AppUser(id: 'u1', name: 'Uji', email: 'uji@contoh.id', roleName: 'User');

  @override
  Future<LoginResult> login({required String email, required String password}) => throw UnimplementedError();

  @override
  Future<AppUser> register({required String name, required String email, required String password}) =>
      throw UnimplementedError();
}

/// Hasil composite kecil yang dibuat langsung, tanpa isolate.
ResultFiles sampleFiles() {
  Uint8List solid(int w, int h, int r, int g, int b) {
    final image = img.Image(width: w, height: h, numChannels: 4);
    img.fill(image, color: img.ColorRgba8(r, g, b, 255));
    return img.encodePng(image);
  }

  final png = composeTemplatePng(
    background: solid(30, 40, 255, 0, 0),
    slots: const [SlotConfig(slotIndex: 1, shape: SlotShape.rect, x: 5, y: 5, width: 20, height: 20)],
    photos: [solid(10, 10, 0, 0, 255)],
    isOverlay: false,
  );
  return ResultFiles(png: png, jpg: encodeShareJpeg(png), width: 30, height: 40);
}

PhotoboothTemplate uuidTemplate() => const PhotoboothTemplate(
      id: templateUuid,
      name: 'Strip Klasik',
      description: '',
      backgroundUrl: '',
      slot: 1,
      slotConfigs: [SlotConfig(slotIndex: 1, shape: SlotShape.rect, x: 5, y: 5, width: 20, height: 20)],
      isOverlay: false,
      status: TemplateStatus.published,
      accessLevel: TemplateAccess.guest,
    );

void main() {
  late FakeApi api;
  late List<RequestOptions> requests;
  late Map<String, (Object?, int)> routes;
  late List<(Uint8List, String)> deviceSaves;
  late DeviceSaveFailure? deviceSaveError;
  late int settingsCalls;
  late ResultFiles? files;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    container = ProviderContainer.test(overrides: [
      secureTokenStorageProvider.overrideWithValue(api.storage),
      apiClientProvider.overrideWithValue(api.client),
      authRepositoryProvider.overrideWithValue(_FakeAuth()),
      myMenusProvider.overrideWith((ref) async => const []),
      networkImageFactoryProvider.overrideWithValue((url) => MemoryImage(Uint8List(0))),
      photoCameraFactoryProvider.overrideWithValue(FakePhotoCamera.new),
      compositeResultProvider.overrideWith((ref) async => files),
      deviceGallerySaverProvider.overrideWithValue((png, name) async {
        if (deviceSaveError != null) throw deviceSaveError!;
        deviceSaves.add((png, name));
      }),
      appSettingsOpenerProvider.overrideWithValue(() async => settingsCalls++),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const PhotoboothSleepyApp()));
    await tester.pumpAndSettle();
  }

  GoRouter router() => container.read(appRouterProvider);

  // Daftar utama halaman; SelectableText URL QR punya Scrollable sendiri.
  final mainList = find.byType(Scrollable).first;

  Future<void> open(WidgetTester tester, String path) async {
    router().go(path);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(find.text(text), 200, scrollable: mainList);
    // Pastikan terlihat penuh; bila hanya terpotong di tepi, ketukan bisa jatuh ke navigasi bawah.
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  List<RequestOptions> sent(String method, String path) =>
      requests.where((r) => r.method == method && r.uri.path == path).toList();

  setUp(() {
    api = FakeApi();
    requests = [];
    deviceSaves = [];
    deviceSaveError = null;
    settingsCalls = 0;
    files = sampleFiles();
    routes = {
      'POST /galleries/share': (
        {
          'token': 'tok123',
          'uploadSecret': 'rahasia',
          'originalReady': false,
          'expiresAt': '2027-01-21T10:00:00.000Z',
          'width': 30,
          'height': 40,
        },
        201,
      ),
      'POST /galleries/share/tok123/original': ({'originalReady': true}, 201),
      'POST /galleries/upload': ({'id': 'g1', 'path': 'uploads/galleries/foto-1.png'}, 201),
    };
    api.adapter.respond = (options) {
      requests.add(options);
      final route = routes['${options.method} ${options.uri.path}'];
      return route == null ? jsonBody({'message': 'Cannot ${options.method}'}, 404) : jsonBody(route.$1, route.$2);
    };
  });

  testWidgets('tanpa sesi lengkap layar hasil mengajak kembali ke photobooth', (tester) async {
    files = null;
    await pumpApp(tester);
    await open(tester, '/photobooth/result');

    expect(find.text('Belum ada foto untuk disusun'), findsOneWidget);
  });

  testWidgets('simpan ke galeri HP memakai PNG hasil', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth/result');

    expect(find.byKey(const Key('result-image')), findsOneWidget);
    await tapText(tester, 'Simpan ke Galeri HP');
    expect(deviceSaves.single.$1, files!.png);
    expect(deviceSaves.single.$2, startsWith('photobooth-strip-'));
    expect(find.text('Foto tersimpan di galeri HP.'), findsOneWidget);
  });

  testWidgets('izin galeri ditolak menawarkan tombol ke pengaturan', (tester) async {
    deviceSaveError = const DeviceSaveFailure(DeviceSaveFailureKind.permissionDenied, 'Izin menyimpan ke galeri ditolak.');
    await pumpApp(tester);
    await open(tester, '/photobooth/result');

    await tapText(tester, 'Simpan ke Galeri HP');
    expect(find.text('Izin menyimpan ke galeri ditolak.'), findsOneWidget);
    await tester.tap(find.text('Pengaturan'));
    await tester.pump();
    expect(settingsCalls, 1);
  });

  testWidgets('QR: upload JPG, QR berisi URL hasil publik, lalu PNG asli dengan secret', (tester) async {
    await pumpApp(tester);
    container.read(captureSessionProvider.notifier).start(uuidTemplate());
    await open(tester, '/photobooth/result');

    await tapText(tester, 'Buat Kode QR');

    final share = sent('POST', '/galleries/share').single;
    final form = share.data as FormData;
    expect(form.files.single.key, 'file');
    expect(form.files.single.value.filename, 'photobooth-strip.jpg');
    expect(form.files.single.value.contentType.toString(), 'image/jpeg');
    expect(Map.fromEntries(form.fields)['idTemplates'], templateUuid);

    final original = sent('POST', '/galleries/share/tok123/original').single;
    expect(original.headers['x-share-upload-secret'], 'rahasia');
    expect(original.headers['Authorization'], isNull);
    expect((original.data as FormData).files.single.value.filename, 'photobooth-strip.png');

    expect(find.byKey(const Key('share-qr')), findsOneWidget);
    expect(find.text('https://prithalize.my.id/hasil/tok123'), findsOneWidget);
    expect(find.text('Berlaku sampai 21 Januari 2027'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('File asli siap diunduh dari halaman hasil.'), 200, scrollable: mainList);
  });

  testWidgets('file asli gagal: QR tetap ada dan retry hanya mengunggah file asli', (tester) async {
    routes['POST /galleries/share/tok123/original'] = ({'message': 'Internal server error'}, 500);
    await pumpApp(tester);
    await open(tester, '/photobooth/result');

    await tapText(tester, 'Buat Kode QR');
    expect(find.byKey(const Key('share-qr')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Unggah File Asli Lagi'), 200, scrollable: mainList);
    expect(find.textContaining('File asli gagal diunggah.'), findsOneWidget);

    routes['POST /galleries/share/tok123/original'] = ({'originalReady': true}, 201);
    await tapText(tester, 'Unggah File Asli Lagi');
    expect(sent('POST', '/galleries/share'), hasLength(1));
    expect(sent('POST', '/galleries/share/tok123/original'), hasLength(2));
    expect(find.text('File asli siap diunduh dari halaman hasil.'), findsOneWidget);
  });

  testWidgets('upload share gagal menampilkan pesan dan bisa dicoba lagi', (tester) async {
    routes['POST /galleries/share'] = ({'message': 'Format gambar tidak didukung'}, 400);
    await pumpApp(tester);
    await open(tester, '/photobooth/result');

    await tapText(tester, 'Buat Kode QR');
    expect(find.text('Format gambar tidak didukung'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(find.byKey(const Key('share-qr')), findsNothing);
  });

  testWidgets('guest tidak melihat tombol simpan ke galeri akun', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth/result');

    await tester.scrollUntilVisible(find.text('Foto Lagi'), 200, scrollable: mainList);
    expect(find.text('Simpan ke Galeri Akun'), findsNothing);
  });

  testWidgets('user login menyimpan PNG hasil ke galeri akun', (tester) async {
    api.storage.token = 'jwt-user';
    routes['GET /galleries'] = ([], 200);
    await pumpApp(tester);
    await open(tester, '/photobooth/result');

    await tapText(tester, 'Simpan ke Galeri Akun');
    final upload = sent('POST', '/galleries/upload').single;
    expect(upload.headers['Authorization'], 'Bearer jwt-user');
    expect((upload.data as FormData).files.single.value.filename, 'photobooth-strip.png');
    expect(find.text('Tersimpan di Galeri Akun · Lihat'), findsOneWidget);
  });

  group('galeri akun', () {
    setUp(() => api.storage.token = 'jwt-user');

    testWidgets('galeri kosong menampilkan ajakan photobooth', (tester) async {
      routes['GET /galleries'] = ([], 200);
      await pumpApp(tester);
      await open(tester, '/galeri');

      expect(find.text('Belum ada foto'), findsOneWidget);
    });

    testWidgets('foto bisa dihapus setelah konfirmasi', (tester) async {
      routes['GET /galleries'] = (
        [
          {'id': 'g1', 'path': 'uploads/galleries/foto-1.png', 'createdAt': '2026-12-20T10:00:00.000Z'},
          {'id': 'g2', 'path': 'uploads/galleries/foto-2.png', 'createdAt': '2026-12-21T10:00:00.000Z'},
        ],
        200,
      );
      routes['DELETE /galleries/g1'] = ({'id': 'g1'}, 200);
      await pumpApp(tester);
      await open(tester, '/galeri');

      expect(find.byKey(const Key('gallery-photo-g1')), findsOneWidget);
      expect(find.byKey(const Key('gallery-photo-g2')), findsOneWidget);

      await tester.tap(find.byKey(const Key('gallery-photo-g1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus Foto'));
      await tester.pumpAndSettle();

      routes['GET /galleries'] = (
        [
          {'id': 'g2', 'path': 'uploads/galleries/foto-2.png', 'createdAt': '2026-12-21T10:00:00.000Z'},
        ],
        200,
      );
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(sent('DELETE', '/galleries/g1'), hasLength(1));
      expect(find.text('Foto dihapus.'), findsOneWidget);
      expect(find.byKey(const Key('gallery-photo-g1')), findsNothing);
      expect(find.byKey(const Key('gallery-photo-g2')), findsOneWidget);
    });
  });
}
