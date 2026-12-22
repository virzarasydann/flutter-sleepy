import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/session_provider.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/editor/presentation/editor_screen.dart';
import '../../features/editor/presentation/manage_templates_screen.dart';
import '../../features/editor/presentation/my_templates_screen.dart';
import '../../features/gallery/presentation/gallery_screen.dart';
import '../../features/photobooth/presentation/photobooth_screen.dart';
import '../../features/photobooth/presentation/result_screen.dart';
import '../../features/public/presentation/about_screen.dart';
import '../../features/public/presentation/home_screen.dart';
import '../../features/public/presentation/package_screen.dart';
import '../../features/share/presentation/shared_result_screen.dart';
import '../../features/super_admin/presentation/history_log_screen.dart';
import '../../features/super_admin/presentation/menus_screen.dart';
import '../../features/super_admin/presentation/packages_screen.dart';
import '../../features/super_admin/presentation/roles_screen.dart';
import '../../features/super_admin/presentation/super_admin_home_screen.dart';
import '../../features/super_admin/presentation/users_screen.dart';
import '../../features/templates/domain/template.dart';
import '../../features/templates/presentation/template_catalog_screen.dart';
import '../../features/templates/presentation/template_preview_screen.dart';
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
          GoRoute(path: RoutePaths.home, builder: (context, state) => const HomeScreen()),
          GoRoute(path: RoutePaths.about, builder: (context, state) => const AboutScreen()),
          GoRoute(path: RoutePaths.packages, builder: (context, state) => const PackageScreen()),
          GoRoute(
            path: RoutePaths.templates,
            builder: (context, state) => const TemplateCatalogScreen(),
            routes: [
              // Anak route katalog supaya tombol kembali di pratinjau kembali ke katalog.
              GoRoute(
                path: ':id',
                builder: (context, state) => TemplatePreviewScreen(
                  templateId: state.pathParameters['id']!,
                  initial: switch (state.extra) {
                    PhotoboothTemplate template => template,
                    _ => null,
                  },
                ),
              ),
            ],
          ),
          GoRoute(
            path: RoutePaths.photobooth,
            builder: (context, state) => PhotoboothScreen(templateId: state.uri.queryParameters['template']),
          ),
          GoRoute(path: RoutePaths.photoboothResult, builder: (context, state) => const ResultScreen()),
          GoRoute(path: RoutePaths.gallery, builder: (context, state) => const GalleryScreen()),
          GoRoute(
            path: RoutePaths.editor,
            builder: (context, state) {
              final id = state.uri.queryParameters['template'];
              return EditorScreen(
                // Template lain berarti editor baru, bukan state editor sebelumnya.
                key: ValueKey(id),
                templateId: id,
                initial: switch (state.extra) {
                  PhotoboothTemplate template when template.id == id => template,
                  _ => null,
                },
              );
            },
          ),
          GoRoute(path: RoutePaths.myTemplates, builder: (context, state) => const MyTemplatesScreen()),
          // Deep link dari QR web: https://prithalize.my.id/hasil/<token>.
          GoRoute(
            path: RoutePaths.sharedResult,
            builder: (context, state) => SharedResultScreen(token: state.pathParameters['token']!),
          ),
          // Layar pengelolaan adalah anak beranda Super Admin, jadi tombol kembali ke beranda itu.
          GoRoute(
            path: RoutePaths.superAdmin,
            builder: (context, state) => const SuperAdminHomeScreen(),
            routes: [
              GoRoute(path: _child(RoutePaths.users), builder: (context, state) => const UsersScreen()),
              GoRoute(path: _child(RoutePaths.roles), builder: (context, state) => const RolesScreen()),
              GoRoute(path: _child(RoutePaths.menus), builder: (context, state) => const MenusScreen()),
              GoRoute(path: _child(RoutePaths.managePackages), builder: (context, state) => const PackagesScreen()),
              GoRoute(
                path: _child(RoutePaths.manageTemplates),
                builder: (context, state) => const ManageTemplatesScreen(),
              ),
              GoRoute(path: _child(RoutePaths.historyLog), builder: (context, state) => const HistoryLogScreen()),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const _NotFoundScreen(),
  );
}

// '/super-admin/users' -> 'users'
String _child(String path) => path.substring(RoutePaths.superAdmin.length + 1);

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

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Halaman tidak ditemukan')),
      body: const Center(child: Text('Halaman yang kamu buka tidak tersedia.')),
    );
  }
}
