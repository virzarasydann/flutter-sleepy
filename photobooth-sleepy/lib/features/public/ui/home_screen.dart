import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/role.dart';
import '../../../core/router/menu_route_map.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/menu_badge.dart';
import '../../../shared/widgets/network_thumbnail.dart';
import '../../../shared/widgets/profile_sheet.dart';
import '../../auth/ui/session_provider.dart';
import '../../templates/models/template.dart';
import '../../templates/ui/templates_provider.dart';
import '../models/package_item.dart';
import 'package_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final role = session.role;
    final templates = ref.watch(templatesProvider);
    final packages = ref.watch(packagesProvider);
    final menusAsync = ref.watch(myMenusProvider);
    final dynamicMenus = navItemsFromMenus(menusAsync.value ?? const []);
    final bottomSpace = 108.0 + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(templatesProvider);
          ref.invalidate(packagesProvider);
          if (session.isLoggedIn) ref.invalidate(myMenusProvider);
        },
        child: ListView(
          padding: EdgeInsets.only(bottom: bottomSpace),
          children: [
            _HeaderWithFloatingServices(session: session),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _SecondaryMenuDock(role: role, dynamicMenus: dynamicMenus),
            ),
            if (role == Role.admin || role == Role.superAdmin) ...[
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: _SectionRow(title: 'Kreator Template'),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: _AdminActionList(),
              ),
            ],
            if (role == Role.superAdmin) ...[
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _SectionRow(
                  title: 'Panel Super Admin',
                  actionLabel: 'Lihat semua',
                  onAction: () => context.push(RoutePaths.superAdmin),
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: _SuperAdminDock(),
              ),
            ],
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _SectionRow(
                title: 'Pilihan cepat buatmu',
                actionLabel: 'Lihat semua',
                onAction: () => context.go(RoutePaths.templates),
              ),
            ),
            const SizedBox(height: 12),
            _QuickTemplateHighlights(templates: templates),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _SectionRow(
                title: 'Template populer',
                actionLabel: 'Lihat semua',
                onAction: () => context.go(RoutePaths.templates),
              ),
            ),
            const SizedBox(height: 12),
            _PopularTemplateRow(templates: templates),
            _PackageHighlights(packages: packages),
          ],
        ),
      ),
    );
  }
}

class _HeaderWithFloatingServices extends StatelessWidget {
  const _HeaderWithFloatingServices({required this.session});

