import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../templates/models/template.dart';
import '../models/capture_session.dart';

// Sengaja tidak autoDispose agar foto tidak hilang saat pindah halaman atau sesi berakhir.
class CaptureSessionController extends Notifier<CaptureSession?> {
  @override
  CaptureSession? build() => null;

  void start(PhotoboothTemplate template) => state = CaptureSession.start(template);

  void capture(Uint8List photo) => state = _require().capture(photo);

  void retake(int slotIndex) => state = _require().retake(slotIndex);

  void cancelRetake() => state = _require().cancelRetake();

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
