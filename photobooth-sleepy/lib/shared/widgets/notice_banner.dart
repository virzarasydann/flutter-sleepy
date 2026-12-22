import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum NoticeVariant { success, info, error }

/// Kotak pesan di atas form: sukses, informasi, atau error dari server.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({super.key, required this.message, this.variant = NoticeVariant.info});

  final String message;
  final NoticeVariant variant;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, icon) = switch (variant) {
      NoticeVariant.success => (AppColors.mint, AppColors.forest, Icons.check_circle_outline),
      NoticeVariant.info => (const Color(0xFFFFF8EC), const Color(0xFF793100), Icons.info_outline),
      NoticeVariant.error => (AppColors.dangerSoft, AppColors.danger, Icons.error_outline),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: TextStyle(color: foreground))),
        ],
      ),
    );
  }
}
