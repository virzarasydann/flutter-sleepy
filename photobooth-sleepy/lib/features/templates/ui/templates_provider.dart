import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/provider_retry.dart';
import '../../auth/ui/session_provider.dart';
import '../repositories/templates_repository.dart';
import '../models/template.dart';

final templatesProvider = FutureProvider<List<PhotoboothTemplate>>((ref) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(templatesRepositoryProvider).list();
}, retry: noRetry);

final templateDetailProvider = FutureProvider.autoDispose.family<PhotoboothTemplate, String>((ref, id) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(templatesRepositoryProvider).detail(id);
}, retry: noRetry);
