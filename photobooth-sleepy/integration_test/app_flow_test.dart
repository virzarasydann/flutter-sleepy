import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:photobooth_sleepy/app.dart';
import 'package:photobooth_sleepy/core/network/api_client.dart';
import 'package:photobooth_sleepy/core/router/app_router.dart';
import 'package:photobooth_sleepy/core/storage/secure_token_storage.dart';
import 'package:photobooth_sleepy/core/utils/app_settings.dart';
import 'package:photobooth_sleepy/features/photobooth/repositories/photo_camera.dart';
import 'package:photobooth_sleepy/features/photobooth/repositories/result_io.dart';
import 'package:photobooth_sleepy/shared/widgets/network_thumbnail.dart';

import '../test/helpers/fake_api.dart';

Uint8List solidPng(int width, int height, int r, int g, int b) {
  final image = img.Image(width: width, height: height, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(r, g, b, 255));
  return img.encodePng(image);
}

class PngPhotoCamera implements PhotoCamera {
  int shots = 0;

  @override
  Future<List<CameraLens>> availableLenses() async => const [CameraLens.front, CameraLens.back];

  @override
  Future<void> open(CameraLens lens) async {}

  @override
  double get previewAspectRatio => 3 / 4;

  @override
  Widget buildPreview() => const ColoredBox(key: Key('fake-camera-preview'), color: Colors.black);

  @override
  Future<Uint8List> takePicture() async {
    shots++;
    return solidPng(120, 160, 40 * shots, 120, 200);
  }

  @override
  Future<void> close() async {}
}

const templateId = '3f1c2a7e-8b4d-4c1a-9e2f-5a6b7c8d9e01';

final templateJson = {
  'id': templateId,
  'name': 'Strip Klasik',
  'description': 'Dua foto dalam satu strip',
  'backgroundUrl': 'uploads/templates/strip-klasik.png',
  'slot': 2,
  'slotConfigs': [
    {'slotIndex': 1, 'shape': 'rect', 'x': 30, 'y': 30, 'width': 240, 'height': 160},
    {'slotIndex': 2, 'shape': 'circle', 'x': 70, 'y': 220, 'width': 160, 'height': 160},
  ],
  'isOverlay': false,
  'status': 'published',
  'accessLevel': 'guest',
};

