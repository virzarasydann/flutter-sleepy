import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/secure_token_storage.dart';
import 'api_exception.dart';

/// Klien HTTP tunggal untuk API backend.
///
/// Semua method mengembalikan body response apa adanya (Map, List, atau null)
/// dan melempar [ApiException] bila gagal. Parsing model dilakukan di repository.
class ApiClient {
  ApiClient({
    required this._tokenStorage,
    Dio? dio,
    String baseUrl = AppConfig.apiBaseUrl,
  }) : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 20)
      ..receiveTimeout = const Duration(seconds: 60);
    _dio.interceptors.add(InterceptorsWrapper(onRequest: _attachToken));
  }

  static const _withAuthKey = 'withAuth';
  static const _hadTokenKey = 'hadToken';

  final SecureTokenStorage _tokenStorage;
  final Dio _dio;
  final _sessionExpired = StreamController<void>.broadcast();

  /// Berbunyi setiap kali server menolak token (401 pada request bertoken).
  /// Token sudah dihapus saat sinyal ini dikirim.
  Stream<void> get sessionExpired => _sessionExpired.stream;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool withAuth = true,
  }) {
    return _send(() => _dio.get(path, queryParameters: query, options: _options(withAuth)));
  }

  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withAuth = true,
    ProgressCallback? onSendProgress,
  }) {
    return _send(
      () => _dio.post(
        path,
        data: data,
        queryParameters: query,
        options: _options(withAuth, headers: headers),
        onSendProgress: onSendProgress,
      ),
    );
  }

  Future<dynamic> patch(
    String path, {
    Object? data,
    bool withAuth = true,
    ProgressCallback? onSendProgress,
  }) {
    return _send(
      () => _dio.patch(
        path,
        data: data,
        options: _options(withAuth),
        onSendProgress: onSendProgress,
      ),
    );
  }

  Future<dynamic> put(String path, {Object? data, bool withAuth = true}) {
    return _send(() => _dio.put(path, data: data, options: _options(withAuth)));
  }

  Future<dynamic> delete(String path, {Object? data, bool withAuth = true}) {
    return _send(() => _dio.delete(path, data: data, options: _options(withAuth)));
  }

  void dispose() {
    _sessionExpired.close();
    _dio.close();
  }

  Options _options(bool withAuth, {Map<String, String>? headers}) {
    return Options(extra: {_withAuthKey: withAuth}, headers: headers);
  }

  // Token dikirim ke semua endpoint, termasuk endpoint opsional seperti
  // GET /templates, kecuali request yang ditandai withAuth: false (login, register).
  Future<void> _attachToken(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final withAuth = options.extra[_withAuthKey] != false;
    final token = withAuth ? await _tokenStorage.read() : null;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
      options.extra[_hadTokenKey] = true;
    }
    handler.next(options);
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (error) {
      throw await _toApiException(error);
    }
  }

  Future<ApiException> _toApiException(DioException error) async {
    final response = error.response;
    if (response == null) return ApiException.network();

    final exception = ApiException.fromResponse(
      response.statusCode,
      response.data,
      hadToken: error.requestOptions.extra[_hadTokenKey] == true,
    );
    if (exception.isSessionExpired) {
      await _tokenStorage.clear();
      _sessionExpired.add(null);
    }
    return exception;
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(tokenStorage: ref.watch(secureTokenStorageProvider));
  ref.onDispose(client.dispose);
  return client;
});
