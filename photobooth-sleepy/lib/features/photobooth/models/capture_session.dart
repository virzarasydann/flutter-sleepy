import 'dart:typed_data';

import '../../templates/models/slot_config.dart';
import '../../templates/models/template.dart';

class CaptureSession {
  const CaptureSession._({
    required this.template,
    required this._photos,
    this.retakeSlotIndex,
  });

  factory CaptureSession.start(PhotoboothTemplate template) {
    if (!template.hasSlots) {
      throw ArgumentError.value(template.id, 'template', 'Template belum punya slot foto');
    }
    return CaptureSession._(template: template, photos: const {});
  }

  final PhotoboothTemplate template;
  final Map<int, Uint8List> _photos;

  final int? retakeSlotIndex;

  List<SlotConfig> get slots => template.slotConfigs;

  int get requiredCount => slots.length;

  int get filledCount => slots.where((slot) => _photos.containsKey(slot.slotIndex)).length;

  bool get isComplete => filledCount == requiredCount;

  bool get isRetaking => retakeSlotIndex != null;

  SlotConfig? get activeSlot {
    final retake = retakeSlotIndex;
    if (retake != null) return slots.firstWhere((slot) => slot.slotIndex == retake);
    for (final slot in slots) {
      if (!_photos.containsKey(slot.slotIndex)) return slot;
    }
    return null;
  }

  Uint8List? photoFor(int slotIndex) => _photos[slotIndex];

  List<Uint8List> get orderedPhotos {
    if (!isComplete) throw StateError('Masih ada slot yang belum difoto');
    return [for (final slot in slots) _photos[slot.slotIndex]!];
  }

  CaptureSession capture(Uint8List photo) {
    final slot = activeSlot;
    if (slot == null) throw StateError('Semua slot sudah terisi');
    return CaptureSession._(
      template: template,
      photos: Map.unmodifiable({..._photos, slot.slotIndex: photo}),
    );
  }

  CaptureSession retake(int slotIndex) {
    if (!_photos.containsKey(slotIndex)) {
      throw StateError('Slot $slotIndex belum punya foto untuk diulang');
    }
    return CaptureSession._(template: template, photos: _photos, retakeSlotIndex: slotIndex);
  }

  CaptureSession cancelRetake() => CaptureSession._(template: template, photos: _photos);

  CaptureSession changeTemplate(PhotoboothTemplate other) => CaptureSession.start(other);
}
