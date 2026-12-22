import '../../core/utils/json_read.dart';

/// Kelompok menu navigasi; backend hanya menerima tiga nilai ini.
enum MenuSection { utama, admin, superadmin }

/// Menu navigasi per role dari `/menus`. [path] adalah path web, dipetakan ke
/// route mobile oleh aplikasi.
class MenuItem {
  const MenuItem({
    this.id,
    required this.code,
    required this.label,
    required this.path,
    required this.icon,
    required this.section,
    required this.sortOrder,
    this.badgeText,
    this.badgeVariant,
    this.activePaths = const [],
    this.isActive = true,
    this.roleIds = const [],
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: readStringOrNull(json['id']),
      code: readString(json['code']),
      label: readString(json['label']),
      path: readString(json['path']),
      icon: readString(json['icon'], 'menu'),
      section: MenuSection.values.asNameMap()[json['section']] ?? MenuSection.utama,
      sortOrder: readInt(json['sortOrder']),
      badgeText: readStringOrNull(json['badgeText']),
      badgeVariant: readStringOrNull(json['badgeVariant']),
      activePaths: readStringList(json['activePaths']),
      isActive: readBool(json['isActive'], true),
      roleIds: readStringList(json['roleIds']),
    );
  }

  /// Null untuk menu yang belum disimpan.
  final String? id;
  final String code;
  final String label;
  final String path;
  final String icon;
  final MenuSection section;
  final int sortOrder;
  final String? badgeText;
  final String? badgeVariant;
  final List<String> activePaths;
  final bool isActive;
  final List<String> roleIds;

  /// Body JSON untuk POST/PATCH `/menus`, tanpa id.
  Map<String, dynamic> toJson() => {
        'code': code,
        'label': label,
        'path': path,
        'icon': icon,
        'section': section.name,
        'sortOrder': sortOrder,
        'badgeText': badgeText ?? '',
        'badgeVariant': badgeVariant ?? '',
        'activePaths': activePaths,
        'isActive': isActive,
        'roleIds': roleIds,
      };
}
