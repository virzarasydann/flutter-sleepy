import 'dart:convert';
import 'dart:typed_data';

import '../../../core/utils/asset_url.dart';
import '../../../core/utils/json_read.dart';
import 'slot_config.dart';

enum TemplateStatus { draft, published, disabled }

/// Siapa yang boleh memakai template: guest (tanpa login) atau user login.
enum TemplateAccess { guest, user }

/// Template photobooth. Nama field mengikuti backend apa adanya.
class PhotoboothTemplate {
  const PhotoboothTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.backgroundUrl,
    required this.slot,
    required this.slotConfigs,
    required this.isOverlay,
    required this.status,
    required this.accessLevel,
    this.ownerId,
    this.createdAt,
    this.updatedAt,
  });

  factory PhotoboothTemplate.fromJson(Map<String, dynamic> json) {
    final slots = _parseSlots(json['slotConfigs'] ?? json['slotsConfig']);
    return PhotoboothTemplate(
      id: readString(json['id']),
      name: readString(json['name']),
      description: readString(json['description']),
      backgroundUrl: readString(json['backgroundUrl']),
      slot: readInt(json['slot'], slots.length),
      slotConfigs: slots,
      isOverlay: json['isOverlay'] == true,
      // Bawaan sama dengan web bila field kosong.
      status: TemplateStatus.values.asNameMap()[json['status']] ?? TemplateStatus.draft,
      accessLevel: TemplateAccess.values.asNameMap()[json['accessLevel']] ?? TemplateAccess.user,
      ownerId: readStringOrNull(json['ownerId']),
      createdAt: readDateTime(json['createdAt']),
      updatedAt: readDateTime(json['updatedAt']),
    );
  }

  final String id;
  final String name;
  final String description;

  /// Path apa adanya dari server, biasanya relatif (`uploads/templates/...`).
  final String backgroundUrl;
  final int slot;

  /// Sudah diurutkan menurut slotIndex, urutan foto saat photobooth.
  final List<SlotConfig> slotConfigs;

  /// true: background digambar di atas foto. false: foto di atas background.
  final bool isOverlay;
  final TemplateStatus status;
  final TemplateAccess accessLevel;
  final String? ownerId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get backgroundImageUrl => resolveAssetUrl(backgroundUrl);

  /// Template tanpa slot tidak bisa dipakai photobooth.
  bool get hasSlots => slotConfigs.isNotEmpty;

  // slotConfigs bisa datang sebagai array atau JSON string; selain itu dianggap kosong.
  static List<SlotConfig> _parseSlots(Object? raw) {
    Object? value = raw;
    if (value is String) {
      try {
        value = jsonDecode(value);
      } on FormatException {
        return const [];
      }
    }
    final maps = readMapList(value);
    final slots = [
      for (var i = 0; i < maps.length; i++) SlotConfig.fromJson(maps[i], fallbackIndex: i + 1),
    ]..sort((a, b) => a.slotIndex.compareTo(b.slotIndex));
    return List.unmodifiable(slots);
  }
}

/// Data yang dikirim editor saat membuat atau mengubah template.
class TemplateInput {
  const TemplateInput({
    required this.name,
    required this.slotConfigs,
    required this.isOverlay,
    this.description = '',
    this.status,
    this.accessLevel,
    this.backgroundBytes,
    this.backgroundFilename = 'background.png',
  });

  final String name;
  final String description;
  final List<SlotConfig> slotConfigs;
  final bool isOverlay;

  /// Null berarti tidak dikirim (server memakai nilai lama/bawaannya).
  final TemplateStatus? status;
  final TemplateAccess? accessLevel;

  /// Null berarti background tidak diganti.
  final Uint8List? backgroundBytes;
  final String backgroundFilename;
}
