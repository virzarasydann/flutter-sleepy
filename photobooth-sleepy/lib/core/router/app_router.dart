import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/ui/login_screen.dart';
import '../../features/auth/ui/register_screen.dart';
import '../../features/auth/ui/session_provider.dart';
import '../../features/auth/ui/splash_screen.dart';
import '../../features/editor/ui/editor_screen.dart';
import '../../features/editor/ui/manage_templates_screen.dart';
import '../../features/editor/ui/my_templates_screen.dart';
import '../../features/gallery/ui/gallery_screen.dart';
import '../../features/photobooth/ui/photobooth_screen.dart';
import '../../features/photobooth/ui/result_screen.dart';
import '../../features/public/ui/about_screen.dart';
import '../../features/public/ui/home_screen.dart';
import '../../features/public/ui/package_screen.dart';
import '../../features/share/ui/shared_result_screen.dart';
import '../../features/super_admin/ui/history_log_screen.dart';
import '../../features/super_admin/ui/menus_screen.dart';
import '../../features/super_admin/ui/packages_screen.dart';
import '../../features/super_admin/ui/roles_screen.dart';
import '../../features/super_admin/ui/super_admin_home_screen.dart';
import '../../features/super_admin/ui/users_screen.dart';
import '../../features/templates/models/template.dart';
import '../../features/templates/ui/template_catalog_screen.dart';
import '../../features/templates/ui/template_preview_screen.dart';
import '../../shared/widgets/app_shell.dart';
import '../auth/role.dart';
import 'route_paths.dart';

class RouteAccess {
  const RouteAccess({
    this.guestOnly = false,
    this.requiresAuth = false,
    this.roles = const {},
  });

  static const public = RouteAccess();

  final bool guestOnly;
  final bool requiresAuth;

  final Set<Role> roles;
}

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

String? guardRedirect(SessionState session, Uri uri) {
  final path = uri.path;

  if (session.isRestoring) {
    if (path == RoutePaths.splash) return null;
    return Uri(path: RoutePaths.splash, queryParameters: {'from': uri.toString()}).toString();
  }
  if (path == RoutePaths.splash) {
    if (session.expired) return _expiredLogin;
    final from = uri.queryParameters['from'];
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
          GoRoute(
            path: RoutePaths.sharedResult,
            builder: (context, state) => SharedResultScreen(token: state.pathParameters['token']!),
          ),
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

String _child(String path) => path.substring(RoutePaths.superAdmin.length + 1);

final appRouterProvider = Provider<GoRouter>((ref) {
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
