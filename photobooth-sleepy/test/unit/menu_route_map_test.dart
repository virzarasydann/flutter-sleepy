import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photobooth_sleepy/core/router/menu_route_map.dart';
import 'package:photobooth_sleepy/shared/models/menu_item.dart';

MenuItem menu(
  String path, {
  String label = 'Menu',
  String icon = 'menu',
  MenuSection section = MenuSection.utama,
  int sortOrder = 0,
  bool isActive = true,
  String? badgeText,
  String? badgeVariant,
}) {
  return MenuItem(
    code: path,
    label: label,
    path: path,
    icon: icon,
    section: section,
    sortOrder: sortOrder,
    isActive: isActive,
    badgeText: badgeText,
    badgeVariant: badgeVariant,
  );
}

void main() {
  group('mobileRouteForWebPath', () {
    test('path menu web dipetakan ke route mobile', () {
      expect(mobileRouteForWebPath('/member'), '/photobooth');
      expect(mobileRouteForWebPath('/admin'), '/photobooth');
      expect(mobileRouteForWebPath('/galeri'), '/galeri');
      expect(mobileRouteForWebPath('/editor'), '/editor');
      expect(mobileRouteForWebPath('/role'), '/super-admin/roles');
      expect(mobileRouteForWebPath('/manajemen-akun'), '/super-admin/users');
      expect(mobileRouteForWebPath('/manajemen-menu'), '/super-admin/menus');
      expect(mobileRouteForWebPath('/management-paket'), '/super-admin/packages');
      expect(mobileRouteForWebPath('/riwayat'), '/super-admin/history-log');
      expect(mobileRouteForWebPath('/paket-view'), '/paket');
    });

    test('garis miring di akhir, query, dan spasi tidak mengganggu', () {
      expect(mobileRouteForWebPath('/galeri/'), '/galeri');
      expect(mobileRouteForWebPath('/galeri?tab=semua'), '/galeri');
      expect(mobileRouteForWebPath('  /member '), '/photobooth');
    });

    test('path tidak dikenal menghasilkan null, bukan crash', () {
      expect(mobileRouteForWebPath('/test'), isNull);
      expect(mobileRouteForWebPath('/fitur-baru-super-admin'), isNull);
      expect(mobileRouteForWebPath(''), isNull);
    });
  });

  group('navItemsFromMenus', () {
    test('menu tidak dikenal dan menu nonaktif disembunyikan', () {
      final items = navItemsFromMenus([
        menu('/galeri', label: 'Galeri'),
        menu('/fitur-baru', label: 'Baru'),
        menu('/editor', label: 'Editor', isActive: false),
      ]);

      expect(items.map((item) => item.label), ['Galeri']);
    });

    test('dua path web ke route yang sama hanya muncul sekali', () {
      final items = navItemsFromMenus([
        menu('/member', label: 'Photobooth', sortOrder: 10),
        menu('/admin', label: 'Photobooth Admin', sortOrder: 20),
      ]);

      expect(items, hasLength(1));
      expect(items.single.route, '/photobooth');
      expect(items.single.label, 'Photobooth');
    });

    test('urut per section seperti web, lalu menurut sortOrder', () {
      final items = navItemsFromMenus([
        menu('/role', label: 'Role', section: MenuSection.superadmin, sortOrder: 10),
        menu('/editor', label: 'Editor', section: MenuSection.admin, sortOrder: 10),
        menu('/galeri', label: 'Galeri', sortOrder: 20),
        menu('/member', label: 'Photobooth', sortOrder: 10),
      ]);

      expect(items.map((item) => item.label), ['Photobooth', 'Galeri', 'Editor', 'Role']);
    });

    test('label, section, ikon, dan badge ikut dari menu backend', () {
      final item = navItemsFromMenus([
        menu('/galeri', label: 'Galeri Saya', icon: 'galeri', badgeText: 'VIP', badgeVariant: 'vip'),
      ]).single;

      expect(item.label, 'Galeri Saya');
      expect(item.section, MenuSection.utama);
      expect(item.icon, Icons.photo_outlined);
      expect(item.badgeText, 'VIP');
      expect(item.badgeVariant, 'vip');
    });
  });

  test('ikon menu mengikuti SideBar web, kunci tidak dikenal memakai ikon cadangan', () {
    expect(iconForMenu('camera'), Icons.photo_camera_outlined);
    expect(iconForMenu('editor'), Icons.layers_outlined);
    expect(iconForMenu('paket'), Icons.inventory_2_outlined);
    expect(iconForMenu('akun'), Icons.group_outlined);
    expect(iconForMenu('role'), Icons.key_outlined);
    expect(iconForMenu('riwayat'), Icons.schedule);
    expect(iconForMenu('menu'), Icons.menu);
    expect(iconForMenu('ikon-aneh'), Icons.grid_view_outlined);
  });
}
