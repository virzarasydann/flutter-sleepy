import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/role.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/secure_token_storage.dart';
import '../data/auth_repository.dart';
import '../domain/app_user.dart';

enum SessionStatus { restoring, guest, authenticated }

/// Sumber kebenaran sesi: sedang dipulihkan, guest, atau user login beserta role-nya.
class SessionState {
  const SessionState._(this.status, this.user, this.expired);

  const SessionState.restoring() : this._(SessionStatus.restoring, null, false);

  /// [expired] true bila sesi baru saja berakhir karena token ditolak server.
  const SessionState.guest({bool expired = false}) : this._(SessionStatus.guest, null, expired);

  const SessionState.authenticated(AppUser user) : this._(SessionStatus.authenticated, user, false);

  final SessionStatus status;
  final AppUser? user;
  final bool expired;

  bool get isRestoring => status == SessionStatus.restoring;
  bool get isLoggedIn => status == SessionStatus.authenticated;

  /// Role yang dipakai guard. Akun dengan role yang belum dikenal aplikasi
  /// (misal role baru buatan Super Admin) diperlakukan seperti User.
  Role get role => isLoggedIn ? (user?.role ?? Role.user) : Role.guest;
}

class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    // ApiClient memberi sinyal bila server menolak token di tengah pemakaian.
    final subscription = ref.watch(apiClientProvider).sessionExpired.listen((_) => expire());
    ref.onDispose(subscription.cancel);

    Future.microtask(_restore);
    return const SessionState.restoring();
  }

  SecureTokenStorage get _storage => ref.read(secureTokenStorageProvider);
  AuthRepository get _auth => ref.read(authRepositoryProvider);

  /// Melempar [ApiException] bila gagal; pesannya ditampilkan layar login.
  Future<void> login({required String email, required String password}) async {
    final result = await _auth.login(email: email, password: password);
    await _storage.write(result.accessToken);
    state = SessionState.authenticated(result.user);
  }

  /// Register tidak langsung login, sama seperti web.
  Future<void> register({required String name, required String email, required String password}) {
    return _auth.register(name: name, email: email, password: password);
  }

  Future<void> logout() async {
    await _storage.clear();
    state = const SessionState.guest();
  }

  /// Dipanggil saat token ditolak server. Token sudah dihapus ApiClient.
  void expire() {
    if (state.isLoggedIn || state.isRestoring) state = const SessionState.guest(expired: true);
  }

  /// Menandai pesan "sesi berakhir" sudah ditampilkan ke user.
  void acknowledgeExpired() {
    if (state.expired) state = const SessionState.guest();
  }

  Future<void> _restore() async {
    String? token;
    try {
      token = await _storage.read();
    } catch (error) {
      debugPrint('[session] gagal membaca token: $error');
    }
    if (!ref.mounted || !state.isRestoring) return;
    if (token == null || token.isEmpty) {
      state = const SessionState.guest();
      return;
    }

    try {
      final user = await _auth.me();
      if (ref.mounted) state = SessionState.authenticated(user);
    } on ApiException catch (error) {
      if (!ref.mounted) return;
      if (error.isSessionExpired || error.type == ApiErrorType.unauthorized) {
        await _storage.clear();
        state = const SessionState.guest(expired: true);
      } else {
        // Offline atau server bermasalah: token tetap disimpan dan dicoba lagi
        // saat aplikasi dibuka berikutnya; sementara user masuk sebagai guest.
        debugPrint('[session] gagal memulihkan sesi: $error');
        state = const SessionState.guest();
      }
    }
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);
