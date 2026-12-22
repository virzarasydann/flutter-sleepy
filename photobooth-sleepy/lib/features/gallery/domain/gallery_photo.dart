import '../../../core/utils/asset_url.dart';
import '../../../core/utils/json_read.dart';

/// Foto hasil yang tersimpan di galeri akun user login.
class GalleryPhoto {
  const GalleryPhoto({
    required this.id,
    required this.path,
    this.userId,
    this.templateId,
    this.width,
    this.height,
    this.createdAt,
  });

  factory GalleryPhoto.fromJson(Map<String, dynamic> json) {
    return GalleryPhoto(
      id: readString(json['id']),
      path: readString(json['path']),
      userId: readStringOrNull(json['idUsers']),
      templateId: readStringOrNull(json['idTemplates']),
      width: readIntOrNull(json['width']),
      height: readIntOrNull(json['height']),
      createdAt: readDateTime(json['createdAt']),
    );
  }

  final String id;

  /// Path apa adanya dari server, biasanya `uploads/galleries/...`.
  final String path;
  final String? userId;
  final String? templateId;
  final int? width;
  final int? height;
  final DateTime? createdAt;

  String get imageUrl => resolveAssetUrl(path);
}
