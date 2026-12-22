import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

/// Mengembalikan path tujuan redirect, atau null bila boleh lanjut.
String? guardRedirect(Role role, String path) {
  final access = accessFor(path);
  if (access.guestOnly && role.isLoggedIn) return role.homePath;
  if (access.requiresAuth && !role.isLoggedIn) return RoutePaths.login;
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
  RoutePaths.login: 'Masuk',
  RoutePaths.register: 'Daftar',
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

/// Membuat router. [role] adalah role aktif; setiap kali berubah (login, logout,
/// sesi berakhir) guard dijalankan ulang untuk halaman yang sedang terbuka.
GoRouter createAppRouter({
  required ValueListenable<Role> role,
  String initialLocation = RoutePaths.home,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: role,
    redirect: (context, state) => guardRedirect(role.value, state.uri.path),
    routes: [
      for (final screen in _pendingScreens.entries)
        GoRoute(
          path: screen.key,
          builder: (context, state) => _PendingScreen(title: screen.value),
        ),
    ],
    errorBuilder: (context, state) => const _PendingScreen(title: 'Halaman tidak ditemukan'),
  );
}

/// Role aktif. Sementara selalu guest; Task 3 menghubungkannya ke sesi login.
final currentRoleProvider = Provider<ValueNotifier<Role>>((ref) {
  final role = ValueNotifier(Role.guest);
  ref.onDispose(role.dispose);
  return role;
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter(role: ref.watch(currentRoleProvider));
  ref.onDispose(router.dispose);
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
