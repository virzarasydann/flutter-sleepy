import '../router/route_paths.dart';

enum Role {
  guest(null),
  user('User'),
  admin('Admin'),
  superAdmin('Super Admin');

  const Role(this.backendName);

  final String? backendName;

  bool get isLoggedIn => this != Role.guest;

  String get label => switch (this) {
        Role.guest => 'Tamu',
        Role.user => 'Member Studio',
        Role.admin => 'Administrator',
        Role.superAdmin => 'Super Admin',
      };

  String get homePath => RoutePaths.home;

  static Role? fromBackendName(String? name) {
    for (final role in Role.values) {
      if (role.backendName != null && role.backendName == name) return role;
    }
    return null;
  }
}
