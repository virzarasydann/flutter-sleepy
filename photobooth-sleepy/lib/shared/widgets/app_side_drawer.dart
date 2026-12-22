import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/api_exception.dart';
import '../../core/router/menu_route_map.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/presentation/session_provider.dart';
import '../../features/photobooth/presentation/sound_setting_provider.dart';
import '../../features/super_admin/data/admin_repository.dart';
import '../models/menu_item.dart';
import 'brand_logo.dart';
import 'menu_badge.dart';
import 'round_icon_button.dart';
import 'skeleton_box.dart';

/// Menu untuk role user login dari `GET /menus/me`. Guest tidak memuat menu.
final myMenusProvider = FutureProvider<List<MenuItem>>((ref) async {
  final session = ref.watch(sessionProvider);
  if (!session.isLoggedIn) return const [];
  return ref.watch(adminRepositoryProvider).myMenus();
});

const _sectionLabels = {
  MenuSection.utama: 'Menu Utama',
  MenuSection.admin: 'Fitur Premium',
  MenuSection.superadmin: 'Super Admin',
};

/// Header area login mobile, 48 px (AuthenticatedRoleLayout.vue:7-35, Bab 2.15).
class AuthTopBar extends ConsumerWidget {
  const AuthTopBar({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Web menampilkan tombol suara hanya di halaman photobooth member/admin.
    final showSound = location == RoutePaths.photobooth;
    final soundOn = ref.watch(soundEnabledProvider);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.appBg,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Tooltip(
                  message: 'Buka Menu',
                  child: GestureDetector(
                    key: const Key('app-drawer-open'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppSideDrawer(context, location: location),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.menu, size: 20, color: AppColors.moss),
                    ),
                  ),
                ),
                const Flexible(child: BrandLogo(size: BrandLogoSize.sm)),
                if (showSound)
                  RoundIconButton(
                    key: const Key('sound-toggle'),
                    icon: soundOn ? Icons.volume_up_outlined : Icons.volume_off_outlined,
                    iconColor: soundOn ? AppColors.mossInk : AppColors.gray400,
                    tooltip: soundOn ? 'Matikan Suara Audio' : 'Aktifkan Suara Audio',
                    onPressed: () => ref.read(soundEnabledProvider.notifier).toggle(),
                  )
                else
                  const SizedBox(width: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Membuka sidebar area login sebagai drawer (SideBar.vue, Bab 2.16).
/// Scrim hitam 50% + blur 4 px muncul dan hilang langsung; panel geser 300 ms.
Future<void> showAppSideDrawer(BuildContext context, {required String location}) {
  final router = GoRouter.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup Menu',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (drawerContext, animation, secondaryAnimation) {
      return _AppSideDrawer(
        location: location,
        onClose: () => Navigator.of(drawerContext).pop(),
        onGo: (target) {
          Navigator.of(drawerContext).pop();
          router.go(target);
        },
        afterLogout: () => router.go(RoutePaths.home),
      );
    },
    transitionBuilder: (drawerContext, animation, secondaryAnimation, child) {
      final slide = Tween(begin: const Offset(-1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: animation, curve: webEase));
      return AnimatedBuilder(
        animation: animation,
        child: SlideTransition(position: slide, child: child),
        builder: (context, panel) {
          final closing = animation.status == AnimationStatus.reverse ||
              animation.status == AnimationStatus.dismissed;
          return Stack(
            children: [
              // Ketukan diteruskan ke barrier di bawahnya untuk menutup drawer.
              if (!closing)
                IgnorePointer(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                    child: const ColoredBox(color: AppColors.scrim50, child: SizedBox.expand()),
                  ),
                ),
              panel!,
            ],
          );
        },
      );
    },
  );
}

class _AppSideDrawer extends ConsumerWidget {
  const _AppSideDrawer({
    required this.location,
    required this.onClose,
    required this.onGo,
    required this.afterLogout,
  });

