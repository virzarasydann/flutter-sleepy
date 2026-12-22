import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:photobooth_sleepy/core/auth/role.dart';
import 'package:photobooth_sleepy/core/router/app_router.dart';

void main() {
  late ValueNotifier<Role> role;

  Future<GoRouter> pumpRouter(WidgetTester tester, Role initialRole) async {
    role = ValueNotifier(initialRole);
    final router = createAppRouter(role: role);
    addTearDown(router.dispose);
    addTearDown(role.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    return router;
  }

  Future<String> open(WidgetTester tester, GoRouter router, String path) async {
    router.go(path);
    await tester.pumpAndSettle();
    return router.routerDelegate.currentConfiguration.uri.path;
  }

  testWidgets('guest membuka galeri diarahkan ke login', (tester) async {
    final router = await pumpRouter(tester, Role.guest);

    expect(await open(tester, router, '/galeri'), '/login');
  });

  testWidgets('guest membuka area Super Admin diarahkan ke login', (tester) async {
    final router = await pumpRouter(tester, Role.guest);

    expect(await open(tester, router, '/super-admin/users'), '/login');
  });

  testWidgets('User membuka editor diarahkan ke home User', (tester) async {
    final router = await pumpRouter(tester, Role.user);

    expect(await open(tester, router, '/editor'), Role.user.homePath);
    expect(Role.user.homePath, '/photobooth');
  });

  testWidgets('Admin membuka editor lolos', (tester) async {
    final router = await pumpRouter(tester, Role.admin);

    expect(await open(tester, router, '/editor'), '/editor');
  });

  testWidgets('Admin membuka manajemen akun diarahkan ke home Admin', (tester) async {
    final router = await pumpRouter(tester, Role.admin);

    expect(await open(tester, router, '/super-admin/users'), Role.admin.homePath);
  });

  testWidgets('Super Admin membuka manajemen akun lolos', (tester) async {
    final router = await pumpRouter(tester, Role.superAdmin);

    expect(await open(tester, router, '/super-admin/users'), '/super-admin/users');
  });

  testWidgets('user login membuka login diarahkan ke home role-nya', (tester) async {
    final router = await pumpRouter(tester, Role.user);
    expect(await open(tester, router, '/login'), '/photobooth');

    role.value = Role.superAdmin;
    expect(await open(tester, router, '/register'), '/super-admin');
  });

  testWidgets('guest tetap bisa membuka halaman hasil share dari QR', (tester) async {
    final router = await pumpRouter(tester, Role.guest);

    expect(await open(tester, router, '/hasil/token-uji'), '/hasil/token-uji');
  });

  testWidgets('sesi berakhir di halaman wajib login langsung ke login', (tester) async {
    final router = await pumpRouter(tester, Role.user);
    expect(await open(tester, router, '/galeri'), '/galeri');

    role.value = Role.guest;
    await tester.pumpAndSettle();

    expect(router.routerDelegate.currentConfiguration.uri.path, '/login');
  });

  test('nama role sama persis dengan backend', () {
    expect(Role.fromBackendName('Super Admin'), Role.superAdmin);
    expect(Role.fromBackendName('Admin'), Role.admin);
    expect(Role.fromBackendName('User'), Role.user);
    expect(Role.fromBackendName('super admin'), isNull);
    expect(Role.fromBackendName(null), isNull);
  });
}
