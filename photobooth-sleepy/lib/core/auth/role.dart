import '../router/route_paths.dart';

/// Role pengguna. [backendName] harus sama persis dengan nama role di backend.
/// Guest tidak punya baris role di backend, guest adalah pengunjung tanpa login.
enum Role {
  guest(null),
  user('User'),
  admin('Admin'),
  superAdmin('Super Admin');

  const Role(this.backendName);

  final String? backendName;

  bool get isLoggedIn => this != Role.guest;

  /// Nama role untuk ditampilkan, sama dengan label di web.
  String get label => switch (this) {
        Role.guest => 'Tamu',
        Role.user => 'Member Studio',
        Role.admin => 'Administrator',
        Role.superAdmin => 'Super Admin',
      };

  /// Tujuan home per role, meniru ROLE_HOME di web.
  String get homePath => switch (this) {
        Role.guest => RoutePaths.home,
        Role.user => RoutePaths.photobooth,
        Role.admin => RoutePaths.photobooth,
        Role.superAdmin => RoutePaths.superAdmin,
      };

  /// Mengembalikan null untuk nama yang tidak dikenal (misal role baru buatan
  /// Super Admin), supaya pemanggil memutuskan sendiri cara menanganinya.
  static Role? fromBackendName(String? name) {
    for (final role in Role.values) {
      if (role.backendName != null && role.backendName == name) return role;
    }
    return null;
  }
}
