import '../../../core/utils/json_read.dart';

/// Varian file share: compressed (JPG, pratinjau cepat) atau original (PNG, unduhan penuh).
enum ShareVariant { original, compressed }

/// Jawaban `POST /galleries/share`.
///
/// Alur web: upload versi JPG dulu untuk QR, lalu bila [originalReady] false dan
/// [uploadSecret] ada, upload PNG asli ke `/galleries/share/:token/original`.
class ShareUpload {
  const ShareUpload({
    required this.token,
    required this.originalReady,
    this.uploadSecret,
    this.expiresAt,
    this.width,
    this.height,
  });

  factory ShareUpload.fromJson(Map<String, dynamic> json) {
    return ShareUpload(
      token: readString(json['token']),
      originalReady: readBool(json['originalReady']),
      uploadSecret: readStringOrNull(json['uploadSecret']),
      expiresAt: readDateTime(json['expiresAt']),
      width: readIntOrNull(json['width']),
      height: readIntOrNull(json['height']),
    );
  }

  final String token;
  final bool originalReady;
  final String? uploadSecret;
  final DateTime? expiresAt;
  final int? width;
  final int? height;

  bool get needsOriginalUpload => !originalReady && uploadSecret != null;
}

/// Metadata foto share publik dari `GET /galleries/share/:token`.
class SharedPhoto {
  const SharedPhoto({
    required this.hasOriginal,
    required this.hasCompressed,
    required this.originalPending,
    this.templateName,
    this.expiresAt,
    this.width,
    this.height,
    this.originalBytes,
    this.compressedBytes,
  });

  factory SharedPhoto.fromJson(Map<String, dynamic> json) {
    return SharedPhoto(
      // Web menganggap file asli ada kecuali server bilang false.
      hasOriginal: readBool(json['hasOriginal'], true),
      hasCompressed: readBool(json['hasCompressed']),
      originalPending: readBool(json['originalPending']),
      templateName: readStringOrNull(json['templateName']),
      expiresAt: readDateTime(json['expiresAt']),
      width: readIntOrNull(json['width']),
      height: readIntOrNull(json['height']),
      originalBytes: readIntOrNull(json['originalBytes']),
      compressedBytes: readIntOrNull(json['compressedBytes']),
    );
  }

  final bool hasOriginal;
  final bool hasCompressed;

  /// File asli belum selesai diupload; web memeriksa ulang beberapa kali.
  final bool originalPending;
  final String? templateName;
  final DateTime? expiresAt;
  final int? width;
  final int? height;
  final int? originalBytes;
  final int? compressedBytes;
}
