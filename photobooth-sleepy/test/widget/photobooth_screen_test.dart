import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:photobooth_sleepy/app.dart';
import 'package:photobooth_sleepy/core/network/api_client.dart';
import 'package:photobooth_sleepy/core/router/app_router.dart';
import 'package:photobooth_sleepy/core/storage/secure_token_storage.dart';
import 'package:photobooth_sleepy/core/utils/app_settings.dart';
import 'package:photobooth_sleepy/features/auth/presentation/session_provider.dart';
import 'package:photobooth_sleepy/features/photobooth/data/photo_camera.dart';
import 'package:photobooth_sleepy/features/photobooth/presentation/capture_session_provider.dart';
import 'package:photobooth_sleepy/shared/widgets/app_shell.dart';
import 'package:photobooth_sleepy/shared/widgets/network_thumbnail.dart';

import '../helpers/fake_api.dart';
import '../helpers/fake_camera.dart';

Map<String, dynamic> template(String id, String name) => {
      'id': id,
      'name': name,
      'description': '',
      'backgroundUrl': '',
      'slot': 2,
      'slotConfigs': [
        {'slotIndex': 1, 'shape': 'rect', 'x': 0, 'y': 0, 'width': 300, 'height': 400},
        {'slotIndex': 2, 'shape': 'circle', 'x': 0, 'y': 400, 'width': 300, 'height': 300},
      ],
      'isOverlay': false,
      'status': 'published',
      'accessLevel': 'guest',
    };

Uint8List bytes(int marker) => Uint8List.fromList([marker]);

