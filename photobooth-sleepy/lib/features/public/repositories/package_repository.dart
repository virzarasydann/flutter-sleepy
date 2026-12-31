import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/json_read.dart';
import '../models/package_item.dart';
import 'demo_packages.dart';

class PackageRepository {
  const PackageRepository(this._api);

  final ApiClient _api;

  Future<List<PackageItem>> list() async {
    if (AppConfig.demoPaket) return demoPackages;
    final body = await _api.get('/package');
    if (body is! Map || body['data'] is! List) throw ApiException.invalidFormat();
    return readMapList(body['data']).map(PackageItem.fromJson).toList();
  }

  Future<PackageItem> detail(String id) async {
    return PackageItem.fromJson(_unwrap(await _api.get(_path(id))));
  }

  Future<PackageItem> create(PackageItem item) async {
    return PackageItem.fromJson(_unwrap(await _api.post('/package', data: item.toJson())));
  }

  Future<PackageItem> update(String id, PackageItem item) async {
    return PackageItem.fromJson(_unwrap(await _api.patch(_path(id), data: item.toJson())));
  }

  Future<void> delete(String id) => _api.delete(_path(id));

  String _path(String id) => '/package/${Uri.encodeComponent(id)}';

  Map<String, dynamic> _unwrap(Object? body) {
    final map = requireMap(body);
    final data = map['data'];
    return data is Map ? Map<String, dynamic>.from(data) : map;
  }
}

final packageRepositoryProvider = Provider<PackageRepository>(
  (ref) => PackageRepository(ref.watch(apiClientProvider)),
);
