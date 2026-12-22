import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Angka hitung mundur besar di atas pratinjau kamera.
class CountdownOverlay extends StatelessWidget {
  const CountdownOverlay({super.key, required this.secondsLeft});

  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black26,
      child: Center(
        child: Text(
          '$secondsLeft',
          key: const Key('countdown-number'),
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 96,
            fontWeight: FontWeight.w700,
            shadows: [Shadow(blurRadius: 12, color: Colors.black54)],
          ),
        ),
      ),
    );
  }
}
