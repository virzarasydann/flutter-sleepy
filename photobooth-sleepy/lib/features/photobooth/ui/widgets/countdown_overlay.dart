import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class CountdownOverlay extends StatelessWidget {
  const CountdownOverlay({super.key, required this.secondsLeft, this.totalSeconds});

  final int secondsLeft;
  final int? totalSeconds;

  @override
  Widget build(BuildContext context) {
    final progress = (totalSeconds != null && totalSeconds! > 0)
        ? (secondsLeft / totalSeconds!).clamp(0.0, 1.0)
        : null;

    return ColoredBox(
      color: AppColors.scrim40,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (progress != null)
              SizedBox(
                width: 136,
                height: 136,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 5,
                  backgroundColor: AppColors.white.withValues(alpha: 0.25),
                  color: AppColors.sun,
                ),
              ),
            Text(
              '$secondsLeft',
              key: const Key('countdown-number'),
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 80,
                fontWeight: FontWeight.w800,
                shadows: [Shadow(blurRadius: 14, color: Colors.black54)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
