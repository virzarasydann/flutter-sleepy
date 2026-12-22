import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum AppButtonVariant { primary, outline, outlineLight, soft, dark }

enum AppButtonSize { sm, md }

/// Tombol pill halaman publik (AppButton.vue, Bab 2.1.a).
/// Hanya varian `primary` yang punya efek tekan: turun 2 px dan shadow memendek.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.icon,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;

  /// Lebar penuh (`w-full`).
  final bool expanded;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  var _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final md = widget.size == AppButtonSize.md;
    final primary = widget.variant == AppButtonVariant.primary;
    final pressed = primary && _pressed;

    final (Color? background, Color foreground, BoxBorder? border) = switch (widget.variant) {
      AppButtonVariant.primary => (AppColors.peach, AppColors.peachInk, null),
      AppButtonVariant.outline => (null, AppColors.pine, Border.all(color: AppColors.pine, width: 2)),
      AppButtonVariant.outlineLight => (
          null,
          AppColors.white,
          Border.all(color: AppColors.white.withValues(alpha: 0.4)),
        ),
      AppButtonVariant.soft => (AppColors.softGreen, AppColors.forest, null),
      AppButtonVariant.dark => (AppColors.deep, AppColors.white, null),
    };
    final textStyle = (md ? AppTextStyles.buttonMd : AppTextStyles.buttonSm).copyWith(color: foreground);

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 20, color: foreground),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(widget.label, style: textStyle, overflow: TextOverflow.ellipsis)),
      ],
    );

    content = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: webEase,
      height: md ? 50 : 42,
      constraints: BoxConstraints(minWidth: md ? 100 : 0),
      padding: EdgeInsets.symmetric(horizontal: md ? 20 : 16),
      transform: Matrix4.translationValues(0, pressed ? 2 : 0, 0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        border: border,
        borderRadius: BorderRadius.circular(800),
        boxShadow: primary ? (pressed ? AppShadows.primaryHardPressed : AppShadows.primaryHard) : null,
      ),
      child: content,
    );

    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        child: widget.expanded ? SizedBox(width: double.infinity, child: content) : content,
      ),
    );
  }
}
