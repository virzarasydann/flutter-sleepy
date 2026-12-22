import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';

import '../../../core/network/api_exception.dart';

/// Mengunduh gambar background template (URL lengkap) sebagai byte, untuk composite.
/// Berupa provider supaya test tidak perlu jaringan.
final templateBackgroundLoaderProvider = Provider<Future<Uint8List> Function(String url)>((ref) {
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 60),
    responseType: ResponseType.bytes,
  ));
  ref.onDispose(dio.close);
  return (url) async {
    if (url.isEmpty) throw const ApiException(type: ApiErrorType.notFound, message: 'Template belum punya gambar background.');
    try {
      final response = await dio.get<List<int>>(url);
      return Uint8List.fromList(response.data ?? const []);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == null) throw ApiException.network();
      throw ApiException(type: ApiErrorType.unknown, message: 'Gambar template gagal dimuat ($status).', statusCode: status);
    }
  };
});

enum DeviceSaveFailureKind { permissionDenied, unsupported, other }

/// Gagal menyimpan ke galeri HP, dengan pesan siap tampil.
class DeviceSaveFailure implements Exception {
  const DeviceSaveFailure(this.kind, this.message);

  final DeviceSaveFailureKind kind;
  final String message;

  @override
  String toString() => 'DeviceSaveFailure($kind): $message';
}

/// Menyimpan PNG ke galeri foto HP. Izin diminta dulu bila belum diberikan.
final deviceGallerySaverProvider = Provider<Future<void> Function(Uint8List png, String name)>(
  (ref) => (png, name) async {
    if (kIsWeb) {
      throw const DeviceSaveFailure(
        DeviceSaveFailureKind.unsupported,
        'Simpan ke galeri hanya tersedia di aplikasi HP.',
      );
    }
    try {
      if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
        throw const DeviceSaveFailure(DeviceSaveFailureKind.permissionDenied, 'Izin menyimpan ke galeri ditolak.');
      }
      await Gal.putImageBytes(png, name: name);
    } on GalException catch (error) {
      throw switch (error.type) {
        GalExceptionType.permissionDenied =>
          const DeviceSaveFailure(DeviceSaveFailureKind.permissionDenied, 'Izin menyimpan ke galeri ditolak.'),
        GalExceptionType.notEnoughSpace =>
          const DeviceSaveFailure(DeviceSaveFailureKind.other, 'Penyimpanan HP penuh.'),
        _ => const DeviceSaveFailure(DeviceSaveFailureKind.other, 'Foto gagal disimpan ke galeri.'),
      };
    }
  },
);
