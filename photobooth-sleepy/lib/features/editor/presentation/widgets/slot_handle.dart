import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../templates/domain/slot_config.dart';
import '../../domain/editor_state.dart';

/// Satu slot di kanvas editor: badan slot untuk dipilih dan digeser, plus empat
/// handle sudut untuk mengubah ukuran saat terpilih. Pengganti Transformer Konva.
///
/// Widget ini mengisi kotak slot yang diperluas [margin] di tiap sisi, supaya
/// handle di sudut tetap bisa disentuh. Semua delta dalam piksel layar.
class SlotHandle extends StatelessWidget {
  const SlotHandle({
    super.key,
    required this.number,
    required this.shape,
    required this.selected,
    required this.onSelect,
    required this.onDrag,
    required this.onResize,
    required this.onEnd,
  });

  /// Lebar area sentuh handle; separuhnya menjadi margin di sekeliling slot.
  static const handleExtent = 36.0;
  static const margin = handleExtent / 2;

  // Warna sama dengan slot di editor web: kuning transparan, garis hijau tua.
  static const _fill = Color(0x73FCC046);

  final int number;
  final SlotShape shape;
  final bool selected;
  final VoidCallback onSelect;
  final ValueChanged<Offset> onDrag;
  final void Function(SlotCorner corner, Offset delta) onResize;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final circle = shape == SlotShape.circle;
    return Stack(
      children: [
        Positioned.fill(
          left: margin,
          top: margin,
          right: margin,
          bottom: margin,
          child: GestureDetector(
            key: Key('slot-body-$number'),
            behavior: HitTestBehavior.opaque,
            // Gerakan sejak jari menyentuh ikut dihitung, supaya slot tidak tertinggal dari jari.
            dragStartBehavior: DragStartBehavior.down,
            onTap: onSelect,
            onPanStart: (_) => onSelect(),
            onPanUpdate: (details) => onDrag(details.delta),
            onPanEnd: (_) => onEnd(),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _fill,
                shape: circle ? BoxShape.circle : BoxShape.rectangle,
                border: Border.all(color: AppColors.forest, width: selected ? 3 : 1.5),
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.forest : AppColors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$number',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected ? AppColors.white : AppColors.forest,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (selected)
          for (final corner in SlotCorner.values)
            Positioned(
              left: _isLeft(corner) ? 0 : null,
              right: _isLeft(corner) ? null : 0,
              top: _isTop(corner) ? 0 : null,
              bottom: _isTop(corner) ? null : 0,
              width: handleExtent,
              height: handleExtent,
              child: GestureDetector(
                key: Key('slot-handle-$number-${corner.name}'),
                behavior: HitTestBehavior.opaque,
                dragStartBehavior: DragStartBehavior.down,
                onPanUpdate: (details) => onResize(corner, details.delta),
                onPanEnd: (_) => onEnd(),
                child: Center(
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.forest, width: 2.5),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }

  static bool _isLeft(SlotCorner corner) => corner == SlotCorner.topLeft || corner == SlotCorner.bottomLeft;

  static bool _isTop(SlotCorner corner) => corner == SlotCorner.topLeft || corner == SlotCorner.topRight;
}