final userJson = {
  'id': 'u1',
  'name': 'Uji Coba',
  'email': 'uji@contoh.id',
  'role': {'id': 'r-user', 'name': 'User'},
  'isActive': true,
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('guest katalog, login User, photobooth sampai hasil, simpan galeri, logout', (tester) async {
    final api = FakeApi();
    final requests = <RequestOptions>[];
    final deviceSaves = <(Uint8List, String)>[];
    final camera = PngPhotoCamera();
    final routes = <String, (Object?, int)>{
      'GET /templates': ([templateJson], 200),
      'POST /auth/login': ({'access_token': 'jwt-user', 'user': userJson}, 201),
      'GET /auth/me': (userJson, 200),
      'GET /menus/me': (<Object>[], 200),
      'GET /galleries': (<Object>[], 200),
      'POST /galleries/upload': ({'id': 'g1', 'path': 'uploads/galleries/foto-1.png'}, 201),
    };
    api.adapter.respond = (options) {
      requests.add(options);
      final route = routes['${options.method} ${options.uri.path}'];
      return route == null
          ? jsonBody({'message': 'Cannot ${options.method} ${options.uri.path}'}, 404)
          : jsonBody(route.$1, route.$2);
    };
    List<RequestOptions> sent(String method, String path) =>
        requests.where((r) => r.method == method && r.uri.path == path).toList();

    final thumbnail = solidPng(30, 40, 21, 58, 43);
    final container = ProviderContainer(overrides: [
      secureTokenStorageProvider.overrideWithValue(api.storage),
      apiClientProvider.overrideWithValue(api.client),
      networkImageFactoryProvider.overrideWithValue((url) => MemoryImage(thumbnail)),
      templateBackgroundLoaderProvider.overrideWithValue((url) async => solidPng(300, 400, 252, 192, 70)),
      photoCameraFactoryProvider.overrideWithValue(() => camera),
      deviceGallerySaverProvider.overrideWithValue((png, name) async => deviceSaves.add((png, name))),
      appSettingsOpenerProvider.overrideWithValue(() async {}),
    ]);
    addTearDown(container.dispose);

    String location() => container.read(appRouterProvider).routerDelegate.currentConfiguration.uri.path;
    Finder bottomNav(String item) => find.byKey(Key('floating-nav-$item'));

    Future<void> pumpUntilFound(Finder finder, {Duration timeout = const Duration(seconds: 30)}) async {
      final end = DateTime.now().add(timeout);
      while (finder.evaluate().isEmpty) {
        if (DateTime.now().isAfter(end)) fail('Tidak muncul dalam ${timeout.inSeconds} detik: $finder');
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    void hideSnackBars() => tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger).first).clearSnackBars();

    Future<void> tapVisible(Finder finder) async {
      await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> shoot() async {
      await tester.tap(find.byKey(const Key('shutter-button')));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const PhotoboothSleepyApp()));
    await tester.pumpAndSettle();

    expect(location(), '/');
    await tester.tap(bottomNav('templates'));
    await tester.pumpAndSettle();
    expect(location(), '/templates');
    expect(find.text('Strip Klasik'), findsOneWidget);
    expect(sent('GET', '/templates').last.headers['Authorization'], isNull);

    await tester.tap(bottomNav('home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-login-button')));
    await tester.pumpAndSettle();
    expect(location(), '/login');
    await tester.enterText(find.byKey(const Key('login-email')), 'uji@contoh.id');
    await tester.enterText(find.byKey(const Key('login-password')), 'rahasia123');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tapVisible(find.text('Masuk Sekarang'));

    expect(sent('POST', '/auth/login').single.data, {'email': 'uji@contoh.id', 'password': 'rahasia123'});
    expect(api.storage.token, 'jwt-user');
    expect(location(), '/');

    await tester.tap(bottomNav('booth'));
    await tester.pumpAndSettle();
    expect(location(), '/photobooth');
    await pumpUntilFound(find.text('Strip Klasik'));
    expect(sent('GET', '/templates').last.headers['Authorization'], 'Bearer jwt-user');
    await tester.tap(find.text('Strip Klasik'));
    await tester.pumpAndSettle();
    expect(find.text('Slot 1 dari 2'), findsOneWidget);

    await shoot();
    expect(find.text('Slot 2 dari 2'), findsOneWidget);
    await shoot();
    expect(camera.shots, 2);
    expect(find.text('Semua slot terisi'), findsOneWidget);

    await tester.tap(find.text('Lanjut ke Hasil'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(location(), '/photobooth/result');
    await pumpUntilFound(find.byKey(const Key('result-image')));
    await tester.pumpAndSettle();

    await tapVisible(find.text('Simpan ke Galeri HP'));
    final (png, name) = deviceSaves.single;
    final saved = img.decodePng(png)!;
    expect((saved.width, saved.height), (300, 400));
    expect(name, startsWith('photobooth-strip-'));
    expect(find.text('Foto tersimpan di galeri HP.'), findsOneWidget);
    hideSnackBars();
    await tester.pumpAndSettle();

    await tapVisible(find.text('Simpan ke Galeri Akun'));
    final upload = sent('POST', '/galleries/upload').single;
    expect(upload.headers['Authorization'], 'Bearer jwt-user');
    expect((upload.data as FormData).files.single.value.filename, 'photobooth-strip.png');
    await pumpUntilFound(find.text('Tersimpan di Galeri Akun · Lihat'));

    container.read(appRouterProvider).go('/');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-profile-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-logout-button')));
    await tester.pumpAndSettle();

    expect(api.storage.token, isNull);
    expect(location(), '/');
    expect(find.byKey(const Key('home-login-button')), findsOneWidget);
  });
}
