import 'dart:typed_data';

import 'package:dio/dio.dart';

/// File gambar untuk multipart upload.
///
/// Content-Type diisi dari ekstensi nama file. Tanpa ini Dio mengirim
/// `application/octet-stream`, yang bisa ditolak filter gambar di server.
MultipartFile imageMultipart(Uint8List bytes, String filename) {
  return MultipartFile.fromBytes(
    bytes,
    filename: filename,
    contentType: DioMediaType.parse(_mimeFor(filename)),
  );
}

String _mimeFor(String filename) {
  final extension = filename.split('.').last.toLowerCase();
  return switch (extension) {
    'jpg' || 'jpeg' => 'image/jpeg',
    'webp' => 'image/webp',
    _ => 'image/png',
  };
}
