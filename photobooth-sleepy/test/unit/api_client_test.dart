import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photobooth_sleepy/core/network/api_client.dart';
import 'package:photobooth_sleepy/core/network/api_exception.dart';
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
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.respond);

  final ResponseBody Function(RequestOptions options) respond;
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

ResponseBody jsonBody(Object? body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  late FakeTokenStorage storage;
  late FakeAdapter adapter;
  late ApiClient client;

  ApiClient buildClient(ResponseBody Function(RequestOptions) respond) {
    adapter = FakeAdapter(respond);
    final dio = Dio()..httpClientAdapter = adapter;
    return ApiClient(tokenStorage: storage, dio: dio, baseUrl: 'https://api.test');
  }

  setUp(() => storage = FakeTokenStorage());

  test('mengirim Authorization Bearer bila token ada, termasuk endpoint opsional', () async {
    storage.token = 'token-lama';
    client = buildClient((_) => jsonBody([], 200));

    final result = await client.get('/templates');

    expect(result, isEmpty);
    expect(adapter.lastRequest!.headers['Authorization'], 'Bearer token-lama');
  });

  test('tanpa token tidak ada header Authorization', () async {
    client = buildClient((_) => jsonBody([], 200));

    await client.get('/templates');

    expect(adapter.lastRequest!.headers.containsKey('Authorization'), isFalse);
  });

  test('endpoint publik login tidak mengirim token lama', () async {
    storage.token = 'token-lama';
    client = buildClient((_) => jsonBody({'access_token': 'baru'}, 201));

    await client.post(
      '/auth/login',
      data: {'email': 'a@b.c', 'password': 'rahasia'},
      withAuth: false,
    );

    expect(adapter.lastRequest!.headers.containsKey('Authorization'), isFalse);
    expect(storage.token, 'token-lama');
  });

  test('401 pada request bertoken menghapus token dan memberi sinyal sesi berakhir', () async {
    storage.token = 'kedaluwarsa';
    client = buildClient((_) => jsonBody({'message': 'Unauthorized', 'statusCode': 401}, 401));
    var signals = 0;
    final subscription = client.sessionExpired.listen((_) => signals++);

    await expectLater(
      client.get('/galleries'),
      throwsA(isA<ApiException>().having((e) => e.type, 'type', ApiErrorType.sessionExpired)),
    );
    await Future<void>.delayed(Duration.zero);

    expect(storage.token, isNull);
    expect(signals, 1);
    await subscription.cancel();
  });

  test('401 saat login gagal tidak dianggap sesi berakhir', () async {
    client = buildClient(
      (_) => jsonBody({'message': 'Email atau password salah', 'statusCode': 401}, 401),
    );
    var signals = 0;
    final subscription = client.sessionExpired.listen((_) => signals++);

    await expectLater(
      client.post('/auth/login', data: {}, withAuth: false),
      throwsA(
        isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.unauthorized)
            .having((e) => e.message, 'message', 'Email atau password salah'),
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(signals, 0);
    await subscription.cancel();
  });

  test('error jaringan tanpa response menjadi ApiException network', () async {
    client = buildClient((_) => throw const SocketException('tidak ada jaringan'));

    await expectLater(
      client.get('/package'),
      throwsA(isA<ApiException>().having((e) => e.type, 'type', ApiErrorType.network)),
    );
  });
}
