import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../../../core/auth/role.dart';
import '../../../core/utils/provider_retry.dart';
import '../../auth/ui/session_provider.dart';
import '../../templates/repositories/templates_repository.dart';
import '../../templates/models/template.dart';
import '../../templates/ui/templates_provider.dart';
import '../models/slot_region_detect.dart';

class EditorImageTools {
  const EditorImageTools({required this.decode, required this.detect});

  final Future<SlotDetectionImage> Function(Uint8List bytes) decode;
  final Future<SlotDetection> Function(SlotDetectionImage image, double x, double y) detect;
}

final editorImageToolsProvider = Provider<EditorImageTools>(
  (ref) => const EditorImageTools(decode: decodeDetectionImage, detect: detectSlotInBackground),
);

final myTemplatesProvider = FutureProvider.autoDispose<List<PhotoboothTemplate>>((ref) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  final superAdmin = ref.watch(sessionProvider.select((session) => session.role == Role.superAdmin));
  final repository = ref.watch(templatesRepositoryProvider);
  return superAdmin ? repository.manage() : repository.mine();
}, retry: noRetry);

final manageTemplatesProvider = FutureProvider.autoDispose<List<PhotoboothTemplate>>((ref) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(templatesRepositoryProvider).manage();
}, retry: noRetry);

void refreshTemplateLists(void Function(ProviderOrFamily provider) invalidate) {
  invalidate(templatesProvider);
  invalidate(myTemplatesProvider);
  invalidate(manageTemplatesProvider);
}
