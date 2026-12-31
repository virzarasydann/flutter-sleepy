import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:photobooth_sleepy/app.dart';
import 'package:photobooth_sleepy/core/config/app_config.dart';
import 'package:photobooth_sleepy/core/network/api_client.dart';
import 'package:photobooth_sleepy/core/router/app_router.dart';
import 'package:photobooth_sleepy/core/storage/secure_token_storage.dart';
import 'package:photobooth_sleepy/core/utils/external_url.dart';
import 'package:photobooth_sleepy/features/auth/repositories/auth_repository.dart';
import 'package:photobooth_sleepy/features/auth/models/app_user.dart';
import 'package:photobooth_sleepy/features/photobooth/repositories/photo_camera.dart';
import 'package:photobooth_sleepy/features/public/ui/package_screen.dart';
import 'package:photobooth_sleepy/shared/widgets/app_shell.dart';
import 'package:photobooth_sleepy/shared/widgets/network_thumbnail.dart';

import '../helpers/fake_api.dart';
import '../helpers/fake_camera.dart';

class _BrokenImage extends ImageProvider<_BrokenImage> {
  @override
  Future<_BrokenImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_BrokenImage key, ImageDecoderCallback decode) {
    return OneFrameImageStreamCompleter(Future<ImageInfo>.error(StateError('gambar uji gagal')));
  }
}

class _FakeAuth implements AuthRepository {
  AppUser? meResult;

  @override
  Future<AppUser> me() async => meResult!;

  @override
  Future<LoginResult> login({required String email, required String password}) => throw UnimplementedError();

  @override
  Future<AppUser> register({required String name, required String email, required String password}) =>
      throw UnimplementedError();
}

Map<String, dynamic> template(String id, String name, {String access = 'user'}) => {
      'id': id,
      'name': name,
      'description': 'Deskripsi $name',
      'backgroundUrl': 'uploads/templates/$id.png',
      'slot': 2,
      'slotConfigs': [
        {'slotIndex': 1, 'shape': 'rect', 'x': 10, 'y': 10, 'width': 100, 'height': 80},
        {'slotIndex': 2, 'shape': 'circle', 'x': 10, 'y': 100, 'width': 100, 'height': 100},
      ],
      'isOverlay': false,
      'status': 'published',
      'accessLevel': access,
    };

