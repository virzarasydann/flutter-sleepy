import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:photobooth_sleepy/app.dart';
import 'package:photobooth_sleepy/core/network/api_exception.dart';
import 'package:photobooth_sleepy/core/router/app_router.dart';
import 'package:photobooth_sleepy/core/storage/secure_token_storage.dart';
import 'package:photobooth_sleepy/features/auth/data/auth_repository.dart';
import 'package:photobooth_sleepy/features/auth/domain/app_user.dart';
import 'package:photobooth_sleepy/features/auth/presentation/session_provider.dart';
import 'package:photobooth_sleepy/features/gallery/presentation/gallery_screen.dart';
import 'package:photobooth_sleepy/features/photobooth/data/photo_camera.dart';
import 'package:photobooth_sleepy/features/templates/presentation/templates_provider.dart';
import 'package:photobooth_sleepy/shared/models/menu_item.dart';
import 'package:photobooth_sleepy/shared/widgets/app_shell.dart';

import '../helpers/fake_api.dart';
import '../helpers/fake_camera.dart';

AppUser user(String role) => AppUser(id: 'u-$role', name: 'Uji $role', email: 'uji@contoh.id', roleName: role);

class FakeAuthRepository implements AuthRepository {
  LoginResult? loginResult;
  ApiException? loginError;
  AppUser? meResult;
  ApiException? meError;
  int meCalls = 0;
  int registerCalls = 0;

  @override
  Future<LoginResult> login({required String email, required String password}) async {
    if (loginError != null) throw loginError!;
    return loginResult!;
  }

  @override
  Future<AppUser> me() async {
    meCalls++;
    if (meError != null) throw meError!;
    return meResult!;
  }

  @override
  Future<AppUser> register({required String name, required String email, required String password}) async {
    registerCalls++;
    return user('User');
  }
}

