import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/provider_retry.dart';
import '../../../shared/models/menu_item.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/presentation/session_provider.dart';
import '../data/admin_repository.dart';
import '../domain/ai_log.dart';
import '../domain/role_item.dart';

// Semua daftar dimuat ulang bila user berganti, dan dibuang saat layarnya ditutup.

final usersProvider = FutureProvider.autoDispose<List<AppUser>>((ref) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(adminRepositoryProvider).users();
}, retry: noRetry);

final rolesProvider = FutureProvider.autoDispose<List<RoleItem>>((ref) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(adminRepositoryProvider).roles();
}, retry: noRetry);

final menusProvider = FutureProvider.autoDispose<List<MenuItem>>((ref) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(adminRepositoryProvider).menus();
}, retry: noRetry);

final aiLogsProvider = FutureProvider.autoDispose<List<AiLog>>((ref) {
  ref.watch(sessionProvider.select((session) => session.user?.id));
  return ref.watch(adminRepositoryProvider).aiLogs();
}, retry: noRetry);

/// Pesan error server apa adanya, atau [fallback] bila error bukan dari API.
String serverMessage(Object error, String fallback) {
  if (error is ApiException && error.message.trim().isNotEmpty) return error.message;
  return fallback;
}

/// Nama role sistem; namanya dikunci dan tidak bisa dihapus, sama seperti web.
const systemRoleNames = {'Super Admin', 'Admin', 'User'};

/// Role yang boleh diberikan lewat Manajemen Akun.
const assignableRoleNames = {'Admin', 'User'};
