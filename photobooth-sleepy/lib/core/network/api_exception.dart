/// Jenis kegagalan API yang perlu dibedakan oleh tampilan.
enum ApiErrorType {
  badRequest,
  unauthorized,
  sessionExpired,
  forbidden,
  notFound,
  conflict,
  server,
  network,
  unknown,
}

/// Error API yang sudah diterjemahkan menjadi pesan siap tampil.
class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.message,
    this.statusCode,
  });

  /// Membaca response error NestJS `{ message, error, statusCode }`.
  ///
  /// [hadToken] menandai request yang membawa token. 401 pada request bertoken
  /// berarti token kedaluwarsa/ditolak, sedangkan 401 tanpa token (misal login
  /// gagal) tetap memakai pesan dari server.
  factory ApiException.fromResponse(
    int? statusCode,
    Object? body, {
    bool hadToken = false,
  }) {
    final type = _typeFor(statusCode, hadToken);

    if (type == ApiErrorType.sessionExpired) {
      return ApiException(type: type, message: sessionExpiredMessage, statusCode: statusCode);
    }

    // Pesan teknis 5xx dari server tidak berguna untuk pengguna.
    final serverMessage = type == ApiErrorType.server ? null : _readMessage(body);
    return ApiException(
      type: type,
      message: serverMessage ?? _defaultMessages[type]!,
      statusCode: statusCode,
    );
  }

  /// Request gagal tanpa response: offline, timeout, atau server tidak terjangkau.
  factory ApiException.network() {
    return ApiException(
      type: ApiErrorType.network,
      message: _defaultMessages[ApiErrorType.network]!,
    );
  }

  /// Response sukses tetapi bentuknya tidak seperti yang diharapkan parser.
  factory ApiException.invalidFormat() {
    return const ApiException(
      type: ApiErrorType.unknown,
      message: 'Format data dari server tidak dikenali.',
    );
  }

  // Pesan bawaan disamakan dengan apiClient.js di web.
  static const sessionExpiredMessage = 'Sesi berakhir, silakan login kembali.';

  static const _defaultMessages = {
    ApiErrorType.badRequest: 'Data yang dikirim tidak valid.',
    ApiErrorType.unauthorized: 'Anda perlu login terlebih dahulu.',
    ApiErrorType.sessionExpired: sessionExpiredMessage,
    ApiErrorType.forbidden: 'Anda tidak memiliki akses ke fitur ini.',
    ApiErrorType.notFound: 'Data tidak ditemukan.',
    ApiErrorType.conflict: 'Data sudah terdaftar.',
    ApiErrorType.server: 'Terjadi kesalahan pada server. Coba lagi nanti.',
    ApiErrorType.network: 'Tidak dapat terhubung ke server. Periksa koneksi lalu coba lagi.',
    ApiErrorType.unknown: 'Terjadi kesalahan. Coba lagi.',
  };

  final ApiErrorType type;
  final String message;
  final int? statusCode;

  bool get isSessionExpired => type == ApiErrorType.sessionExpired;

  static ApiErrorType _typeFor(int? statusCode, bool hadToken) {
    if (statusCode == null) return ApiErrorType.network;
    if (statusCode >= 500) return ApiErrorType.server;
    return switch (statusCode) {
      400 => ApiErrorType.badRequest,
      401 => hadToken ? ApiErrorType.sessionExpired : ApiErrorType.unauthorized,
      403 => ApiErrorType.forbidden,
      404 => ApiErrorType.notFound,
      409 => ApiErrorType.conflict,
      _ => ApiErrorType.unknown,
    };
  }

  /// Pesan validasi NestJS bisa berupa array string, digabung jadi satu kalimat.
  static String? _readMessage(Object? body) {
    final raw = body is Map ? body['message'] : body;
    final text = switch (raw) {
      String value => value,
      List<dynamic> values => values.map((value) => value.toString()).join('. '),
      _ => null,
    };
    final trimmed = text?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  @override
  String toString() => 'ApiException($statusCode, $type): $message';
}
