import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/capture_session.dart';

/// Deretan slot template: foto yang sudah diambil, slot aktif, dan slot kosong.
/// Mengetuk slot yang sudah berisi foto memilihnya untuk difoto ulang.
class SlotStrip extends StatelessWidget {
  const SlotStrip({super.key, required this.session, required this.onRetake, this.enabled = true});

  final CaptureSession session;
  final ValueChanged<int> onRetake;

  /// False selama countdown atau saat memotret.
  final bool enabled;

  static const _height = 76.0;

  @override
  Widget build(BuildContext context) {
    final active = session.activeSlot?.slotIndex;
    return SizedBox(
      height: _height + 22,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: session.slots.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final slot = session.slots[index];
          final photo = session.photoFor(slot.slotIndex);
          final isActive = slot.slotIndex == active;
          final ratio = slot.height > 0 ? slot.width / slot.height : 1.0;

          return Column(
            children: [
              GestureDetector(
                key: Key('slot-tile-${slot.slotIndex}'),
                onTap: enabled && photo != null ? () => onRetake(slot.slotIndex) : null,
                child: Container(
                  width: (_height * ratio).clamp(44.0, 130.0),
                  height: _height,
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isActive ? AppColors.clay : AppColors.line,
                      width: isActive ? 3 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: photo == null
                      ? Center(
                          child: Text('${index + 1}',
                              style: const TextStyle(color: AppColors.moss, fontWeight: FontWeight.w700)),
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(
                              photo,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_outlined),
                            ),
                            if (isActive) const ColoredBox(color: Color(0x80CD692C)),
                            const Align(
                              alignment: Alignment.topRight,
                              child: Padding(
                                padding: EdgeInsets.all(3),
                                child: Icon(Icons.refresh, size: 16, color: AppColors.white),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                photo == null ? 'Kosong' : 'Terisi',
                style: TextStyle(fontSize: 11, color: isActive ? AppColors.clay : AppColors.muted),
              ),
            ],
          );
        },
      ),
    );
  }
}
