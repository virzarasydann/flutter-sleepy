import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../../../core/utils/provider_retry.dart';
import '../../auth/presentation/session_provider.dart';
import '../../templates/data/templates_repository.dart';
import '../../templates/domain/template.dart';
import '../../templates/presentation/templates_provider.dart';
import '../domain/slot_region_detect.dart';

/// Decode gambar dan deteksi slot. Bawaannya berjalan di isolate; test menggantinya
/// dengan versi langsung supaya tidak menunggu isolate.
class EditorImageTools {
  const EditorImageTools({required this.decode, required this.detect});

  final Future<SlotDetectionImage> Function(Uint8List bytes) decode;
  final Future<SlotDetection> Function(SlotDetectionImage image, double x, double y) detect;
}

final editorImageToolsProvider = Provider<EditorImageTools>(
  (ref) => const EditorImageTools(decode: decodeDetectionImage, detect: detectSlotInBackground),
);

/// Daftar "Template Saya" untuk Admin.
///
/// Sementara memakai `GET /templates` (keputusan PM 22 Des 2026), karena template
/// lama belum punya ownerId sehingga `GET /templates/mine` masih kosong.
final myTemplatesProvider = FutureProvider.autoDispose<List<PhotoboothTemplate>>((ref) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(templatesRepositoryProvider).list();
}, retry: noRetry);

/// Semua template untuk pengelolaan Super Admin (`GET /templates/manage`).
final manageTemplatesProvider = FutureProvider.autoDispose<List<PhotoboothTemplate>>((ref) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(templatesRepositoryProvider).manage();
}, retry: noRetry);

/// Muat ulang semua daftar template setelah template dibuat, diubah, atau dihapus.
/// [invalidate] berasal dari `ref.invalidate` atau `container.invalidate`.
void refreshTemplateLists(void Function(ProviderOrFamily provider) invalidate) {
  invalidate(templatesProvider);
  invalidate(myTemplatesProvider);
  invalidate(manageTemplatesProvider);
}
