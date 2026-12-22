import 'package:flutter/material.dart';

import '../../shared/models/menu_item.dart';
import 'route_paths.dart';

/// Satu-satunya tabel pemetaan path menu web (dari `GET /menus/me`) ke route mobile.
/// Path diambil dari router web-photobooth. Path yang tidak ada di sini disembunyikan.
const _webPathToRoute = <String, String>{
  '/': RoutePaths.home,
  '/about': RoutePaths.about,
  '/paket-view': RoutePaths.packages,
  // Semua varian photobooth web memakai satu layar photobooth di mobile.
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

/// Route mobile untuk [webPath], atau null bila path itu belum dikenal aplikasi.
String? mobileRouteForWebPath(String webPath) {
  var path = webPath.trim().split('?').first;
  if (path.length > 1 && path.endsWith('/')) path = path.substring(0, path.length - 1);
  return _webPathToRoute[path];
}

/// Ikon menu dari backend ke Material Icons, mengikuti `menuIcons` di SideBar web
/// (spesifikasi desain Bab 5.5.a).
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
    // Ikon cadangan web untuk kunci yang tidak dikenal (squares-2x2).
    _ => Icons.grid_view_outlined,
  };
}

/// Item navigasi yang siap ditampilkan app shell.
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

  /// Varian badge dari backend, misal `vip`.
  final String? badgeVariant;
}

/// Mengubah menu backend menjadi item navigasi mobile.
///
/// Menu nonaktif dan path tidak dikenal disembunyikan (dicatat di log debug),
/// dua menu ke route yang sama hanya muncul sekali, dan urutan mengikuti web:
/// per section (utama, admin, superadmin), lalu sortOrder.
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
