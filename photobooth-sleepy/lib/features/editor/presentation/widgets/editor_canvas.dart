import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/editor_state.dart';
import 'slot_handle.dart';

/// Kanvas editor: gambar background diskalakan pas ke ruang yang ada, dengan slot
/// di atasnya. Semua callback memakai piksel asli gambar, bukan piksel layar.
class EditorCanvas extends StatelessWidget {
  const EditorCanvas({
    super.key,
    required this.background,
    required this.editor,
    required this.onTapImage,
    required this.onSelect,
    required this.onMove,
    required this.onResize,
    required this.onGestureEnd,
  });

  final ImageProvider background;
  final EditorState editor;
  final ValueChanged<Offset> onTapImage;
  final ValueChanged<int> onSelect;
  final void Function(int id, Offset delta) onMove;
  final void Function(int id, SlotCorner corner, Offset delta) onResize;
  final ValueChanged<int> onGestureEnd;

  @override
  Widget build(BuildContext context) {
    const margin = SlotHandle.margin;
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = EditorViewport.fit(
          imageWidth: editor.imageWidth,
          imageHeight: editor.imageHeight,
          maxWidth: math.max(1, constraints.maxWidth - 2 * margin),
          maxHeight: math.max(1, constraints.maxHeight - 2 * margin),
        );
        final size = viewport.displaySize;
        // Slot terpilih digambar paling atas supaya handle-nya tidak tertutup slot lain.
        final selected = editor.selected;
        final ordered = [...editor.slots.where((slot) => slot.id != editor.selectedId), ?selected];

        return Center(
          child: SizedBox(
            width: size.width + 2 * margin,
            height: size.height + 2 * margin,
            child: Stack(
              children: [
                Positioned(
                  left: margin,
                  top: margin,
                  width: size.width,
                  height: size.height,
                  child: GestureDetector(
                    key: const Key('editor-background'),
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) => onTapImage(viewport.toImage(details.localPosition)),
                    // Dasar abu-abu muda supaya lubang transparan pada bingkai tetap terlihat.
                    child: ColoredBox(
                      color: const Color(0xFFE9EEEA),
                      child: Image(image: background, fit: BoxFit.fill, gaplessPlayback: true),
                    ),
                  ),
                ),
                for (final slot in ordered)
                  Positioned.fromRect(
                    key: ValueKey(slot.id),
                    rect: viewport.toScreen(slot).inflate(margin).shift(const Offset(margin, margin)),
                    child: SlotHandle(
                      number: editor.numberOf(slot.id),
                      shape: slot.shape,
                      selected: slot.id == editor.selectedId,
                      onSelect: () => onSelect(slot.id),
                      onDrag: (delta) => onMove(slot.id, viewport.toImageDelta(delta)),
                      onResize: (corner, delta) => onResize(slot.id, corner, viewport.toImageDelta(delta)),
                      onEnd: () => onGestureEnd(slot.id),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
