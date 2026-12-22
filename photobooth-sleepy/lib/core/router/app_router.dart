import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/session_provider.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../shared/widgets/app_shell.dart';
import '../auth/role.dart';
import 'route_paths.dart';

/// Aturan akses satu area, meniru meta `guestOnly`, `requiresAuth`, dan `roles` di router web.
/// Ini hanya untuk tampilan; keamanan sebenarnya tetap di guard backend.
class RouteAccess {
  const RouteAccess({
    this.guestOnly = false,
    this.requiresAuth = false,
    this.roles = const {},
  });

  static const public = RouteAccess();

  final bool guestOnly;
  final bool requiresAuth;

  /// Kosong berarti semua role yang lolos [requiresAuth] boleh masuk.
  final Set<Role> roles;
}

// Aturan berlaku untuk path itu dan semua path di bawahnya.
const _accessRules = <String, RouteAccess>{
  RoutePaths.login: RouteAccess(guestOnly: true),
  RoutePaths.register: RouteAccess(guestOnly: true),
  RoutePaths.gallery: RouteAccess(requiresAuth: true),
  RoutePaths.editor: RouteAccess(requiresAuth: true, roles: {Role.admin, Role.superAdmin}),
  RoutePaths.superAdmin: RouteAccess(requiresAuth: true, roles: {Role.superAdmin}),
};

RouteAccess accessFor(String path) {
  for (final rule in _accessRules.entries) {
    if (path == rule.key || path.startsWith('${rule.key}/')) return rule.value;
  }
  return RouteAccess.public;
}

const _expiredLogin = '${RoutePaths.login}?pesan=sesi-berakhir';

/// Mengembalikan lokasi tujuan redirect, atau null bila boleh lanjut.
String? guardRedirect(SessionState session, Uri uri) {
  final path = uri.path;

  // Selama token diperiksa, tahan di splash dan ingat tujuan awal (misal deep link).
  if (session.isRestoring) {
    if (path == RoutePaths.splash) return null;
    return Uri(path: RoutePaths.splash, queryParameters: {'from': uri.toString()}).toString();
  }
  if (path == RoutePaths.splash) {
    if (session.expired) return _expiredLogin;
    final from = uri.queryParameters['from'];
    // Membuka aplikasi tanpa tujuan khusus langsung ke home role.
    final noTarget = from == null || from.isEmpty || from == RoutePaths.home || from.startsWith(RoutePaths.splash);
    return noTarget ? session.role.homePath : from;
  }

  final role = session.role;
  final access = accessFor(path);
  if (access.guestOnly && role.isLoggedIn) return role.homePath;
  if (access.requiresAuth && !role.isLoggedIn) return session.expired ? _expiredLogin : RoutePaths.login;
  if (access.roles.isNotEmpty && !access.roles.contains(role)) return role.homePath;
  return null;
}

// Judul layar sementara. Tiap task berikutnya mengganti layar ini dengan layar asli.
const _pendingScreens = <String, String>{
  RoutePaths.home: 'photobooth-sleepy',
  RoutePaths.about: 'Tentang',
  RoutePaths.packages: 'Paket',
  RoutePaths.templates: 'Katalog Template',
  RoutePaths.photobooth: 'Photobooth',
  RoutePaths.sharedResult: 'Hasil Foto',
  RoutePaths.gallery: 'Galeri',
  RoutePaths.editor: 'Editor Template',
  RoutePaths.myTemplates: 'Template Saya',
  RoutePaths.superAdmin: 'Super Admin',
  RoutePaths.users: 'Manajemen Akun',
  RoutePaths.roles: 'Manajemen Role',
  RoutePaths.menus: 'Manajemen Menu',
  RoutePaths.managePackages: 'Manajemen Paket',
  RoutePaths.manageTemplates: 'Kelola Template',
  RoutePaths.historyLog: 'Riwayat Log AI',
};

/// Membuat router. [session] adalah sesi aktif; setiap kali berubah (login, logout,
/// sesi berakhir, pemulihan selesai) guard dijalankan ulang untuk halaman yang terbuka.
GoRouter createAppRouter({
  required ValueListenable<SessionState> session,
  String initialLocation = RoutePaths.home,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: session,
    redirect: (context, state) => guardRedirect(session.value, state.uri),
    routes: [
      GoRoute(path: RoutePaths.splash, builder: (context, state) => const SplashScreen()),
      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: RoutePaths.login,
            builder: (context, state) => LoginScreen(notice: state.uri.queryParameters['pesan']),
          ),
          GoRoute(path: RoutePaths.register, builder: (context, state) => const RegisterScreen()),
          for (final screen in _pendingScreens.entries)
            GoRoute(
              path: screen.key,
              builder: (context, state) => _PendingScreen(title: screen.value),
            ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const _PendingScreen(title: 'Halaman tidak ditemukan'),
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  // Jembatan Riverpod ke go_router: router mendengarkan ValueNotifier ini.
  final session = ValueNotifier(ref.read(sessionProvider));
  ref.listen(sessionProvider, (previous, next) => session.value = next);

  final router = createAppRouter(session: session);
  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});

class _PendingScreen extends StatelessWidget {
  const _PendingScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('Halaman ini dibuat di task berikutnya.')),
    );
  }
}
