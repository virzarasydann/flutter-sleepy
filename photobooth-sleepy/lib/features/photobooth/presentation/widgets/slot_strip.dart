import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/capture_session.dart';

class SlotStrip extends StatelessWidget {
  const SlotStrip({
    super.key,
    required this.session,
    required this.onRetake,
    this.enabled = true,
    this.compact = false,
  });

  final CaptureSession session;
  final ValueChanged<int> onRetake;
  final bool enabled;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tileHeight = compact ? 58.0 : 72.0;
    final active = session.activeSlot?.slotIndex;

    return SizedBox(
      height: tileHeight + 24,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: session.slots.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final slot = session.slots[index];
          final photo = session.photoFor(slot.slotIndex);
          final isActive = slot.slotIndex == active;
          final isRetakeTarget = isActive && session.isRetaking;
          final ratio = slot.height > 0 ? slot.width / slot.height : 1.0;

          final borderColor = isRetakeTarget
              ? AppColors.terracotta
              : isActive
                  ? AppColors.moss
                  : photo != null
                      ? AppColors.moss.withValues(alpha: 0.45)
                      : AppColors.line;

          return Column(
            children: [
              Semantics(
                button: photo != null,
                label: photo == null ? 'Slot ${index + 1} kosong' : 'Foto ulang slot ${index + 1}',
                child: GestureDetector(
                  key: Key('slot-tile-${slot.slotIndex}'),
                  onTap: enabled && photo != null ? () => onRetake(slot.slotIndex) : null,
                  child: Container(
                    width: (tileHeight * ratio).clamp(42.0, 108.0),
                    height: tileHeight,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.mossTint : AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: borderColor,
                        width: isActive ? 2.2 : 1.2,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (photo == null)
                          Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: isActive ? AppColors.moss : AppColors.muted,
                                fontSize: compact ? 14 : 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        else ...[
                          Image.memory(
                            photo,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.image_outlined, color: AppColors.moss),
                          ),
                          if (isRetakeTarget)
                            ColoredBox(color: AppColors.terracotta.withValues(alpha: 0.42)),
                          Positioned(
                            left: 4,
                            top: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: isRetakeTarget ? AppColors.terracotta : AppColors.ink.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.85),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.refresh_rounded, size: 12, color: AppColors.ink),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isRetakeTarget
                    ? 'Ulang'
                    : isActive
                        ? 'Aktif'
                        : photo == null
                            ? 'Slot ${index + 1}'
                            : 'Siap',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isRetakeTarget
                      ? AppColors.terracotta
                      : isActive
                          ? AppColors.moss
                          : AppColors.muted,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