void main() {
  late FakeAuthRepository auth;
  late FakeTokenStorage storage;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester, {List<MenuItem> menus = const []}) async {
    container = ProviderContainer.test(overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      secureTokenStorageProvider.overrideWithValue(storage),
      myMenusProvider.overrideWith((ref) async => menus),
      templatesProvider.overrideWith((ref) async => []),
      galleryPhotosProvider.overrideWith((ref) async => []),
      photoCameraFactoryProvider.overrideWithValue(FakePhotoCamera.new),
    ]);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const PhotoboothSleepyApp()),
    );
    await tester.pumpAndSettle();
  }

  GoRouter router() => container.read(appRouterProvider);
  String location() => router().routerDelegate.currentConfiguration.uri.path;

  Future<void> open(WidgetTester tester, String path) async {
    router().go(path);
    await tester.pumpAndSettle();
  }

  setUp(() {
    auth = FakeAuthRepository();
    storage = FakeTokenStorage();
  });

  testWidgets('tanpa token aplikasi terbuka sebagai guest di home publik', (tester) async {
    await pumpApp(tester);

    expect(location(), '/');
    expect(auth.meCalls, 0);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('login berhasil menyimpan token dan masuk home sesuai role', (tester) async {
    auth.loginResult = LoginResult(accessToken: 'jwt-user', user: user('User'));
    await pumpApp(tester);
    await open(tester, '/login');

    await tester.enterText(find.byKey(const Key('login-email')), ' uji@contoh.id ');
    await tester.enterText(find.byKey(const Key('login-password')), 'rahasia');
    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pumpAndSettle();

    expect(storage.token, 'jwt-user');
    expect(location(), '/');
    expect(container.read(sessionProvider).role.backendName, 'User');
    expect(find.byKey(const Key('floating-bottom-nav')), findsOneWidget);
  });

  testWidgets('login Super Admin masuk ke Home Hub dengan panel Super Admin', (tester) async {
    auth.loginResult = LoginResult(accessToken: 'jwt-sa', user: user('Super Admin'));
    await pumpApp(tester);
    await open(tester, '/login');

    await tester.enterText(find.byKey(const Key('login-email')), 'sa@contoh.id');
    await tester.enterText(find.byKey(const Key('login-password')), 'rahasia');
    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pumpAndSettle();

    expect(location(), '/');
    await tester.scrollUntilVisible(
      find.text('Panel Super Admin'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Panel Super Admin'), findsOneWidget);
  });

  testWidgets('login gagal menampilkan pesan server dan tidak menyimpan token', (tester) async {
    auth.loginError = const ApiException(
      type: ApiErrorType.unauthorized,
      message: 'Email atau password salah',
      statusCode: 401,
    );
    await pumpApp(tester);
    await open(tester, '/login');

    await tester.enterText(find.byKey(const Key('login-email')), 'uji@contoh.id');
    await tester.enterText(find.byKey(const Key('login-password')), 'salah123');
    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah'), findsOneWidget);
    expect(storage.token, isNull);
    expect(location(), '/login');
  });

  testWidgets('login dengan field kosong ditolak form sebelum request', (tester) async {
    await pumpApp(tester);
    await open(tester, '/login');

    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
  });

  testWidgets('register dengan nama lebih dari 20 karakter ditolak form sebelum request', (tester) async {
    await pumpApp(tester);
    await open(tester, '/register');

    await tester.enterText(find.byKey(const Key('register-name')), 'a' * 21);
    await tester.enterText(find.byKey(const Key('register-email')), 'uji@contoh.id');
    await tester.enterText(find.byKey(const Key('register-password')), 'rahasia');
    await tester.enterText(find.byKey(const Key('register-confirm')), 'rahasia');
    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Username maksimal 20 karakter.'), findsOneWidget);
    expect(auth.registerCalls, 0);
  });

  testWidgets('register berhasil kembali ke login dengan pesan sukses', (tester) async {
    await pumpApp(tester);
    await open(tester, '/register');

    await tester.enterText(find.byKey(const Key('register-name')), 'Budi');
    await tester.enterText(find.byKey(const Key('register-email')), 'budi@contoh.id');
    await tester.enterText(find.byKey(const Key('register-password')), 'rahasia');
    await tester.enterText(find.byKey(const Key('register-confirm')), 'rahasia');
    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(auth.registerCalls, 1);
    expect(location(), '/login');
    expect(find.text('Registrasi berhasil, silakan login'), findsOneWidget);
  });

  testWidgets('token tersimpan memulihkan sesi lewat GET /auth/me', (tester) async {
    storage.token = 'jwt-lama';
    auth.meResult = user('Admin');

    await pumpApp(tester);

    expect(auth.meCalls, 1);
    expect(location(), '/');
    expect(container.read(sessionProvider).isLoggedIn, isTrue);
    expect(find.text('Kreator Template'), findsOneWidget);
  });

  testWidgets('token ditolak server mengembalikan ke login dengan pesan sesi berakhir', (tester) async {
    storage.token = 'jwt-kedaluwarsa';
    auth.meError = const ApiException(
      type: ApiErrorType.sessionExpired,
      message: ApiException.sessionExpiredMessage,
      statusCode: 401,
    );

    await pumpApp(tester);

    expect(location(), '/login');
    expect(storage.token, isNull);
    expect(find.text('Sesi berakhir, silakan login kembali'), findsOneWidget);
  });

  testWidgets('sesi berakhir di halaman wajib login kembali ke login dengan pesan', (tester) async {
    storage.token = 'jwt';
    auth.meResult = user('User');
    await pumpApp(tester);
    await open(tester, '/galeri');
    expect(location(), '/galeri');

    container.read(sessionProvider.notifier).expire();
    await tester.pumpAndSettle();

    expect(location(), '/login');
    expect(find.text('Sesi berakhir, silakan login kembali'), findsOneWidget);
  });

  testWidgets('logout menghapus token dan kembali sebagai guest', (tester) async {
    storage.token = 'jwt';
    auth.meResult = user('User');
    await pumpApp(tester);

    await container.read(sessionProvider.notifier).logout();
    await tester.pumpAndSettle();

    expect(storage.token, isNull);
    expect(container.read(sessionProvider).isLoggedIn, isFalse);
    expect(find.byKey(const Key('home-login-button')), findsOneWidget);
    expect(find.byKey(const Key('home-profile-button')), findsNothing);
  });

  testWidgets('menu dinamis dari /menus/me tampil di Home Hub, path tidak dikenal disembunyikan', (tester) async {
    storage.token = 'jwt';
    auth.meResult = user('User');
    await pumpApp(tester, menus: const [
      MenuItem(
        code: 'riwayat',
        label: 'Riwayat',
        path: '/riwayat',
        icon: 'riwayat',
        section: MenuSection.utama,
        sortOrder: 10,
        badgeText: 'Live',
      ),
      MenuItem(code: 'aneh', label: 'Fitur Aneh', path: '/fitur-baru', icon: 'menu', section: MenuSection.utama, sortOrder: 30),
    ]);

    expect(find.byKey(const Key('floating-bottom-nav')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Live'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Live'), findsOneWidget);
    expect(find.text('Fitur Aneh'), findsNothing);

    await tester.tap(find.byKey(const Key('floating-nav-gallery')));
    await tester.pumpAndSettle();
    expect(location(), '/galeri');
  });

  testWidgets('keluar dari sheet profil menghapus token dan kembali sebagai guest', (tester) async {
    storage.token = 'jwt';
    auth.meResult = user('User');
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('home-profile-button')));
    await tester.pumpAndSettle();
    expect(find.text('Uji User'), findsOneWidget);
    expect(find.text('Member Studio'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile-logout-button')));
    await tester.pumpAndSettle();

    expect(storage.token, isNull);
    expect(location(), '/');
    expect(find.byKey(const Key('home-login-button')), findsOneWidget);
  });

  testWidgets('guest mengetuk tab galeri di floating nav diajak masuk lalu pindah ke login', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('floating-nav-gallery')));
    await tester.pumpAndSettle();
    expect(find.text('Galeri Foto Akun'), findsOneWidget);

    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle();
    expect(location(), '/login');
  });
}
