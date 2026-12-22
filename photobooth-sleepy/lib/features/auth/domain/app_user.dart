import '../../../core/auth/role.dart';
import '../../../core/utils/json_read.dart';

/// Akun pengguna. Dipakai untuk user login (`/auth/*`) dan daftar akun Super Admin (`/users`).
///
/// Response auth membawa nama role (`role: "Admin"`), sedangkan `/users` membawa
/// `idRole`. Password tidak pernah ikut di model ini.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.roleName,
    this.idRole,
    this.isActive = true,
    this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final role = json['role'];
    return AppUser(
      id: readString(json['id']),
      name: readString(json['name']),
      email: readString(json['email']),
      // role bisa berupa nama atau objek { id, name }.
      roleName: role is Map ? readStringOrNull(role['name']) : readStringOrNull(role),
      idRole: readStringOrNull(json['idRole']) ?? (role is Map ? readStringOrNull(role['id']) : null),
      isActive: readBool(json['isActive'], true),
      createdAt: readDateTime(json['createdAt']),
    );
  }

  final String id;
  final String name;
  final String email;
  final String? roleName;
  final String? idRole;
  final bool isActive;
  final DateTime? createdAt;

  /// Null bila role tidak dikenal aplikasi atau response tidak membawa nama role.
  Role? get role => Role.fromBackendName(roleName);
}
