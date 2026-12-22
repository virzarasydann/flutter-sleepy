import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Lingkaran berputar 1 detik linear (`animate-spin`), pengganti CircularProgressIndicator.
class RingSpinner extends StatefulWidget {
  const RingSpinner({
    super.key,
    this.size = 32,
    this.color = AppColors.moss,
    this.trackColor = AppColors.lineTable,
    this.strokeWidth = 2,
  });

  final double size;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  State<RingSpinner> createState() => _RingSpinnerState();
}

class _RingSpinnerState extends State<RingSpinner> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat',
      child: RotationTransition(
        turns: _controller,
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            painter: _RingPainter(widget.color, widget.trackColor, widget.strokeWidth),
          ),
        ),
      ),
    );
  }
}

// Border bulat abu dengan sisi atas berwarna, seperti `border-2 border-t-[warna]`.
class _RingPainter extends CustomPainter {
  _RingPainter(this.color, this.trackColor, this.strokeWidth);

  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circle = rect.deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(circle, 0, 6.2832, false, paint..color = trackColor);
    // Sisi atas border = seperempat lingkaran dari -135 sampai -45 derajat.
    canvas.drawArc(circle, -2.3562, 1.5708, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
