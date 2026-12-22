import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'press_scale.dart';

/// Tombol bulat 32 px di header (suara, layar penuh), Bab 2.1.c.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor = AppColors.mossInk,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: PressScale(
        onTap: onPressed,
        child: Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.fromBorderSide(BorderSide(color: AppColors.line)),
            boxShadow: AppShadows.shadow2xs,
          ),
          child: Icon(icon, size: 16, color: iconColor),
        ),
      ),
    );
  }
}
