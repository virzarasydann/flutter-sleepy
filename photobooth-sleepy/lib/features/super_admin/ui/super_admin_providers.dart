import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/provider_retry.dart';
import '../../../shared/models/menu_item.dart';
import '../../auth/models/app_user.dart';
import '../../auth/ui/session_provider.dart';
import '../repositories/admin_repository.dart';
import '../models/ai_log.dart';
import '../models/role_item.dart';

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

String serverMessage(Object error, String fallback) {
  if (error is ApiException && error.message.trim().isNotEmpty) return error.message;
  return fallback;
}

const systemRoleNames = {'Super Admin', 'Admin', 'User'};

const assignableRoleNames = {'Admin', 'User'};
