import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/api_exception.dart';
import '../../core/router/app_router.dart';
import '../../core/router/menu_route_map.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/presentation/session_provider.dart';
import '../../features/super_admin/data/admin_repository.dart';
import '../models/menu_item.dart';

/// Menu untuk role user login dari `GET /menus/me`. Guest tidak memuat menu.
final myMenusProvider = FutureProvider<List<MenuItem>>((ref) async {
  final session = ref.watch(sessionProvider);
  if (!session.isLoggedIn) return const [];
  return ref.watch(adminRepositoryProvider).myMenus();
});

/// Navigasi tetap untuk guest: home, photobooth, paket, login.
const _guestItems = [
  NavItem(route: RoutePaths.home, label: 'Beranda', icon: Icons.home_outlined),
  NavItem(route: RoutePaths.photobooth, label: 'Photobooth', icon: Icons.photo_camera_outlined),
  NavItem(route: RoutePaths.packages, label: 'Paket', icon: Icons.sell_outlined),
  NavItem(route: RoutePaths.login, label: 'Masuk', icon: Icons.login),
];

const _sectionLabels = {
  MenuSection.utama: 'Menu Utama',
  MenuSection.admin: 'Fitur Premium',
  MenuSection.superadmin: 'Super Admin',
};

/// Jumlah menu yang tampil langsung di bar bawah; sisanya ada di tab "Menu".
const _maxPrimaryItems = 3;

/// Kerangka halaman: isi halaman + navigasi bawah sesuai role.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    _listenSessionExpired(context, ref);

    if (!session.isLoggedIn) {
      return _scaffold(
        items: _guestItems,
        // Halaman daftar ikut menyorot tab "Masuk".
        selected: location == RoutePaths.register ? _guestItems.length - 1 : _indexFor(_guestItems) ?? 0,
        onSelected: (index) => context.go(_guestItems[index].route),
      );
    }

    var items = navItemsFromMenus(ref.watch(myMenusProvider).value ?? const []);
    // Menu gagal dimuat atau kosong: tetap sediakan jalan ke home role.
    if (items.isEmpty) {
      items = [NavItem(route: session.role.homePath, label: 'Beranda', icon: Icons.home_outlined)];
    }
    final primary = items.take(_maxPrimaryItems).toList();
    final menuTabIndex = primary.length;

    return _scaffold(
      items: [...primary, const NavItem(route: '', label: 'Menu', icon: Icons.menu)],
      selected: _indexFor(primary) ?? menuTabIndex,
      onSelected: (index) {
        if (index == menuTabIndex) {
          _openMenuSheet(context, ref, items);
        } else {
          context.go(primary[index].route);
        }
      },
    );
  }

  Widget _scaffold({
    required List<NavItem> items,
    required int selected,
    required ValueChanged<int> onSelected,
  }) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: onSelected,
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: item.badgeText == null
                  ? Icon(item.icon)
                  : Badge(label: Text(item.badgeText!), child: Icon(item.icon)),
              label: item.label,
            ),
        ],
      ),
    );
  }

  /// Index item yang route-nya paling cocok dengan lokasi sekarang.
  int? _indexFor(List<NavItem> items) {
    int? best;
    var bestLength = -1;
    for (var i = 0; i < items.length; i++) {
      final route = items[i].route;
      final matches = route == RoutePaths.home
          ? location == RoutePaths.home
          : location == route || location.startsWith('$route/');
      if (matches && route.length > bestLength) {
        best = i;
        bestLength = route.length;
      }
    }
    return best;
  }

  // Di halaman wajib login, guard router yang memindahkan ke login dengan pesan.
  // Di halaman publik (misal photobooth), user tetap di tempat supaya pekerjaannya
  // tidak hilang, cukup diberi tahu lewat snackbar.
  void _listenSessionExpired(BuildContext context, WidgetRef ref) {
    ref.listen(sessionProvider, (previous, next) {
      if (!next.expired || accessFor(location).requiresAuth) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(ApiException.sessionExpiredMessage)),
      );
      unawaited(Future.microtask(() => ref.read(sessionProvider.notifier).acknowledgeExpired()));
    });
  }

  void _openMenuSheet(BuildContext context, WidgetRef ref, List<NavItem> items) {
    final session = ref.read(sessionProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.mint,
                  foregroundColor: AppColors.forest,
                  child: Icon(Icons.person_outline),
                ),
                title: Text(session.user?.name ?? ''),
                subtitle: Text('${session.user?.email ?? ''} · ${session.role.label}'),
              ),
              for (final section in MenuSection.values)
                if (items.any((item) => item.section == section)) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(_sectionLabels[section]!, style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    )),
                  ),
                  for (final item in items.where((item) => item.section == section))
                    ListTile(
                      leading: Icon(item.icon, color: AppColors.forest),
                      title: Text(item.label),
                      trailing: item.badgeText == null ? null : Badge(label: Text(item.badgeText!)),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        context.go(item.route);
                      },
                    ),
                ],
              const Divider(height: 24),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.danger),
                title: const Text('Keluar', style: TextStyle(color: AppColors.danger)),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await ref.read(sessionProvider.notifier).logout();
                  if (context.mounted) context.go(RoutePaths.home);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