void main() {
  late FakeApi api;
  late FakePhotoCamera camera;
  late int settingsCalls;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    container = ProviderContainer.test(overrides: [
      secureTokenStorageProvider.overrideWithValue(api.storage),
      apiClientProvider.overrideWithValue(api.client),
      myMenusProvider.overrideWith((ref) async => const []),
      networkImageFactoryProvider.overrideWithValue((url) => MemoryImage(Uint8List(0))),
      photoCameraFactoryProvider.overrideWithValue(() => camera),
      appSettingsOpenerProvider.overrideWithValue(() async => settingsCalls++),
    ]);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const PhotoboothSleepyApp()),
    );
    await tester.pumpAndSettle();
  }

  GoRouter router() => container.read(appRouterProvider);
  String location() => router().routerDelegate.currentConfiguration.uri.toString();

  Future<void> open(WidgetTester tester, String path) async {
    router().go(path);
    await tester.pumpAndSettle();
  }

  Future<void> shoot(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('shutter-button')));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  String? countdown(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('countdown-number'))).data;

  setUp(() {
    api = FakeApi();
    camera = FakePhotoCamera();
    settingsCalls = 0;
    api.reply([template('t1', 'Strip Klasik')]);
  });

  testWidgets('template dari query memulai sesi dengan kamera depan', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth?template=t1');

    expect(find.text('Strip Klasik'), findsOneWidget);
    expect(find.text('Slot 1 dari 2'), findsOneWidget);
    expect(find.byKey(const Key('fake-camera-preview')), findsOneWidget);
    expect(camera.opened, [CameraLens.front]);
  });

  testWidgets('countdown lalu foto masuk ke slot aktif dan slot aktif maju', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth?template=t1');

    await tester.tap(find.byKey(const Key('shutter-button')));
    await tester.pump();
    expect(countdown(tester), '3');
    await tester.pump(const Duration(seconds: 1));
    expect(countdown(tester), '2');
    expect(camera.shots, 0);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('countdown-number')), findsNothing);
    expect(container.read(captureSessionProvider)!.photoFor(1), bytes(1));
    expect(find.text('Slot 2 dari 2'), findsOneWidget);
    expect(find.text('1 / 2 terisi'), findsOneWidget);
  });

  testWidgets('retake mengganti foto slot itu saja, lalu lanjut ke hasil', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth?template=t1');

    await shoot(tester);
    await shoot(tester);
    expect(find.text('Semua slot terisi'), findsOneWidget);
    expect(find.byKey(const Key('shutter-button')), findsNothing);
    expect(find.text('Lanjut ke Hasil'), findsOneWidget);

    await tester.tap(find.byKey(const Key('slot-tile-1')));
    await tester.pumpAndSettle();
    expect(find.text('Foto ulang slot 1'), findsOneWidget);

    await shoot(tester);
    final session = container.read(captureSessionProvider)!;
    expect(session.photoFor(1), bytes(3));
    expect(session.photoFor(2), bytes(2));

    await tester.tap(find.text('Lanjut ke Hasil'));
    await tester.pumpAndSettle();
    expect(location(), '/photobooth/result');
  });

  testWidgets('timer bisa dimatikan sehingga langsung memotret', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth?template=t1');

    for (final label in ['Timer 3 dtk', 'Timer 5 dtk', 'Timer 10 dtk']) {
      await tester.tap(find.text(label));
      await tester.pump();
    }
    expect(find.text('Timer mati'), findsOneWidget);

    await tester.tap(find.byKey(const Key('shutter-button')));
    await tester.pumpAndSettle();
    expect(camera.shots, 1);
  });

  testWidgets('izin kamera ditolak menampilkan penjelasan dan tombol ke pengaturan', (tester) async {
    camera.openError = const CameraFailure(CameraFailureKind.permissionDenied, 'Izin kamera belum diberikan.');
    await pumpApp(tester);
    await open(tester, '/photobooth?template=t1');

    expect(find.text('Izin kamera ditolak'), findsOneWidget);
    await tester.tap(find.text('Buka Pengaturan'));
    await tester.pump();
    expect(settingsCalls, 1);

    camera.openError = null;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fake-camera-preview')), findsOneWidget);
  });

  testWidgets('tombol ganti kamera membuka kamera belakang', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth?template=t1');

    await tester.tap(find.byTooltip('Ganti kamera'));
    await tester.pumpAndSettle();
    expect(camera.opened, [CameraLens.front, CameraLens.back]);
  });

  testWidgets('tanpa template, user memilih dari daftar template', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth');

    expect(find.text('Pilih Template'), findsOneWidget);
    await tester.tap(find.text('Strip Klasik'));
    await tester.pumpAndSettle();
    expect(location(), '/photobooth?template=t1');
    expect(find.text('Slot 1 dari 2'), findsOneWidget);
  });

  testWidgets('foto tetap ada setelah pindah halaman, sesi login berakhir, dan app ke background', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth?template=t1');
    await shoot(tester);

    await open(tester, '/');
    await open(tester, '/photobooth');
    expect(find.text('1 / 2 terisi'), findsOneWidget);

    container.read(sessionProvider.notifier).expire();
    await tester.pumpAndSettle();
    expect(location(), '/photobooth');
    expect(find.text('1 / 2 terisi'), findsOneWidget);

    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(camera.closeCount, greaterThan(0));
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fake-camera-preview')), findsOneWidget);
    expect(container.read(captureSessionProvider)!.photoFor(1), bytes(1));
  });

  testWidgets('ganti template meminta konfirmasi lalu mengosongkan foto', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth?template=t1');
    await shoot(tester);

    await tester.tap(find.byTooltip('Ganti Template'));
    await tester.pumpAndSettle();
    expect(find.text('Foto yang sudah diambil akan dihapus.'), findsOneWidget);

    await tester.tap(find.text('Ganti'));
    await tester.pumpAndSettle();
    expect(container.read(captureSessionProvider), isNull);
    expect(location(), '/photobooth');
    expect(find.text('Pilih Template'), findsOneWidget);
  });

  testWidgets('countdown dapat dibatalkan dengan tombol batal di posisi shutter', (tester) async {
    await pumpApp(tester);
    await open(tester, '/photobooth?template=t1');

    await tester.tap(find.byKey(const Key('shutter-button')));
    await tester.pump();
    expect(countdown(tester), '3');

    await tester.tap(find.byKey(const Key('cancel-countdown-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('countdown-number')), findsNothing);
    expect(camera.shots, 0);
  });

  testWidgets('mode landscape menampilkan carousel template dan kamera 2 kolom tanpa overflow', (tester) async {
    await pumpApp(tester);
    tester.view.physicalSize = const Size(2400, 1080);
    await open(tester, '/photobooth');

    expect(find.text('Pilih Template'), findsOneWidget);
    expect(find.text('Pakai Frame Ini'), findsOneWidget);

    await tester.tap(find.text('Pakai Frame Ini'));
    await tester.pumpAndSettle();
    expect(location(), '/photobooth?template=t1');
    expect(find.byKey(const Key('fake-camera-preview')), findsOneWidget);
    expect(find.byKey(const Key('shutter-button')), findsOneWidget);
  });
}
