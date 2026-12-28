import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';

/// Beranda Super Admin: pintu ke semua layar pengelolaan.
///
/// Di web, `/superadmin` langsung membuka Manajemen Akun dan sisanya lewat sidebar.
/// Di HP navigasi bawah terbatas, jadi semua pengelolaan dikumpulkan di sini.
class SuperAdminHomeScreen extends StatelessWidget {
  const SuperAdminHomeScreen({super.key});

  static const _items = [
    (RoutePaths.users, 'Manajemen Akun', 'Akun, role akun, dan status aktif', Icons.manage_accounts_outlined),
    (RoutePaths.roles, 'Manajemen Role', 'Role dan status hak akses', Icons.admin_panel_settings_outlined),
    (RoutePaths.menus, 'Manajemen Menu', 'Menu navigasi per role', Icons.menu_open),
    (RoutePaths.managePackages, 'Manajemen Paket', 'Paket harga sewa', Icons.sell_outlined),
    (RoutePaths.manageTemplates, 'Kelola Template', 'Semua template photobooth', Icons.dashboard_customize_outlined),
    (RoutePaths.historyLog, 'Riwayat Log AI', 'Percakapan pengguna dengan AI', Icons.history),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Super Admin')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 172,
        ),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final (path, title, subtitle, icon) = _items[index];
          return Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.go(path),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.mint,
                      foregroundColor: AppColors.forest,
                      child: Icon(icon),
                    ),
                    const Spacer(),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