  final String location;
  final VoidCallback onClose;
  final ValueChanged<String> onGo;
  final VoidCallback afterLogout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          key: const Key('app-side-drawer'),
          width: 256,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.appBg,
            border: Border(right: BorderSide(color: AppColors.line)),
            boxShadow: AppShadows.shadow2xl,
          ),
          child: SafeArea(
            right: false,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Logo sidebar web adalah tautan ke beranda.
                        Flexible(
                          child: Semantics(
                            link: true,
                            child: GestureDetector(
                              onTap: () => onGo(RoutePaths.home),
                              child: const BrandLogo(size: BrandLogoSize.sm),
                            ),
                          ),
                        ),
                        Tooltip(
                          message: 'Tutup Menu',
                          child: GestureDetector(
                            key: const Key('app-drawer-close'),
                            behavior: HitTestBehavior.opaque,
                            onTap: onClose,
                            child: const Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(Icons.close, size: 20, color: AppColors.gray500),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(child: _DrawerMenu(location: location, onGo: onGo)),
                  Container(
                    padding: const EdgeInsets.only(top: 8),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.line)),
                    ),
                    // Kartu "Bantuan" web disembunyikan: ChatWidget tidak diporting (keputusan 10).
                    child: _ProfileCard(onClose: onClose, afterLogout: afterLogout),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerMenu extends ConsumerWidget {
  const _DrawerMenu({required this.location, required this.onGo});

  final String location;
  final ValueChanged<String> onGo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menus = ref.watch(myMenusProvider);
    if (menus.isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              const SkeletonBox(height: 36, width: double.infinity, color: SkeletonBox.menuColor),
            ],
          ],
        ),
      );
    }
    if (menus.hasError) {
      final error = menus.error;
      return Align(
        alignment: Alignment.topCenter,
        child: _MenuError(
          message: error is ApiException
              ? error.message
              : 'Gagal memuat menu dari server. Periksa koneksi lalu coba lagi.',
          onRetry: () => ref.invalidate(myMenusProvider),
        ),
      );
    }

    final items = navItemsFromMenus(menus.value ?? const []);
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Text('Belum ada menu untuk role ini.', style: TextStyle(fontSize: 12, color: AppColors.gray500)),
      );
    }

    final activeRoute = _bestMatch(items, location);
    final children = <Widget>[];
    var firstSection = true;
    for (final section in MenuSection.values) {
      final sectionItems = items.where((item) => item.section == section).toList();
      if (sectionItems.isEmpty) continue;
      children.add(Padding(
        padding: EdgeInsets.fromLTRB(8, firstSection ? 4 : 12, 8, 2),
        child: Text(_sectionLabels[section]!.toUpperCase(), style: AppTextStyles.sidebarSection),
      ));
      firstSection = false;
      for (final item in sectionItems) {
        children.add(_DrawerItem(
          item: item,
          active: item.route == activeRoute,
          onTap: () => onGo(item.route),
        ));
      }
    }
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: children.length,
      separatorBuilder: (context, index) => const SizedBox(height: 4),
      itemBuilder: (context, index) => children[index],
    );
  }

  /// Route item yang paling cocok dengan lokasi sekarang (path terpanjang yang cocok).
  static String? _bestMatch(List<NavItem> items, String location) {
    String? best;
    for (final item in items) {
      final route = item.route;
      final matches = route == RoutePaths.home
          ? location == RoutePaths.home
          : location == route || location.startsWith('$route/');
      if (matches && (best == null || route.length > best.length)) best = route;
    }
    return best;
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({required this.item, required this.active, required this.onTap});

  final NavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.moss : AppColors.gray600;
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        key: Key('drawer-item-${item.route}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: active
              ? BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.line),
                  boxShadow: AppShadows.shadowXs,
                )
              : null,
          child: Row(
            children: [
              Icon(item.icon, size: 16, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.label,
                  style: AppTextStyles.sidebarItem.copyWith(
                    color: color,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (item.badgeText != null && item.badgeText!.isNotEmpty)
                MenuBadge(text: item.badgeText!, variant: item.badgeVariant, active: active),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak error menu dengan tombol "Coba lagi" (SideBar.vue:113-131).
class _MenuError extends StatelessWidget {
  const _MenuError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.red50,
        border: Border.all(color: AppColors.red200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            style: const TextStyle(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w600, color: AppColors.red700),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            key: const Key('drawer-menu-retry'),
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: AppColors.moss, borderRadius: BorderRadius.circular(8)),
              alignment: Alignment.center,
              child: const Text(
                'Coba lagi',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu profil di bawah drawer: avatar inisial, nama, role, tombol keluar.
class _ProfileCard extends ConsumerWidget {
  const _ProfileCard({required this.onClose, required this.afterLogout});

  final VoidCallback onClose;
  final VoidCallback afterLogout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final rawName = session.user?.name.trim() ?? '';
    final name = rawName.isEmpty ? 'Pengguna' : rawName;
    // Inisial dua kata pertama, sama dengan getInitials() di web.
    final initials = name.split(' ').where((word) => word.isNotEmpty).take(2).map((word) => word[0].toUpperCase()).join();

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
        boxShadow: AppShadows.shadow2xs,
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 32,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.moss,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.shadowXs,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.white),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.emerald500,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  session.role.label,
                  style: const TextStyle(fontSize: 10, color: AppColors.gray500),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Tooltip(
            message: 'Keluar',
            child: GestureDetector(
              key: const Key('app-drawer-logout'),
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                // Drawer ditutup dulu, lalu sesi dihapus dan kembali ke beranda.
                final session = ref.read(sessionProvider.notifier);
                onClose();
                await session.logout();
                afterLogout();
              },
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.logout, size: 16, color: AppColors.gray400),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
