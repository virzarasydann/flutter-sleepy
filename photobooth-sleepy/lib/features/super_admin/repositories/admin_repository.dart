import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json_read.dart';
import '../../../shared/models/menu_item.dart';
import '../../auth/models/app_user.dart';
import '../models/ai_log.dart';
import '../models/role_item.dart';
import 'demo_ai_logs.dart';

class AdminRepository {
  const AdminRepository(this._api);

  final ApiClient _api;

  Future<List<MenuItem>> myMenus() => _list('/menus/me', MenuItem.fromJson);

  Future<List<MenuItem>> menus() => _list('/menus', MenuItem.fromJson);

  Future<MenuItem> createMenu(String code, MenuInput input) async {
    final body = await _api.post('/menus', data: {'code': code, ...input.toJson()});
    return MenuItem.fromJson(requireMap(body));
  }

  Future<MenuItem> updateMenu(String id, MenuInput input) async {
    return MenuItem.fromJson(requireMap(await _api.patch(_path('/menus', id), data: input.toJson())));
  }

  Future<MenuItem> setMenuActive(String id, bool isActive) async {
    return MenuItem.fromJson(requireMap(await _api.patch(_path('/menus', id), data: {'isActive': isActive})));
  }

  Future<MenuItem> setMenuRoles(String id, List<String> roleIds) async {
    final body = await _api.put('${_path('/menus', id)}/roles', data: {'roleIds': roleIds});
    return MenuItem.fromJson(requireMap(body));
  }

  Future<void> deleteMenu(String id) => _api.delete(_path('/menus', id));

  Future<List<AppUser>> users() => _list('/users', AppUser.fromJson);

  Future<AppUser> user(String id) async => AppUser.fromJson(requireMap(await _api.get(_path('/users', id))));

  Future<AppUser> createUser({
    required String name,
    required String email,
    required String password,
    required String idRole,
    bool isActive = true,
  }) async {
    final body = await _api.post('/users', data: {
      'name': name,
      'email': email,
      'password': password,
      'idRole': idRole,
      'isActive': isActive,
    });
    return AppUser.fromJson(requireMap(body));
  }

  Future<AppUser> updateUser(
    String id, {
    String? name,
    String? email,
    String? password,
    String? idRole,
    bool? isActive,
  }) async {
    final body = await _api.patch(_path('/users', id), data: {
      'name': ?name,
      'email': ?email,
      if (password != null && password.isNotEmpty) 'password': password,
      'idRole': ?idRole,
      'isActive': ?isActive,
    });
    return AppUser.fromJson(requireMap(body));
  }

  Future<void> deleteUser(String id) => _api.delete(_path('/users', id));

  Future<List<RoleItem>> roles() => _list('/roles', RoleItem.fromJson);

  Future<RoleItem> role(String id) async => RoleItem.fromJson(requireMap(await _api.get(_path('/roles', id))));

  Future<RoleItem> createRole({required String name, required String status}) async {
    final body = await _api.post('/roles', data: {'name': name, 'status': status});
    return RoleItem.fromJson(requireMap(body));
  }

  Future<RoleItem> updateRole(String id, {String? name, String? status}) async {
    final body = await _api.patch(_path('/roles', id), data: {'name': ?name, 'status': ?status});
    return RoleItem.fromJson(requireMap(body));
  }

  Future<void> deleteRole(String id) => _api.delete(_path('/roles', id));

  Future<List<AiLog>> aiLogs() async {
    if (AppConfig.demoLogAi) return demoAiLogs;
    final body = await _api.get('/histories-log-ai');
    final list = body is Map ? body['data'] : body;
    return readMapList(list).map(AiLog.fromJson).toList();
  }

  Future<AiLog> aiLog(String id) async {
    return AiLog.fromJson(requireMap(await _api.get(_path('/histories-log-ai', id))));
  }

  Future<List<T>> _list<T>(String path, T Function(Map<String, dynamic>) fromJson) async {
    return requireMapList(await _api.get(path)).map(fromJson).toList();
  }

  String _path(String base, String id) => '$base/${Uri.encodeComponent(id)}';
}

class MenuInput {
  const MenuInput({
    required this.label,
    required this.path,
    required this.icon,
    required this.section,
    required this.sortOrder,
    this.badgeText = '',
    this.badgeVariant = '',
    this.isActive = true,
  });

  final String label;
  final String path;
  final String icon;
  final MenuSection section;
  final int sortOrder;
  final String badgeText;
  final String badgeVariant;
  final bool isActive;

  Map<String, dynamic> toJson() {
    final badge = badgeText.trim();
    final variant = badgeVariant.trim();
    return {
      'label': label.trim(),
      'path': path,
      'icon': icon,
      'section': section.name,
      'sortOrder': sortOrder,
      'badgeText': badge.isEmpty ? null : badge,
      'badgeVariant': badge.isEmpty || variant.isEmpty ? null : variant,
      'isActive': isActive,
    };
  }
}

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(apiClientProvider)),
);
