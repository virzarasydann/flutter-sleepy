import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:photobooth_sleepy/features/photobooth/domain/capture_session.dart';
import 'package:photobooth_sleepy/features/templates/domain/slot_config.dart';
import 'package:photobooth_sleepy/features/templates/domain/template.dart';

PhotoboothTemplate templateWithSlots(String id, List<int> slotIndexes) {
  return PhotoboothTemplate(
    id: id,
    name: 'Template $id',
    description: '',
    backgroundUrl: '',
    slot: slotIndexes.length,
    slotConfigs: [
      for (final index in slotIndexes)
        SlotConfig(slotIndex: index, shape: SlotShape.rect, x: 0, y: 0, width: 300, height: 200),
    ],
    isOverlay: false,
    status: TemplateStatus.published,
    accessLevel: TemplateAccess.guest,
  );
}

Uint8List photo(int marker) => Uint8List.fromList([marker]);

void main() {
  final template = templateWithSlots('a', [1, 2, 3]);

  test('jumlah foto yang dibutuhkan sama dengan jumlah slot', () {
    final session = CaptureSession.start(template);

    expect(session.requiredCount, 3);
    expect(session.filledCount, 0);
    expect(session.activeSlot?.slotIndex, 1);
    expect(session.isComplete, isFalse);
  });

  test('foto masuk ke slot aktif lalu slot aktif maju', () {
    var session = CaptureSession.start(template).capture(photo(1));
    expect(session.photoFor(1), photo(1));
    expect(session.activeSlot?.slotIndex, 2);

    session = session.capture(photo(2)).capture(photo(3));
    expect(session.filledCount, 3);
    expect(session.isComplete, isTrue);
    expect(session.activeSlot, isNull);
  });

  test('slotIndex tidak berurutan tetap diisi menurut urutan slot', () {
    var session = CaptureSession.start(templateWithSlots('b', [2, 5]));
    expect(session.activeSlot?.slotIndex, 2);
    session = session.capture(photo(1));
    expect(session.activeSlot?.slotIndex, 5);
  });

  test('retake mengganti foto slot itu saja', () {
    var session = CaptureSession.start(template).capture(photo(1)).capture(photo(2)).capture(photo(3));

    session = session.retake(2);
    expect(session.retakeSlotIndex, 2);
    expect(session.activeSlot?.slotIndex, 2);
    // Foto lama tetap ada sampai diganti.
    expect(session.photoFor(2), photo(2));

    session = session.capture(photo(9));
    expect(session.photoFor(1), photo(1));
    expect(session.photoFor(2), photo(9));
    expect(session.photoFor(3), photo(3));
    expect(session.retakeSlotIndex, isNull);
    expect(session.isComplete, isTrue);
  });

  test('retake di tengah sesi kembali ke slot kosong berikutnya', () {
    var session = CaptureSession.start(template).capture(photo(1)).capture(photo(2));
    session = session.retake(1).capture(photo(7));

    expect(session.photoFor(1), photo(7));
    expect(session.activeSlot?.slotIndex, 3);
  });

  test('batal retake tidak mengubah foto', () {
    final session = CaptureSession.start(template).capture(photo(1)).retake(1).cancelRetake();

    expect(session.retakeSlotIndex, isNull);
    expect(session.photoFor(1), photo(1));
    expect(session.activeSlot?.slotIndex, 2);
  });

  test('retake slot yang belum terisi atau tidak ada ditolak', () {
    final session = CaptureSession.start(template).capture(photo(1));

    expect(() => session.retake(3), throwsStateError);
    expect(() => session.retake(99), throwsStateError);
  });

  test('sesi tidak bisa lanjut ke hasil sebelum semua slot terisi', () {
    final session = CaptureSession.start(template).capture(photo(1));

    expect(session.isComplete, isFalse);
    expect(() => session.orderedPhotos, throwsStateError);

    final done = session.capture(photo(2)).capture(photo(3));
    expect(done.orderedPhotos, [photo(1), photo(2), photo(3)]);
  });

  test('capture saat semua slot penuh ditolak', () {
    final done = CaptureSession.start(templateWithSlots('c', [1])).capture(photo(1));

    expect(() => done.capture(photo(2)), throwsStateError);
  });

  test('mengganti template mengosongkan foto lama', () {
    final session = CaptureSession.start(template).capture(photo(1)).capture(photo(2));
    final other = session.changeTemplate(templateWithSlots('d', [1, 2]));

    expect(other.template.id, 'd');
    expect(other.filledCount, 0);
    expect(other.photoFor(1), isNull);
    expect(other.activeSlot?.slotIndex, 1);
  });

  test('template tanpa slot tidak bisa dipakai', () {
    expect(() => CaptureSession.start(templateWithSlots('e', [])), throwsArgumentError);
  });
}
