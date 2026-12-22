import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/provider_retry.dart';
import '../../auth/presentation/session_provider.dart';
import '../data/templates_repository.dart';
import '../domain/template.dart';

/// Template yang boleh dipakai penanya, persis dari `GET /templates`.
///
/// Aplikasi sengaja tidak menyaring accessLevel; backend yang menentukan isi daftar
/// dari token. Daftar dimuat ulang setiap user berganti (login, logout, sesi berakhir).
final templatesProvider = FutureProvider<List<PhotoboothTemplate>>((ref) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(templatesRepositoryProvider).list();
}, retry: noRetry);

/// Satu template, untuk pratinjau yang dibuka langsung lewat URL tanpa data dari katalog.
final templateDetailProvider = FutureProvider.autoDispose.family<PhotoboothTemplate, String>((ref, id) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(templatesRepositoryProvider).detail(id);
}, retry: noRetry);
