import 'dart:typed_data';

import '../../templates/domain/slot_config.dart';
import '../../templates/domain/template.dart';

/// Sesi foto untuk satu template: satu foto per slot, disimpan menurut slotIndex.
///
/// Objek ini tidak bisa diubah; setiap aksi mengembalikan sesi baru, sehingga
/// layar cukup menyimpan sesi terbaru di provider.
class CaptureSession {
  const CaptureSession._({
    required this.template,
    required this._photos,
    this.retakeSlotIndex,
  });

  /// Sesi kosong untuk [template]. Template tanpa slot tidak bisa dipakai photobooth.
  factory CaptureSession.start(PhotoboothTemplate template) {
    if (!template.hasSlots) {
      throw ArgumentError.value(template.id, 'template', 'Template belum punya slot foto');
    }
    return CaptureSession._(template: template, photos: const {});
  }

  final PhotoboothTemplate template;
  final Map<int, Uint8List> _photos;

  /// Slot yang sedang difoto ulang, atau null bila tidak sedang retake.
  final int? retakeSlotIndex;

  /// Sudah diurutkan menurut slotIndex di model template.
  List<SlotConfig> get slots => template.slotConfigs;

  int get requiredCount => slots.length;

  int get filledCount => slots.where((slot) => _photos.containsKey(slot.slotIndex)).length;

  bool get isComplete => filledCount == requiredCount;

  bool get isRetaking => retakeSlotIndex != null;

  /// Slot yang akan diisi jepretan berikutnya: slot retake, atau slot kosong pertama.
  /// Null bila semua slot terisi dan tidak sedang retake.
  SlotConfig? get activeSlot {
    final retake = retakeSlotIndex;
    if (retake != null) return slots.firstWhere((slot) => slot.slotIndex == retake);
    for (final slot in slots) {
      if (!_photos.containsKey(slot.slotIndex)) return slot;
    }
    return null;
  }

  Uint8List? photoFor(int slotIndex) => _photos[slotIndex];

  /// Foto menurut urutan slot, untuk composite. Hanya boleh dipanggil saat sesi lengkap.
  List<Uint8List> get orderedPhotos {
    if (!isComplete) throw StateError('Masih ada slot yang belum difoto');
    return [for (final slot in slots) _photos[slot.slotIndex]!];
  }

  /// Menyimpan foto ke slot aktif. Retake selesai setelah foto penggantinya masuk.
  CaptureSession capture(Uint8List photo) {
    final slot = activeSlot;
    if (slot == null) throw StateError('Semua slot sudah terisi');
    return CaptureSession._(
      template: template,
      photos: Map.unmodifiable({..._photos, slot.slotIndex: photo}),
    );
  }

  /// Memilih slot yang sudah terisi untuk difoto ulang. Foto lama tetap ada sampai diganti.
  CaptureSession retake(int slotIndex) {
    if (!_photos.containsKey(slotIndex)) {
      throw StateError('Slot $slotIndex belum punya foto untuk diulang');
    }
    return CaptureSession._(template: template, photos: _photos, retakeSlotIndex: slotIndex);
  }

  CaptureSession cancelRetake() => CaptureSession._(template: template, photos: _photos);

  /// Template lain berarti slot lain, jadi foto lama dibuang.
  CaptureSession changeTemplate(PhotoboothTemplate other) => CaptureSession.start(other);
}
