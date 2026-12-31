import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class TopToast extends StatelessWidget {
  const TopToast({
    super.key,
    required this.message,
    required this.onClose,
    this.success = false,
  });

  final String message;
  final VoidCallback onClose;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, border) = success
        ? (AppColors.green100, AppColors.green700, AppColors.green200)
        : (AppColors.red100, AppColors.red700, AppColors.red200);
    final style = TextStyle(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600, color: foreground);

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: background,
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppShadows.shadowLg,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(message, style: style)),
                    const SizedBox(width: 12),
                    Semantics(
                      button: true,
                      label: 'Tutup pesan',
                      child: GestureDetector(
                        key: const Key('top-toast-close'),
                        behavior: HitTestBehavior.opaque,
                        onTap: onClose,
                        child: ExcludeSemantics(child: Text('✕', style: style)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
