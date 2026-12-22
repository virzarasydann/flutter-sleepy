import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:photobooth_sleepy/core/network/api_client.dart';
import 'package:photobooth_sleepy/core/storage/secure_token_storage.dart';

/// Penyimpanan token di memori, pengganti secure storage selama test.
class FakeTokenStorage implements SecureTokenStorage {
  FakeTokenStorage([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

/// Adapter HTTP palsu: mencatat request terakhir dan menjawab sesuai [respond].
/// Tidak ada request yang keluar ke server.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.respond);

  ResponseBody Function(RequestOptions options) respond;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(Object? body, [int statusCode = 200]) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

/// ApiClient yang terhubung ke [FakeAdapter], untuk test repository.
class FakeApi {
  FakeApi({String? token}) : storage = FakeTokenStorage(token) {
    adapter = FakeAdapter((_) => jsonBody(null));
    client = ApiClient(
      tokenStorage: storage,
      dio: Dio()..httpClientAdapter = adapter,
      baseUrl: 'https://api.test',
    );
  }

  final FakeTokenStorage storage;
  late final FakeAdapter adapter;
  late final ApiClient client;

  /// Atur jawaban server untuk request berikutnya.
  void reply(Object? body, [int statusCode = 200]) {
    adapter.respond = (_) => jsonBody(body, statusCode);
  }

  RequestOptions get request => adapter.lastRequest!;

  FormData get form => request.data as FormData;

  String? field(String name) {
    for (final entry in form.fields) {
      if (entry.key == name) return entry.value;
    }
    return null;
  }

  List<String> get fileFields => form.files.map((entry) => entry.key).toList();
}
