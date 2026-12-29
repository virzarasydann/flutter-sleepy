import 'dart:convert';
import 'dart:typed_data';

import '../../../core/utils/asset_url.dart';
import '../../../core/utils/json_read.dart';
import 'slot_config.dart';

enum TemplateStatus { draft, published, disabled }

enum TemplateAccess { guest, user }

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

  final String backgroundUrl;
  final int slot;

  final List<SlotConfig> slotConfigs;

  final bool isOverlay;
  final TemplateStatus status;
  final TemplateAccess accessLevel;
  final String? ownerId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get backgroundImageUrl => resolveAssetUrl(backgroundUrl);

  bool get hasSlots => slotConfigs.isNotEmpty;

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

  final TemplateStatus? status;
  final TemplateAccess? accessLevel;

  final Uint8List? backgroundBytes;
  final String backgroundFilename;
}
