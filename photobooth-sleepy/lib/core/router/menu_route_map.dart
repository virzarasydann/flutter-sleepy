import 'package:flutter/material.dart';

import '../../shared/models/menu_item.dart';
import 'route_paths.dart';

const _webPathToRoute = <String, String>{
  '/': RoutePaths.home,
  '/about': RoutePaths.about,
  '/paket-view': RoutePaths.packages,
  '/photobooth/guest': RoutePaths.photobooth,
  '/member': RoutePaths.photobooth,
  '/user': RoutePaths.photobooth,
  '/admin': RoutePaths.photobooth,
  '/capture': RoutePaths.photobooth,
  '/galeri': RoutePaths.gallery,
  '/editor': RoutePaths.editor,
  '/superadmin': RoutePaths.superAdmin,
  '/role': RoutePaths.roles,
  '/manajemen-akun': RoutePaths.users,
  '/manajemen-menu': RoutePaths.menus,
  '/management-paket': RoutePaths.managePackages,
  '/riwayat': RoutePaths.historyLog,
};

String? mobileRouteForWebPath(String webPath) {
  var path = webPath.trim().split('?').first;
  if (path.length > 1 && path.endsWith('/')) path = path.substring(0, path.length - 1);
  return _webPathToRoute[path];
}

IconData iconForMenu(String icon) {
  return switch (icon) {
    'camera' => Icons.photo_camera_outlined,
    'galeri' => Icons.photo_outlined,
    'editor' => Icons.layers_outlined,
    'paket' => Icons.inventory_2_outlined,
    'akun' => Icons.group_outlined,
    'role' => Icons.key_outlined,
    'riwayat' => Icons.schedule,
    'menu' => Icons.menu,
    _ => Icons.grid_view_outlined,
  };
}

class NavItem {
  const NavItem({
    required this.route,
    required this.label,
    required this.icon,
    this.section = MenuSection.utama,
    this.badgeText,
    this.badgeVariant,
  });

  final String route;
  final String label;
  final IconData icon;
  final MenuSection section;
  final String? badgeText;

  final String? badgeVariant;
}

List<NavItem> navItemsFromMenus(List<MenuItem> menus) {
  final sorted = [...menus.where((menu) => menu.isActive)]..sort((a, b) {
      final bySection = a.section.index.compareTo(b.section.index);
      return bySection != 0 ? bySection : a.sortOrder.compareTo(b.sortOrder);
    });

  final items = <NavItem>[];
  final seenRoutes = <String>{};
  for (final menu in sorted) {
    final route = mobileRouteForWebPath(menu.path);
    if (route == null) {
      debugPrint('[menu] path web belum dipetakan, disembunyikan: ${menu.path}');
      continue;
    }
    if (!seenRoutes.add(route)) continue;
    items.add(NavItem(
      route: route,
      label: menu.label,
      icon: iconForMenu(menu.icon),
      section: menu.section,
      badgeText: menu.badgeText,
      badgeVariant: menu.badgeVariant,
    ));
  }
  return items;
}
