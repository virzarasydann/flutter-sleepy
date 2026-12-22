import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../templates/domain/template.dart';
import '../domain/capture_session.dart';

/// Sesi foto yang sedang berjalan, null bila belum memilih template.
///
/// Sengaja tidak terikat ke route maupun sesi login: pindah halaman, aplikasi
/// masuk background, atau token kedaluwarsa tidak menghapus foto yang sudah diambil.
class CaptureSessionController extends Notifier<CaptureSession?> {
  @override
  CaptureSession? build() => null;

  void start(PhotoboothTemplate template) => state = CaptureSession.start(template);

  void capture(Uint8List photo) => state = _require().capture(photo);

  void retake(int slotIndex) => state = _require().retake(slotIndex);

  void cancelRetake() => state = _require().cancelRetake();

  /// Mengakhiri sesi dan membuang semua foto.
  void clear() => state = null;

  CaptureSession _require() {
    final session = state;
    if (session == null) throw StateError('Belum ada sesi foto');
    return session;
  }
}

final captureSessionProvider = NotifierProvider<CaptureSessionController, CaptureSession?>(
  CaptureSessionController.new,
);
