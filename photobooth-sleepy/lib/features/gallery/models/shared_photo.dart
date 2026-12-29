import '../../../core/utils/json_read.dart';

enum ShareVariant { original, compressed }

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

  final bool originalPending;
  final String? templateName;
  final DateTime? expiresAt;
  final int? width;
  final int? height;
  final int? originalBytes;
  final int? compressedBytes;
}
