import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:photobooth_sleepy/core/auth/role.dart';
import 'package:photobooth_sleepy/core/router/app_router.dart';
import 'package:photobooth_sleepy/features/auth/domain/app_user.dart';
import 'package:photobooth_sleepy/features/auth/presentation/session_provider.dart';
import 'package:photobooth_sleepy/features/gallery/presentation/gallery_screen.dart';
import 'package:photobooth_sleepy/features/photobooth/data/photo_camera.dart';
import 'package:photobooth_sleepy/features/super_admin/presentation/super_admin_providers.dart';
import 'package:photobooth_sleepy/features/templates/presentation/templates_provider.dart';
import 'package:photobooth_sleepy/shared/widgets/app_shell.dart';

import '../helpers/fake_camera.dart';

SessionState sessionFor(Role role) {
  if (role == Role.guest) return const SessionState.guest();
  return SessionState.authenticated(
    AppUser(id: 'u1', name: 'Uji', email: 'uji@contoh.id', roleName: role.backendName),
  );
}

void main() {
  late ValueNotifier<SessionState> session;

  // Spinner splash berputar terus, jadi pumpAndSettle hanya dipakai di luar pemulihan sesi.
  Future<void> settle(WidgetTester tester) async {
    if (session.value.isRestoring) {
      await tester.pump();
      await tester.pump();
    } else {
      await tester.pumpAndSettle();
    }
  }

  Future<GoRouter> pumpRouter(WidgetTester tester, SessionState initial) async {
    session = ValueNotifier(initial);
    final router = createAppRouter(session: session);
    addTearDown(router.dispose);
    addTearDown(session.dispose);
    // App shell membaca sesi dan menu dari Riverpod, jadi keduanya diisi tetap.
    await tester.pumpWidget(ProviderScope(
      overrides: [
        myMenusProvider.overrideWith((ref) async => []),
        // Home User/Admin adalah photobooth: kamera dan katalog diganti versi palsu.
        templatesProvider.overrideWith((ref) async => []),
        galleryPhotosProvider.overrideWith((ref) async => []),
        // Layar Super Admin memuat data; test guard tidak boleh menghubungi server.
        usersProvider.overrideWith((ref) async => []),
        rolesProvider.overrideWith((ref) async => []),
        photoCameraFactoryProvider.overrideWithValue(FakePhotoCamera.new),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await settle(tester);
    return router;
  }

  String path(GoRouter router) => router.routerDelegate.currentConfiguration.uri.path;

  Future<String> open(WidgetTester tester, GoRouter router, String target) async {
    router.go(target);
    await settle(tester);
    return path(router);
  }

  testWidgets('guest membuka galeri diarahkan ke login', (tester) async {
    final router = await pumpRouter(tester, sessionFor(Role.guest));

    expect(await open(tester, router, '/galeri'), '/login');
  });

  testWidgets('guest membuka area Super Admin diarahkan ke login', (tester) async {
    final router = await pumpRouter(tester, sessionFor(Role.guest));

    expect(await open(tester, router, '/super-admin/users'), '/login');
  });

  testWidgets('User membuka editor diarahkan ke home User', (tester) async {
    final router = await pumpRouter(tester, sessionFor(Role.user));

    expect(await open(tester, router, '/editor'), Role.user.homePath);
    expect(Role.user.homePath, '/photobooth');
  });

  testWidgets('Admin membuka editor lolos', (tester) async {
    final router = await pumpRouter(tester, sessionFor(Role.admin));

    expect(await open(tester, router, '/editor'), '/editor');
  });

  testWidgets('Admin membuka manajemen akun diarahkan ke home Admin', (tester) async {
    final router = await pumpRouter(tester, sessionFor(Role.admin));

    expect(await open(tester, router, '/super-admin/users'), Role.admin.homePath);
  });

  testWidgets('Super Admin membuka manajemen akun lolos', (tester) async {
    final router = await pumpRouter(tester, sessionFor(Role.superAdmin));

    expect(await open(tester, router, '/super-admin/users'), '/super-admin/users');
  });

  testWidgets('user login membuka login diarahkan ke home role-nya', (tester) async {
    final router = await pumpRouter(tester, sessionFor(Role.user));
    expect(await open(tester, router, '/login'), '/photobooth');

    session.value = sessionFor(Role.superAdmin);
    expect(await open(tester, router, '/register'), '/super-admin');
  });

  testWidgets('guest tetap bisa membuka halaman hasil share dari QR', (tester) async {
    final router = await pumpRouter(tester, sessionFor(Role.guest));

    expect(await open(tester, router, '/hasil/token-uji'), '/hasil/token-uji');
  });

  testWidgets('selama sesi dipulihkan tampil splash, lalu ke home role', (tester) async {
    final router = await pumpRouter(tester, const SessionState.restoring());
    expect(path(router), '/splash');

    session.value = sessionFor(Role.admin);
    await tester.pumpAndSettle();

    expect(path(router), '/photobooth');
  });

  testWidgets('deep link yang dibuka saat pemulihan tetap dituju sesudahnya', (tester) async {
    final router = await pumpRouter(tester, const SessionState.restoring());
    expect(await open(tester, router, '/galeri'), '/splash');

    session.value = sessionFor(Role.user);
    await tester.pumpAndSettle();

    expect(path(router), '/galeri');
  });

  testWidgets('sesi berakhir di halaman wajib login langsung ke login dengan pesan', (tester) async {
    final router = await pumpRouter(tester, sessionFor(Role.user));
    expect(await open(tester, router, '/galeri'), '/galeri');

    session.value = const SessionState.guest(expired: true);
    await tester.pumpAndSettle();

    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, '/login');
    expect(uri.queryParameters['pesan'], 'sesi-berakhir');
  });

  testWidgets('sesi berakhir di halaman publik tidak memindahkan halaman', (tester) async {
    final router = await pumpRouter(tester, sessionFor(Role.user));
    expect(await open(tester, router, '/photobooth'), '/photobooth');

    session.value = const SessionState.guest(expired: true);
    await tester.pumpAndSettle();

    // Penting untuk alur foto: foto yang sudah diambil tidak hilang karena pindah layar paksa.
    expect(path(router), '/photobooth');
  });

  test('nama role sama persis dengan backend', () {
    expect(Role.fromBackendName('Super Admin'), Role.superAdmin);
    expect(Role.fromBackendName('Admin'), Role.admin);
    expect(Role.fromBackendName('User'), Role.user);
    expect(Role.fromBackendName('super admin'), isNull);
    expect(Role.fromBackendName(null), isNull);
  });
}
