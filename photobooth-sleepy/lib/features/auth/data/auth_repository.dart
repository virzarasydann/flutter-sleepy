import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/json_read.dart';
import '../domain/app_user.dart';

class LoginResult {
  const LoginResult({required this.accessToken, required this.user});

  final String accessToken;
  final AppUser user;
}

/// Endpoint `/auth`. Repository tidak menyimpan token; itu tugas sesi (Task 3).
class AuthRepository {
  const AuthRepository(this._api);

  final ApiClient _api;

  Future<LoginResult> login({required String email, required String password}) async {
    final body = requireMap(await _api.post(
      '/auth/login',
      data: {'email': email, 'password': password},
      withAuth: false,
    ));
    final token = readStringOrNull(body['access_token']);
    if (token == null) throw ApiException.invalidFormat();
    return LoginResult(accessToken: token, user: AppUser.fromJson(requireMap(body['user'])));
  }

  /// Register selalu menghasilkan akun ber-role User.
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final body = requireMap(await _api.post(
      '/auth/register',
      data: {'name': name, 'email': email, 'password': password},
      withAuth: false,
    ));
    return AppUser.fromJson(requireMap(body['user']));
  }

  Future<AppUser> me() async => AppUser.fromJson(requireMap(await _api.get('/auth/me')));
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
