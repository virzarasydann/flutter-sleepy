import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Badge kecil di item menu drawer, misal "Live" dan "VIP" (SideBar.vue:470-474).
class MenuBadge extends StatelessWidget {
  const MenuBadge({super.key, required this.text, this.variant, this.active = false});

  final String text;
  final String? variant;

  /// Item menu sedang dibuka.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = variant == 'vip'
        ? (AppColors.badgeVip, AppColors.clay)
        : active
            ? (AppColors.moss, AppColors.white)
            : (AppColors.mint, AppColors.moss);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: AppTextStyles.badge.copyWith(color: foreground)),
    );
  }
}
