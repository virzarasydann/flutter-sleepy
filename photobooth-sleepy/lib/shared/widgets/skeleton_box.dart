import 'package:flutter/material.dart';

/// Kotak placeholder berkedip (`animate-pulse`: opacity 1 -> 0,5 -> 1 selama 2 detik).
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.radius = 12,
    this.color = const Color(0x26153A2B), // #153A2B 15%
  });

  /// Warna skeleton menu drawer: hitam 5%.
  static const menuColor = Color(0x0D000000);

  final double? width;
  final double? height;
  final double radius;
  final Color color;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));

  // Keyframe pulse Tailwind: 50% opacity .5, kurva cubic-bezier(.4,0,.6,1) per segmen.
  static const _pulse = Cubic(0.4, 0, 0.6, 1);
  late final _opacity = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.5).chain(CurveTween(curve: _pulse)), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.0).chain(CurveTween(curve: _pulse)), weight: 1),
  ]).animate(_controller);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ikuti pengaturan kurangi animasi, sama dengan `prefers-reduced-motion` di web.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}
