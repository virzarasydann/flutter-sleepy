import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/presentation/session_provider.dart';

class _NavDestination {
  const _NavDestination({
    required this.keyName,
    required this.route,
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.isPrimaryBooth = false,
  });

  final String keyName;
  final String route;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isPrimaryBooth;
}

const _destinations = [
  _NavDestination(
    keyName: 'home',
    route: RoutePaths.home,
    label: 'Beranda',
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
  ),
  _NavDestination(
    keyName: 'templates',
    route: RoutePaths.templates,
    label: 'Template',
    icon: Icons.grid_view_outlined,
    activeIcon: Icons.grid_view_rounded,
  ),
  _NavDestination(
    keyName: 'booth',
    route: RoutePaths.photobooth,
    label: 'Booth',
    icon: Icons.photo_camera_outlined,
    activeIcon: Icons.photo_camera_rounded,
    isPrimaryBooth: true,
  ),
  _NavDestination(
    keyName: 'gallery',
    route: RoutePaths.gallery,
    label: 'Galeri',
    icon: Icons.photo_library_outlined,
    activeIcon: Icons.photo_library_rounded,
  ),
];

class FloatingBottomNav extends ConsumerWidget {
  const FloatingBottomNav({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loggedIn = ref.watch(sessionProvider.select((s) => s.isLoggedIn));
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 12 + bottomInset),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F153A2B),
                  offset: Offset(0, 10),
                  blurRadius: 28,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  key: const Key('floating-bottom-nav'),
                  height: 66,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.90),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.white.withValues(alpha: 0.8), width: 1),
                  ),
                  child: Row(
                    children: [
                      for (final item in _destinations)
                        Expanded(
                          child: _NavTabButton(
                            key: Key('floating-nav-${item.keyName}'),
                            item: item,
                            active: _isActive(item.route, location),
                            onTap: () => _onSelect(context, item, loggedIn),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static bool _isActive(String tabRoute, String location) {
    if (tabRoute == RoutePaths.home) return location == RoutePaths.home;
    return location == tabRoute || location.startsWith('$tabRoute/');
  }

  void _onSelect(BuildContext context, _NavDestination item, bool loggedIn) {
    if (item.route == RoutePaths.gallery && !loggedIn) {
      _showGalleryLoginPrompt(context);
      return;
    }
    if (location != item.route) {
      context.go(item.route);
    }
  }

  Future<void> _showGalleryLoginPrompt(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.mossTint,
                    foregroundColor: AppColors.moss,
                    child: Icon(Icons.photo_library_outlined),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Galeri Foto Akun',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Masuk untuk menyimpan & melihat hasil fotomu kapan saja.',
                          style: TextStyle(fontSize: 13, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  context.go(RoutePaths.login);
                },
                child: const Text('Masuk'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  context.go(RoutePaths.register);
                },
                child: const Text('Daftar Akun Baru'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    super.key,
    required this.item,
    required this.active,
    required this.onTap,
  });

  final _NavDestination item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isBooth = item.isPrimaryBooth;
    if (isBooth) {
      return Semantics(
        button: true,
        selected: active,
        label: item.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: active ? AppColors.moss : AppColors.sun,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    active ? item.activeIcon : item.icon,
                    size: 21,
                    color: active ? AppColors.white : AppColors.ink,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: active ? AppColors.white : AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final fg = active ? AppColors.moss : AppColors.gray600;
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                active ? item.activeIcon : item.icon,
                size: 23,
                color: fg,
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
