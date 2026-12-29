import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../templates/models/slot_config.dart';
import '../../templates/models/template.dart';
import 'slot_region_detect.dart';

const minSlotSide = 30.0;

const maxTemplateNameLength = 20;

String? validateTemplateName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return 'Nama template wajib diisi sebelum menyimpan.';
  if (trimmed.length > maxTemplateNameLength) return 'Nama template maksimal $maxTemplateNameLength karakter.';
  return null;
}

enum SlotCorner { topLeft, topRight, bottomLeft, bottomRight }

@immutable
class EditorSlot {
  const EditorSlot({
    required this.id,
    required this.shape,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  final int id;
  final SlotShape shape;
  final double x;
  final double y;
  final double width;
  final double height;

  Rect get rect => Rect.fromLTWH(x, y, width, height);

  EditorSlot copyWith({double? x, double? y, double? width, double? height}) => EditorSlot(
        id: id,
        shape: shape,
        x: x ?? this.x,
        y: y ?? this.y,
        width: width ?? this.width,
        height: height ?? this.height,
      );

  @override
  bool operator ==(Object other) =>
      other is EditorSlot &&
      other.id == id &&
      other.shape == shape &&
      other.x == x &&
      other.y == y &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(id, shape, x, y, width, height);
}

@immutable
class EditorState {
  const EditorState._({
    required this.imageWidth,
    required this.imageHeight,
    required this.slots,
    required this.selectedId,
    required this._nextId,
  });

  factory EditorState.empty({required int imageWidth, required int imageHeight}) {
    return EditorState._(
      imageWidth: imageWidth,
      imageHeight: imageHeight,
      slots: const [],
      selectedId: null,
      nextId: 1,
    );
  }

  factory EditorState.fromSlots(List<SlotConfig> configs, {required int imageWidth, required int imageHeight}) {
    var state = EditorState.empty(imageWidth: imageWidth, imageHeight: imageHeight);
    for (final config in configs) {
      state = state._add(
        config.shape,
        config.x,
        config.y,
        config.width > 0 ? config.width : 60,
        config.height > 0 ? config.height : 60,
        select: false,
      );
    }
    return state;
  }

  final int imageWidth;
  final int imageHeight;
  final List<EditorSlot> slots;
  final int? selectedId;
  final int _nextId;

  EditorSlot? get selected => slotById(selectedId);

  EditorSlot? slotById(int? id) {
    for (final slot in slots) {
      if (slot.id == id) return slot;
    }
    return null;
  }

  int numberOf(int id) => slots.indexWhere((slot) => slot.id == id) + 1;

  List<SlotConfig> get slotConfigs => [
        for (var i = 0; i < slots.length; i++)
          SlotConfig(
            slotIndex: i + 1,
            shape: slots[i].shape,
            x: slots[i].x.roundToDouble(),
            y: slots[i].y.roundToDouble(),
            width: slots[i].width.roundToDouble(),
            height: slots[i].height.roundToDouble(),
          ),
      ];

  EditorState select(int? id) => _copy(selectedId: id);

  EditorState addDetected(SlotRect rect) {
    for (final slot in slots) {
      if ((slot.x - rect.x).abs() <= 15 &&
          (slot.y - rect.y).abs() <= 15 &&
          (slot.width - rect.width).abs() <= 20 &&
          (slot.height - rect.height).abs() <= 20) {
        return select(slot.id);
      }
    }
    return _add(SlotShape.rect, rect.x.toDouble(), rect.y.toDouble(), rect.width.toDouble(), rect.height.toDouble());
  }

  EditorState addRect() {
    final width = _jsRound(math.max(60, imageWidth * 0.45));
    final height = _jsRound(math.max(60, math.min(imageHeight * 0.22, width * 0.75)));
    final offset = _cascadeOffset();
    return _add(
      SlotShape.rect,
      math.min(offset, math.max(0, imageWidth - width)),
      math.min(offset, math.max(0, imageHeight - height)),
      width,
      height,
    );
  }

  EditorState addCircle() {
    final size = _jsRound(math.max(60, math.min(imageWidth, imageHeight) * 0.28));
    final offset = _cascadeOffset();
    return _add(
      SlotShape.circle,
      math.min(offset, math.max(0, imageWidth - size)),
      math.min(offset, math.max(0, imageHeight - size)),
      size,
      size,
    );
  }

  EditorState duplicate(int id) {
    final source = slotById(id);
    if (source == null) return this;
    final width = math.max(minSlotSide, _jsRound(source.width));
    final height = math.max(minSlotSide, _jsRound(source.height));
    final gap = math.max(12, _jsRound(height * 0.08));

    double clampX(double x) => math.max(0, math.min(x, math.max(0, imageWidth - width)));
    double clampY(double y) => math.max(0, math.min(y, math.max(0, imageHeight - height)));

    final below = _jsRound(source.y + height + gap);
    if (below + height <= imageHeight) {
      return _add(source.shape, clampX(_jsRound(source.x)), below, width, height);
    }
    final right = _jsRound(source.x + width + gap);
    if (right + width <= imageWidth) {
      return _add(source.shape, right, clampY(_jsRound(source.y)), width, height);
    }
    final shift = math.max(16, _jsRound(math.min(width, height) * 0.15));
    return _add(source.shape, clampX(_jsRound(source.x + shift)), clampY(_jsRound(source.y + shift)), width, height);
  }

  EditorState remove(int id) {
    return _copy(slots: [...slots.where((slot) => slot.id != id)], selectedId: null);
  }

  EditorState move(int id, Offset delta) {
    return _update(id, (slot) {
      final maxX = math.max(0.0, imageWidth - slot.width);
      final maxY = math.max(0.0, imageHeight - slot.height);
      return slot.copyWith(
        x: (slot.x + delta.dx).clamp(0.0, maxX),
        y: (slot.y + delta.dy).clamp(0.0, maxY),
      );
    });
  }

  EditorState resize(int id, SlotCorner corner, Offset delta) {
    final movesLeft = corner == SlotCorner.topLeft || corner == SlotCorner.bottomLeft;
    final movesTop = corner == SlotCorner.topLeft || corner == SlotCorner.topRight;

    return _update(id, (slot) {
      final w = imageWidth.toDouble();
      final h = imageHeight.toDouble();

      if (slot.shape == SlotShape.circle) {
        final grow = ((movesLeft ? -delta.dx : delta.dx) + (movesTop ? -delta.dy : delta.dy)) / 2;
        final anchorX = movesLeft ? slot.x + slot.width : slot.x;
        final anchorY = movesTop ? slot.y + slot.height : slot.y;
        final room = math.min(movesLeft ? anchorX : w - anchorX, movesTop ? anchorY : h - anchorY);
        final size = (slot.width + grow).clamp(math.min(minSlotSide, room), math.max(minSlotSide, room)).toDouble();
        return slot.copyWith(
          x: movesLeft ? anchorX - size : anchorX,
          y: movesTop ? anchorY - size : anchorY,
          width: size,
          height: size,
        );
      }

      var left = slot.x, top = slot.y, right = slot.x + slot.width, bottom = slot.y + slot.height;
      if (movesLeft) {
        left = (left + delta.dx).clamp(0.0, math.max(0.0, right - minSlotSide));
      } else {
        right = (right + delta.dx).clamp(math.min(w, left + minSlotSide), w);
      }
      if (movesTop) {
        top = (top + delta.dy).clamp(0.0, math.max(0.0, bottom - minSlotSide));
      } else {
        bottom = (bottom + delta.dy).clamp(math.min(h, top + minSlotSide), h);
      }
      return slot.copyWith(x: left, y: top, width: right - left, height: bottom - top);
    });
  }

  EditorState settle(int id) {
    return _update(id, (slot) {
      final width = slot.width.roundToDouble();
      return slot.copyWith(
        x: slot.x.roundToDouble(),
        y: slot.y.roundToDouble(),
        width: width,
        height: slot.shape == SlotShape.circle ? width : slot.height.roundToDouble(),
      );
    });
  }

  TemplateInput toTemplateInput({
    required String name,
    required String description,
    required bool isOverlay,
    TemplateStatus? status,
    TemplateAccess? accessLevel,
    Uint8List? background,
    String backgroundFilename = 'background.png',
  }) {
    return TemplateInput(
      name: name.trim(),
      description: description.trim(),
      slotConfigs: slotConfigs,
      isOverlay: isOverlay,
      status: status,
      accessLevel: accessLevel,
      backgroundBytes: background,
      backgroundFilename: backgroundFilename,
    );
  }

  double _cascadeOffset() {
    final step = _jsRound(math.max(16, math.min(imageWidth, imageHeight) * 0.03));
    return step + slots.length * step;
  }

  EditorState _add(SlotShape shape, double x, double y, double width, double height, {bool select = true}) {
    final EditorSlot slot;
    if (shape == SlotShape.circle) {
      final size = 2.0 * math.max(15, _jsRound(math.min(width, height) / 2));
      slot = EditorSlot(id: _nextId, shape: shape, x: _jsRound(x), y: _jsRound(y), width: size, height: size);
    } else {
      slot = EditorSlot(
        id: _nextId,
        shape: shape,
        x: _jsRound(x),
        y: _jsRound(y),
        width: math.max(minSlotSide, _jsRound(width)),
        height: math.max(minSlotSide, _jsRound(height)),
      );
    }
    return _copy(slots: [...slots, slot], selectedId: select ? slot.id : selectedId, nextId: _nextId + 1);
  }

  EditorState _update(int id, EditorSlot Function(EditorSlot slot) change) {
    if (slotById(id) == null) return this;
    return _copy(slots: [for (final slot in slots) slot.id == id ? change(slot) : slot]);
  }

  EditorState _copy({List<EditorSlot>? slots, Object? selectedId = _keep, int? nextId}) {
    return EditorState._(
      imageWidth: imageWidth,
      imageHeight: imageHeight,
      slots: List.unmodifiable(slots ?? this.slots),
      selectedId: identical(selectedId, _keep) ? this.selectedId : selectedId as int?,
      nextId: nextId ?? _nextId,
    );
  }

  static const _keep = Object();
}

// Math.round di JavaScript: .5 selalu dibulatkan ke atas, termasuk untuk angka negatif.
double _jsRound(num value) => (value + 0.5).floorToDouble();

@immutable
class EditorViewport {
  const EditorViewport({required this.imageWidth, required this.imageHeight, required this.scale});

  factory EditorViewport.fit({
    required int imageWidth,
    required int imageHeight,
    required double maxWidth,
    required double maxHeight,
  }) {
    final scale = math.min(maxWidth / imageWidth, maxHeight / imageHeight);
    return EditorViewport(imageWidth: imageWidth, imageHeight: imageHeight, scale: scale);
  }

  final int imageWidth;
  final int imageHeight;

  final double scale;

  Size get displaySize => Size(imageWidth * scale, imageHeight * scale);

  Offset toImage(Offset screen) => screen / scale;

  Offset toImageDelta(Offset screenDelta) => screenDelta / scale;

  Rect toScreen(EditorSlot slot) =>
      Rect.fromLTWH(slot.x * scale, slot.y * scale, slot.width * scale, slot.height * scale);
}