void main() {
  late FakeApi api;
  late _FakeAuth auth;
  late List<RequestOptions> requests;
  late List<Uri> opened;
  late ProviderContainer container;

  void serve(Map<String, (Object?, int)> routes) {
    api.adapter.respond = (options) {
      requests.add(options);
      final route = routes[options.uri.path];
      return route == null ? jsonBody({'message': 'Cannot GET'}, 404) : jsonBody(route.$1, route.$2);
    };
  }

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    container = ProviderContainer.test(overrides: [
      secureTokenStorageProvider.overrideWithValue(api.storage),
      apiClientProvider.overrideWithValue(api.client),
      authRepositoryProvider.overrideWithValue(auth),
      myMenusProvider.overrideWith((ref) async => const []),
      networkImageFactoryProvider.overrideWithValue((url) => _BrokenImage()),
      photoCameraFactoryProvider.overrideWithValue(FakePhotoCamera.new),
      externalUrlOpenerProvider.overrideWithValue((uri) async {
        opened.add(uri);
        return true;
      }),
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

  setUp(() {
    api = FakeApi();
    auth = _FakeAuth();
    requests = [];
    opened = [];
  });

  group('Menu bawah', () {
    testWidgets('warna kuning mengikuti tab yang sedang dibuka', (tester) async {
      serve({'/templates': ([template('t1', 'Strip Hijau', access: 'guest')], 200)});
      await pumpApp(tester);

      final indicator = find.byKey(const Key('floating-nav-indicator'));
      void expectOn(String tab) {
        expect(indicator, findsOneWidget);
        expect(
          tester.getCenter(indicator).dx,
          moreOrLessEquals(tester.getCenter(find.byKey(Key('floating-nav-$tab'))).dx, epsilon: 0.5),
        );
      }

      expectOn('home');
      for (final tab in ['templates', 'booth', 'home']) {
        await tester.tap(find.byKey(Key('floating-nav-$tab')));
        await tester.pumpAndSettle();
        expectOn(tab);
      }
    });
  });

  group('paket', () {
    testWidgets('paket kosong menampilkan empty state', (tester) async {
      serve({'/package': ({'message': 'Tidak ada data package', 'data': []}, 200)});
      await pumpApp(tester);
      await open(tester, '/paket');

      expect(find.text('Belum ada paket'), findsOneWidget);
    });

    testWidgets('paket terisi menampilkan nama dan harga rupiah, paket nonaktif disembunyikan', (tester) async {
      serve({
        '/package': (
          {
            'message': 'ok',
            'data': [
              {'id': 'p1', 'name': 'Paket Hemat', 'description': '2 jam', 'status': 'AKTIF', 'populer': false, 'harga': 150000, 'satuan': 'per acara', 'catatan': ''},
              {'id': 'p2', 'name': 'Paket Wisuda', 'description': '4 jam', 'status': 'AKTIF', 'populer': true, 'harga': 1250000, 'satuan': 'per acara', 'catatan': 'Termasuk cetak'},
              {'id': 'p3', 'name': 'Paket Lama', 'description': '-', 'status': 'NON_AKTIF', 'populer': false, 'harga': 99000, 'satuan': 'per acara', 'catatan': ''},
            ],
          },
          200,
        ),
      });
      await pumpApp(tester);
      await open(tester, '/paket');

      expect(find.text('Paket Hemat'), findsOneWidget);
      expect(find.text('Rp 150.000'), findsOneWidget);
      expect(find.text('Paket Wisuda'), findsOneWidget);
      expect(find.text('Rp 1.250.000'), findsOneWidget);
      expect(find.text('Paling Populer'), findsOneWidget);
      expect(find.text('Paket Lama'), findsNothing);
    });

    testWidgets('server error menampilkan pesan dan tombol coba lagi', (tester) async {
      serve({'/package': ({'statusCode': 500, 'message': 'Internal server error'}, 500)});
      await pumpApp(tester);
      await open(tester, '/paket');

      expect(find.text('Terjadi kesalahan pada server. Coba lagi nanti.'), findsOneWidget);

      serve({'/package': ({'message': 'ok', 'data': []}, 200)});
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada paket'), findsOneWidget);
    });
  });

  group('paket di home', () {
    final packages = {
      'message': 'ok',
      'data': [
        {'id': 'p1', 'name': 'Paket Basic', 'description': 'Satu perangkat', 'status': 'AKTIF', 'populer': false, 'harga': 500000, 'satuan': '/ bulan', 'catatan': ''},
        {'id': 'p2', 'name': 'Paket Lama', 'description': '-', 'status': 'NON_AKTIF', 'populer': false, 'harga': 99000, 'satuan': '/ bulan', 'catatan': ''},
      ],
    };

    testWidgets('paket aktif tampil di home dan membuka halaman paket', (tester) async {
      serve({'/package': (packages, 200)});
      await pumpApp(tester);
      await tester.scrollUntilVisible(find.byKey(const Key('home-package-p1')), 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();

      expect(find.text('Paket Basic'), findsOneWidget);
      expect(find.text('Rp 500.000 / bulan', findRichText: true), findsOneWidget);
      expect(find.text('Paket Lama'), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('home-package-p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paket Basic'));
      await tester.pumpAndSettle();
      expect(find.text('Pemesanan dan pembayaran belum tersedia di aplikasi.'), findsOneWidget);
      expect(find.text('/ bulan'), findsOneWidget);
    });

    testWidgets('bagian paket disembunyikan bila kosong atau server error', (tester) async {
      serve({'/package': ({'message': 'Tidak ada data package', 'data': []}, 200)});
      await pumpApp(tester);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-packages')), findsNothing);

      serve({'/package': ({'statusCode': 500, 'message': 'Internal server error'}, 500)});
      container.invalidate(packagesProvider);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-packages')), findsNothing);
    });
  });

  group('katalog template', () {
    testWidgets('guest melihat persis daftar dari API tanpa disaring ulang', (tester) async {
      serve({
        '/templates': ([template('t1', 'Strip Klasik', access: 'guest'), template('t2', 'Polaroid Duo')], 200),
      });
      await pumpApp(tester);
      await open(tester, '/templates');

      expect(find.text('Strip Klasik'), findsOneWidget);
      expect(find.text('Polaroid Duo'), findsOneWidget);
      final request = requests.singleWhere((r) => r.uri.path == '/templates');
      expect(request.headers['Authorization'], isNull);
      expect(find.byIcon(Icons.broken_image_outlined), findsNWidgets(2));
    });

    testWidgets('guest dengan katalog kosong diajak masuk', (tester) async {
      serve({'/templates': (<Object>[], 200)});
      await pumpApp(tester);
      await open(tester, '/templates');

      expect(find.text('Belum ada template'), findsOneWidget);
      await tester.tap(find.text('Masuk untuk memakai template'));
      await tester.pumpAndSettle();
      expect(location(), '/login');
    });

    testWidgets('user login meminta katalog dengan token', (tester) async {
      api.storage.token = 'jwt-user';
      auth.meResult = AppUser(id: 'u1', name: 'Uji', email: 'uji@contoh.id', roleName: 'User');
      serve({'/templates': ([template('t2', 'Polaroid Duo')], 200)});
      await pumpApp(tester);
      await open(tester, '/templates');

      expect(find.text('Polaroid Duo'), findsOneWidget);
      final request = requests.singleWhere((r) => r.uri.path == '/templates');
      expect(request.headers['Authorization'], 'Bearer jwt-user');
    });

    testWidgets('membuka template menampilkan pratinjau dan tombol pakai', (tester) async {
      serve({'/templates': ([template('t1', 'Strip Klasik', access: 'guest')], 200)});
      await pumpApp(tester);
      await open(tester, '/templates');

      await tester.tap(find.text('Strip Klasik'));
      await tester.pumpAndSettle();
      expect(location(), '/templates/t1');
      await tester.scrollUntilVisible(find.text('Pakai Template Ini'), 200);
      expect(find.text('Deskripsi Strip Klasik'), findsOneWidget);
      expect(find.text('2 foto'), findsOneWidget);

      await tester.tap(find.text('Pakai Template Ini'));
      await tester.pumpAndSettle();
      expect(location(), '/photobooth?template=t1');
    });
  });

  group('hasil share', () {
    const token = 'tok123';
    const sharePath = '/galleries/share/$token';

    testWidgets('token kedaluwarsa (410) menampilkan pesan kedaluwarsa', (tester) async {
      serve({sharePath: ({'message': 'Tautan sudah kedaluwarsa', 'statusCode': 410}, 410)});
      await pumpApp(tester);
      await open(tester, '/hasil/$token');

      expect(find.text('Tautan foto sudah kedaluwarsa'), findsOneWidget);
    });

    testWidgets('token tidak dikenal (404) menampilkan pesan tidak ditemukan', (tester) async {
      serve({sharePath: ({'message': 'Not Found', 'statusCode': 404}, 404)});
      await pumpApp(tester);
      await open(tester, '/hasil/$token');

      expect(find.text('Tautan foto tidak ditemukan'), findsOneWidget);
    });

    testWidgets('hasil siap: pratinjau kompres, unduh memakai file asli', (tester) async {
      serve({
        sharePath: (
          {
            'hasOriginal': true,
            'hasCompressed': true,
            'originalPending': false,
            'templateName': 'Strip Klasik',
            'expiresAt': '2027-01-21T10:00:00.000Z',
            'width': 1200,
            'height': 1800,
            'originalBytes': 2516582,
            'compressedBytes': 358400,
          },
          200,
        ),
      });
      await pumpApp(tester);
      await open(tester, '/hasil/$token');

      expect(find.text('Strip Klasik'), findsOneWidget);
      expect(find.textContaining('21 Januari 2027'), findsOneWidget);
      expect(requests.last.headers['Authorization'], isNull);

      await tester.scrollUntilVisible(find.text('Unduh Foto Asli'), 200);
      await tester.tap(find.text('Unduh Foto Asli'));
      await tester.pumpAndSettle();
      expect(opened.single.toString(), '${AppConfig.apiBaseUrl}$sharePath/file?download=1');
    });

    testWidgets('file asli belum siap: tombol menunggu lalu aktif setelah diperiksa ulang', (tester) async {
      serve({
        sharePath: ({'hasOriginal': false, 'hasCompressed': true, 'originalPending': true, 'templateName': 'Strip Klasik'}, 200),
      });
      await pumpApp(tester);
      await open(tester, '/hasil/$token');

      await tester.scrollUntilVisible(find.text('Menyiapkan Foto Asli...'), 200);
      expect(find.text('Menyiapkan Foto Asli...'), findsOneWidget);
      expect(find.text('Unduh Foto Asli'), findsNothing);

      serve({
        sharePath: ({'hasOriginal': true, 'hasCompressed': true, 'originalPending': false, 'templateName': 'Strip Klasik'}, 200),
      });
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();
      expect(find.text('Unduh Foto Asli'), findsOneWidget);
    });
  });
}