  final SessionState session;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final userName = session.user?.name.trim() ?? '';
    final initials = userName.isEmpty
        ? 'U'
        : userName.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join();
    final greeting = session.isLoggedIn && userName.isNotEmpty ? 'Halo, $userName!' : 'Sleepy Booth';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(16, topInset + 12, 16, 122),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.76, 1.0],
              colors: [
                AppColors.forest,
                AppColors.mossBright,
                AppColors.white,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 34,
                      height: 34,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.photo_camera_rounded,
                        color: AppColors.sun,
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Sleepy Ruben',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  if (!session.isLoggedIn)
                    Material(
                      color: AppColors.sun,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        key: const Key('home-login-button'),
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => context.go(RoutePaths.login),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.login_rounded, size: 16, color: AppColors.ink),
                              SizedBox(width: 6),
                              Text(
                                'Masuk',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ink),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    Tooltip(
                      message: 'Profil & Keluar',
                      child: InkWell(
                        key: const Key('home-profile-button'),
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => showProfileSheet(context),
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.white.withValues(alpha: 0.35)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: const BoxDecoration(color: AppColors.sun, shape: BoxShape.circle),
                                alignment: Alignment.center,
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Akun',
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.isLoggedIn ? session.role.label.toUpperCase() : 'PHOTOBOOTH STUDIO',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: AppColors.sun,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          greeting,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Foto strip seru, edit frame, bagikan lewat QR.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: AppColors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 102,
                    height: 92,
                    child: Image.asset(
                      'assets/images/landing/banner.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 0,
          child: Row(
            children: [
              Expanded(
                child: _HeroServiceTile(
                  key: const Key('home-start-booth'),
                  label: 'Booth',
                  caption: 'Mulai foto',
                  assetPath: 'assets/images/icons/icon_booth.png',
                  fallbackIcon: Icons.photo_camera_rounded,
                  fallbackColor: AppColors.moss,
                  onTap: () => context.go(RoutePaths.photobooth),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HeroServiceTile(
                  label: 'Template',
                  caption: 'Pilih frame',
                  assetPath: 'assets/images/icons/icon_template.png',
                  fallbackIcon: Icons.auto_awesome_mosaic_rounded,
                  fallbackColor: AppColors.sunHover,
                  onTap: () => context.go(RoutePaths.templates),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HeroServiceTile(
                  label: 'Galeri',
                  caption: session.isLoggedIn ? 'Foto saya' : 'Masuk akun',
                  assetPath: 'assets/images/icons/icon_gallery.png',
                  fallbackIcon: Icons.photo_library_rounded,
                  fallbackColor: AppColors.terracotta,
                  onTap: () => session.isLoggedIn
                      ? context.go(RoutePaths.gallery)
                      : context.go(RoutePaths.login),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroServiceTile extends StatelessWidget {
  const _HeroServiceTile({
    super.key,
    required this.label,
    required this.caption,
    required this.assetPath,
    required this.fallbackIcon,
    required this.fallbackColor,
    required this.onTap,
  });

  final String label;
  final String caption;
  final String assetPath;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.softCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CustomAssetIcon(
                  assetPath: assetPath,
                  size: 46,
                  fallbackIcon: fallbackIcon,
                  fallbackColor: fallbackColor,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
                const SizedBox(height: 1),
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomAssetIcon extends StatelessWidget {
  const _CustomAssetIcon({
    required this.assetPath,
    required this.size,
    required this.fallbackIcon,
    required this.fallbackColor,
  });

  final String assetPath;
  final double size;
  final IconData fallbackIcon;
  final Color fallbackColor;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(fallbackIcon, size: size * 0.72, color: fallbackColor),
    );
  }
}

class _DockMenuItem {
  const _DockMenuItem({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    this.assetPath,
    this.badgeText,
    this.badgeVariant,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final String? assetPath;
  final String? badgeText;
  final String? badgeVariant;
}

class _SecondaryMenuDock extends StatelessWidget {
  const _SecondaryMenuDock({required this.role, required this.dynamicMenus});

  final Role role;
  final List<NavItem> dynamicMenus;

  @override
  Widget build(BuildContext context) {
    final items = <_DockMenuItem>[
      _DockMenuItem(
        label: 'Paket',
        assetPath: 'assets/images/icons/icon_paket.png',
        icon: Icons.sell_rounded,
        iconColor: AppColors.moss,
        onTap: () => context.push(RoutePaths.packages),
      ),
      _DockMenuItem(
        label: 'Cara Kerja',
        assetPath: 'assets/images/icons/icon_guide.png',
        icon: Icons.auto_stories_rounded,
        iconColor: AppColors.sunHover,
        onTap: () => context.push(RoutePaths.about),
      ),
      if (!role.isLoggedIn)
        _DockMenuItem(
          label: 'Daftar',
          assetPath: 'assets/images/icons/icon_profile.png',
          icon: Icons.person_add_alt_1_rounded,
          iconColor: AppColors.terracotta,
          onTap: () => context.go(RoutePaths.register),
        )
      else
        _DockMenuItem(
          label: 'Profil',
          assetPath: 'assets/images/icons/icon_profile.png',
          icon: Icons.account_circle_rounded,
          iconColor: AppColors.terracotta,
          onTap: () => showProfileSheet(context),
        ),
    ];

    const coveredRoutes = <String>{
      RoutePaths.home,
      RoutePaths.photobooth,
      RoutePaths.templates,
      RoutePaths.gallery,
      RoutePaths.packages,
      RoutePaths.about,
    };

    for (final menu in dynamicMenus) {
      if (coveredRoutes.contains(menu.route)) continue;
      if (role == Role.superAdmin &&
          const {
            RoutePaths.superAdmin,
            RoutePaths.users,
            RoutePaths.roles,
            RoutePaths.menus,
            RoutePaths.managePackages,
            RoutePaths.manageTemplates,
            RoutePaths.historyLog,
          }.contains(menu.route)) {
        continue;
      }
      if ((role == Role.admin || role == Role.superAdmin) &&
          const {RoutePaths.editor, RoutePaths.myTemplates}.contains(menu.route)) {
        continue;
      }
      items.add(_DockMenuItem(
        label: menu.label,
        icon: menu.icon,
        iconColor: AppColors.moss,
        badgeText: menu.badgeText,
        badgeVariant: menu.badgeVariant,
        onTap: () => context.push(menu.route),
      ));
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.softCard,
      ),
      child: Row(
        children: [
          for (final item in items.take(5)) Expanded(child: _DockTile(item: item)),
        ],
      ),
    );
  }
}

class _DockTile extends StatelessWidget {
  const _DockTile({required this.item});

  final _DockMenuItem item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        hoverColor: AppColors.mossTint.withValues(alpha: 0.45),
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  if (item.assetPath != null)
                    _CustomAssetIcon(
                      assetPath: item.assetPath!,
                      size: 38,
                      fallbackIcon: item.icon,
                      fallbackColor: item.iconColor,
                    )
                  else
                    Icon(item.icon, size: 28, color: item.iconColor),
                  if (item.badgeText != null && item.badgeText!.isNotEmpty)
                    Positioned(
                      right: -12,
                      top: -6,
                      child: MenuBadge(text: item.badgeText!, variant: item.badgeVariant),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminActionList extends StatelessWidget {
  const _AdminActionList();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.softCard,
      ),
      child: Column(
        children: [
          _ActionListRow(
            title: 'Buat Template',
            subtitle: 'Susun layout slot dan kanvas baru',
            assetPath: 'assets/images/icons/icon_editor.png',
            fallbackIcon: Icons.layers_rounded,
            fallbackColor: AppColors.moss,
            onTap: () => context.push(RoutePaths.editor),
          ),
          const Divider(height: 1, indent: 64, endIndent: 16),
          _ActionListRow(
            title: 'Template Saya',
            subtitle: 'Kelola draft & template terbit',
            assetPath: 'assets/images/icons/icon_my_templates.png',
            fallbackIcon: Icons.folder_copy_rounded,
            fallbackColor: AppColors.terracotta,
            onTap: () => context.push(RoutePaths.myTemplates),
          ),
        ],
      ),
    );
  }
}

class _ActionListRow extends StatelessWidget {
  const _ActionListRow({
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.fallbackIcon,
    required this.fallbackColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String assetPath;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        hoverColor: AppColors.mossTint.withValues(alpha: 0.4),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _CustomAssetIcon(
                assetPath: assetPath,
                size: 38,
                fallbackIcon: fallbackIcon,
                fallbackColor: fallbackColor,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuperAdminDock extends StatelessWidget {
  const _SuperAdminDock();

  @override
  Widget build(BuildContext context) {
    final items = [
      _DockMenuItem(
        label: 'Akun',
        assetPath: 'assets/images/icons/icon_users.png',
        icon: Icons.manage_accounts_rounded,
        iconColor: AppColors.moss,
        onTap: () => context.push(RoutePaths.users),
      ),
      _DockMenuItem(
        label: 'Role',
        assetPath: 'assets/images/icons/icon_role.png',
        icon: Icons.admin_panel_settings_rounded,
        iconColor: AppColors.sunHover,
        onTap: () => context.push(RoutePaths.roles),
      ),
      _DockMenuItem(
        label: 'Menu',
        assetPath: 'assets/images/icons/icon_menu.png',
        icon: Icons.menu_open_rounded,
        iconColor: AppColors.terracotta,
        onTap: () => context.push(RoutePaths.menus),
      ),
      _DockMenuItem(
        label: 'Paket',
        assetPath: 'assets/images/icons/icon_paket.png',
        icon: Icons.inventory_2_rounded,
        iconColor: AppColors.moss,
        onTap: () => context.push(RoutePaths.managePackages),
      ),
      _DockMenuItem(
        label: 'Template',
        assetPath: 'assets/images/icons/icon_template.png',
        icon: Icons.dashboard_customize_rounded,
        iconColor: AppColors.sunHover,
        onTap: () => context.push(RoutePaths.manageTemplates),
      ),
      _DockMenuItem(
        label: 'Log AI',
        assetPath: 'assets/images/icons/icon_log_ai.png',
        icon: Icons.history_rounded,
        iconColor: AppColors.terracotta,
        onTap: () => context.push(RoutePaths.historyLog),
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.softCard,
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final item in items.take(3)) Expanded(child: _DockTile(item: item)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final item in items.skip(3)) Expanded(child: _DockTile(item: item)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AppColors.ink),
          ),
        ),
        if (actionLabel != null && onAction != null)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel!,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.moss),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded, size: 15, color: AppColors.moss),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickTemplateHighlights extends StatelessWidget {
  const _QuickTemplateHighlights({required this.templates});

  final AsyncValue<List<PhotoboothTemplate>> templates;

  @override
  Widget build(BuildContext context) {
    return templates.when(
      loading: () => const SizedBox(height: 92, child: Center(child: CircularProgressIndicator())),
      error: (_, _) => const SizedBox.shrink(),
      data: (items) {
        final ready = items.where((t) => t.hasSlots).take(2).toList();
        if (ready.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (var i = 0; i < ready.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: _QuickHighlightTile(template: ready[i])),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _QuickHighlightTile extends StatelessWidget {
  const _QuickHighlightTile({required this.template});

  final PhotoboothTemplate template;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.softCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.go(RoutePaths.photoboothWithTemplate(template.id)),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 60,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: NetworkThumbnail(url: template.backgroundImageUrl, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template.isOverlay ? 'Overlay' : 'Frame Studio',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: AppColors.muted),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        template.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.photo_outlined, size: 13, color: AppColors.moss),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${template.slotConfigs.length} foto',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.moss,
                              ),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.moss),
                        ],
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

class _PopularTemplateRow extends StatelessWidget {
  const _PopularTemplateRow({required this.templates});

  final AsyncValue<List<PhotoboothTemplate>> templates;

  @override
  Widget build(BuildContext context) {
    return templates.when(
      loading: () => const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: AppShadows.softCard,
          ),
          child: Row(
            children: [
              const Icon(Icons.collections_outlined, color: AppColors.moss),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Buka tab Template untuk melihat daftar frame photobooth.',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
              TextButton(
                onPressed: () => context.go(RoutePaths.templates),
                child: const Text('Buka'),
              ),
            ],
          ),
        ),
      ),
      data: (items) {
        final ready = items.where((t) => t.hasSlots).take(8).toList();
        if (ready.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Template photobooth belum tersedia saat ini.',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          );
        }
        return SizedBox(
          height: 204,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: ready.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final template = ready[index];
              return SizedBox(
                width: 132,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: AppShadows.softCard,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => context.go(RoutePaths.templatePreviewFor(template.id), extra: template),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: NetworkThumbnail(url: template.backgroundImageUrl, fit: BoxFit.contain),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              template.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.ink),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              template.isOverlay
                                  ? '${template.slotConfigs.length} foto · Overlay'
                                  : '${template.slotConfigs.length} foto',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _PackageHighlights extends StatelessWidget {
  const _PackageHighlights({required this.packages});

  final AsyncValue<List<PackageItem>> packages;

  @override
  Widget build(BuildContext context) {
    final active = [
      for (final item in packages.value ?? const <PackageItem>[])
        if (item.status == PackageStatus.aktif) item,
    ];
    if (active.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('home-packages'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _SectionRow(
            title: 'Paket Sewa',
            actionLabel: 'Lihat semua',
            onAction: () => context.push(RoutePaths.packages),
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < active.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  SizedBox(width: 236, child: _PackageTile(item: active[i])),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PackageTile extends StatelessWidget {
  const _PackageTile({required this.item});

  final PackageItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: item.populer ? Border.all(color: AppColors.sun, width: 2) : null,
        boxShadow: AppShadows.softCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          key: Key('home-package-${item.id}'),
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.push(RoutePaths.packages),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.populer) ...[
                  const PopularPackageBadge(),
                  const SizedBox(height: 8),
                ],
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.ink),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.muted),
                ),
                const Spacer(),
                const SizedBox(height: 10),
                Text.rich(
                  TextSpan(
                    text: formatRupiah(item.harga),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.forest),
                    children: [
                      if (item.satuanLabel.isNotEmpty)
                        TextSpan(
                          text: ' ${item.satuanLabel}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.muted),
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
