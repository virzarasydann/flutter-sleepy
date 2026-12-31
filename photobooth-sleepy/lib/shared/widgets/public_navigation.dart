import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import 'app_button.dart';
import 'brand_logo.dart';

class PublicTopBar extends StatelessWidget {
  const PublicTopBar({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.linePublic)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(child: BrandLogo(size: BrandLogoSize.sm)),
              _CircleButton(
                key: const Key('public-menu-open'),
                icon: Icons.menu,
                label: 'Buka menu',
                background: AppColors.softGreen,
                onTap: () => showPublicSideMenu(context, location: location),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _sideMenuItems = [
  (id: 'beranda', label: 'Beranda'),
  (id: 'cara-kerja', label: 'Cara Kerja'),
  (id: 'galeri', label: 'Galeri'),
  (id: 'paket', label: 'Paket'),
];

Future<void> showPublicSideMenu(BuildContext context, {required String location}) {
  final router = GoRouter.of(context);
  final activeId = switch (location) {
    RoutePaths.home => 'beranda',
    RoutePaths.packages => 'paket',
    _ => null,
  };

  void go(BuildContext menuContext, String target) {
    Navigator.of(menuContext).pop();
    router.go(target);
  }

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup menu',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (menuContext, animation, secondaryAnimation) {
      return _PublicSideMenuPanel(
        activeId: activeId,
        onClose: () => Navigator.of(menuContext).pop(),
        onSelect: (id) => go(menuContext, switch (id) {
          'beranda' => RoutePaths.home,
          'paket' => RoutePaths.packages,
          _ => '${RoutePaths.home}?section=$id',
        }),
        onLogin: () => go(menuContext, RoutePaths.login),
        onRegister: () => go(menuContext, RoutePaths.register),
      );
    },
    transitionBuilder: (menuContext, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut, reverseCurve: Curves.easeIn);
      return Stack(
        children: [
          IgnorePointer(
            child: FadeTransition(
              opacity: curved,
              child: const ColoredBox(color: AppColors.scrimForest50, child: SizedBox.expand()),
            ),
          ),
          SlideTransition(
            position: Tween(begin: const Offset(-1, 0), end: Offset.zero).animate(curved),
            child: child,
          ),
        ],
      );
    },
  );
}

class _PublicSideMenuPanel extends StatelessWidget {
  const _PublicSideMenuPanel({
    required this.activeId,
    required this.onClose,
    required this.onSelect,
    required this.onLogin,
    required this.onRegister,
  });

  final String? activeId;
  final VoidCallback onClose;
  final ValueChanged<String> onSelect;
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          key: const Key('public-side-menu'),
          width: width * 0.85 < 288 ? width * 0.85 : 288,
          height: double.infinity,
          decoration: const BoxDecoration(color: AppColors.white, boxShadow: AppShadows.drawer),
          child: SafeArea(
            right: false,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.linePublic)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(child: BrandLogo(size: BrandLogoSize.sm)),
                      _CircleButton(
                        key: const Key('public-menu-close'),
                        icon: Icons.close,
                        label: 'Tutup menu',
                        onTap: onClose,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _sideMenuItems.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final item = _sideMenuItems[index];
                      final active = item.id == activeId;
                      return Semantics(
                        button: true,
                        selected: active,
                        child: GestureDetector(
                          key: Key('public-menu-${item.id}'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSelect(item.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: active ? AppColors.pine : null,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              item.label,
                              style: active
                                  ? AppTextStyles.menuMobileItem.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.white,
                                    )
                                  : AppTextStyles.menuMobileItem,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.linePublic)),
                  ),
                  child: Column(
                    children: [
                      AppButton(
                        label: 'Masuk',
                        variant: AppButtonVariant.outline,
                        expanded: true,
                        onPressed: onLogin,
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Daftar',
                        variant: AppButtonVariant.soft,
                        expanded: true,
                        onPressed: onRegister,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.background,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: AppColors.forest),
        ),
      ),
    );
  }
}

const _bottomItems = [
  (route: RoutePaths.home, label: 'Beranda', icon: Icons.home_outlined, key: 'beranda'),
  (route: RoutePaths.photobooth, label: 'Mulai', icon: Icons.photo_camera_outlined, key: 'mulai'),
  (route: RoutePaths.login, label: 'Masuk', icon: Icons.login, key: 'masuk'),
  (route: RoutePaths.register, label: 'Daftar', icon: Icons.person_add_alt_1_outlined, key: 'daftar'),
];

class PublicBottomBar extends StatelessWidget {
  const PublicBottomBar({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.linePublic)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  for (final (index, item) in _bottomItems.indexed) ...[
                    if (index > 0) const SizedBox(width: 4),
                    Expanded(
                      child: _BottomItem(
                        key: Key('public-nav-${item.key}'),
                        label: item.label,
                        icon: item.icon,
                        active: location == item.route,
                        onTap: () => context.go(item.route),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({
    super.key,
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? AppColors.navActive : null,
            borderRadius: BorderRadius.circular(800),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: AppColors.forest),
              const SizedBox(height: 4),
              Text(label, style: AppTextStyles.navLabelMobile, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
