import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/multipart.dart';
import '../../../core/utils/json_read.dart';
import '../models/template.dart';

class TemplatesRepository {
  const TemplatesRepository(this._api);

  final ApiClient _api;

  Future<List<PhotoboothTemplate>> list() => _list('/templates');

  Future<List<PhotoboothTemplate>> mine() => _list('/templates/mine');

  Future<List<PhotoboothTemplate>> manage() => _list('/templates/manage');

  Future<PhotoboothTemplate> detail(String id) async {
    return PhotoboothTemplate.fromJson(requireMap(await _api.get('/templates/${Uri.encodeComponent(id)}')));
  }

  Future<PhotoboothTemplate> create(TemplateInput input) async {
    final body = await _api.post('/templates', data: _form(input));
    return PhotoboothTemplate.fromJson(requireMap(body));
  }

  Future<PhotoboothTemplate> update(String id, TemplateInput input) async {
    final body = await _api.patch('/templates/${Uri.encodeComponent(id)}', data: _form(input));
    return PhotoboothTemplate.fromJson(requireMap(body));
  }

  Future<PhotoboothTemplate> updateSettings(String id, {TemplateStatus? status, TemplateAccess? accessLevel}) async {
    final body = await _api.patch(
      '/templates/${Uri.encodeComponent(id)}',
      data: FormData.fromMap({
        if (status != null) 'status': status.name,
        if (accessLevel != null) 'accessLevel': accessLevel.name,
      }),
    );
    return PhotoboothTemplate.fromJson(requireMap(body));
  }

  Future<void> delete(String id) => _api.delete('/templates/${Uri.encodeComponent(id)}');

  Future<List<PhotoboothTemplate>> _list(String path) async {
    return requireMapList(await _api.get(path)).map(PhotoboothTemplate.fromJson).toList();
  }

  // Multipart tidak mendukung array objek, jadi slotConfigs dikirim sebagai JSON string.
  FormData _form(TemplateInput input) {
    final background = input.backgroundBytes;
    return FormData.fromMap({
      'name': input.name,
      'description': input.description,
      'slot': input.slotConfigs.length.toString(),
      'isOverlay': input.isOverlay.toString(),
      'slotConfigs': jsonEncode(input.slotConfigs.map((slot) => slot.toJson()).toList()),
      if (input.status != null) 'status': input.status!.name,
      if (input.accessLevel != null) 'accessLevel': input.accessLevel!.name,
      if (background != null) 'background': imageMultipart(background, input.backgroundFilename),
    });
  }
}

final templatesRepositoryProvider = Provider<TemplatesRepository>(
  (ref) => TemplatesRepository(ref.watch(apiClientProvider)),
);
