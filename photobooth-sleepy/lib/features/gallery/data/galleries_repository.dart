import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/multipart.dart';
import '../../../core/utils/json_read.dart';
import '../domain/gallery_photo.dart';
import '../domain/shared_photo.dart';

export '../domain/shared_photo.dart' show ShareVariant;

/// Endpoint `/galleries`: galeri akun dan share QR hasil foto.
///
/// Pemilik foto selalu diambil backend dari token, jadi `idUsers` tidak pernah dikirim.
class GalleriesRepository {
  const GalleriesRepository(this._api);

  final ApiClient _api;

  // ---- Share QR (boleh guest) ----

  Future<ShareUpload> uploadShare(
    Uint8List bytes, {
    required String filename,
    String? templateId,
    ProgressCallback? onSendProgress,
  }) async {
    final body = await _api.post(
      '/galleries/share',
      data: _photoForm(bytes, filename, templateId),
      onSendProgress: onSendProgress,
    );
    return ShareUpload.fromJson(requireMap(body));
  }

  /// Upload PNG asli memakai secret dari [ShareUpload], tanpa token login (sama seperti web).
  Future<void> uploadShareOriginal({
    required String token,
    required String uploadSecret,
    required Uint8List pngBytes,
    ProgressCallback? onSendProgress,
  }) async {
    await _api.post(
      '${_sharePath(token)}/original',
      data: FormData.fromMap({'file': imageMultipart(pngBytes, 'photobooth-strip.png')}),
      headers: {'x-share-upload-secret': uploadSecret},
      withAuth: false,
      onSendProgress: onSendProgress,
    );
  }

  Future<SharedPhoto> shareMetadata(String token) async {
    return SharedPhoto.fromJson(requireMap(await _api.get(_sharePath(token), withAuth: false)));
  }

  /// URL file share untuk ditampilkan atau diunduh. Tidak melakukan request.
  String shareFileUrl(
    String token, {
    ShareVariant variant = ShareVariant.original,
    bool download = false,
    String baseUrl = AppConfig.apiBaseUrl,
  }) {
    final base = baseUrl.replaceAll(RegExp(r'/+$'), '');
    // Sama seperti web: variant hanya ditulis untuk compressed.
    final query = [
      if (variant == ShareVariant.compressed) 'variant=compressed',
      if (download) 'download=1',
    ].join('&');
    final url = '$base${_sharePath(token)}/file';
    return query.isEmpty ? url : '$url?$query';
  }

  // ---- Galeri akun (wajib login) ----

  Future<GalleryPhoto> upload(
    Uint8List bytes, {
    required String filename,
    String? templateId,
    ProgressCallback? onSendProgress,
  }) async {
    final body = await _api.post(
      '/galleries/upload',
      data: _photoForm(bytes, filename, templateId),
      onSendProgress: onSendProgress,
    );
    return GalleryPhoto.fromJson(requireMap(body));
  }

  Future<List<GalleryPhoto>> list() async {
    return requireMapList(await _api.get('/galleries')).map(GalleryPhoto.fromJson).toList();
  }

  Future<GalleryPhoto> detail(String id) async {
    return GalleryPhoto.fromJson(requireMap(await _api.get('/galleries/${Uri.encodeComponent(id)}')));
  }

  Future<GalleryPhoto> update(String id, {String? templateId}) async {
    final body = await _api.patch(
      '/galleries/${Uri.encodeComponent(id)}',
      // `?templateId`: entri hanya dikirim bila templateId tidak null.
      data: {'idTemplates': ?templateId},
    );
    return GalleryPhoto.fromJson(requireMap(body));
  }

  Future<void> delete(String id) => _api.delete('/galleries/${Uri.encodeComponent(id)}');

  String _sharePath(String token) => '/galleries/share/${Uri.encodeComponent(token)}';

  FormData _photoForm(Uint8List bytes, String filename, String? templateId) {
    return FormData.fromMap({
      'file': imageMultipart(bytes, filename),
      if (templateId != null && templateId.isNotEmpty) 'idTemplates': templateId,
    });
  }
}

final galleriesRepositoryProvider = Provider<GalleriesRepository>(
  (ref) => GalleriesRepository(ref.watch(apiClientProvider)),
);
