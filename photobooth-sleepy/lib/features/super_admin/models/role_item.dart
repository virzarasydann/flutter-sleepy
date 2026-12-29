import '../../../core/utils/json_read.dart';

class RoleItem {
  const RoleItem({required this.id, required this.name, required this.status});

  factory RoleItem.fromJson(Map<String, dynamic> json) {
    return RoleItem(
      id: readString(json['id']),
      name: readString(json['name']),
      status: readString(json['status'], activeStatus),
    );
  }

  static const activeStatus = 'Aktif';
  static const inactiveStatus = 'Tidak Aktif';

  final String id;
  final String name;
  final String status;

  bool get isActive => status == activeStatus;
}
