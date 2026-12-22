import 'package:flutter_test/flutter_test.dart';
import 'package:photobooth_sleepy/core/network/api_exception.dart';

void main() {
  group('ApiException.fromResponse', () {
    test('pesan validasi array digabung menjadi satu kalimat seperti web', () {
      final error = ApiException.fromResponse(400, {
        'message': [
          'name must be shorter than or equal to 20 characters',
          'password must be longer than or equal to 6 characters',
        ],
        'error': 'Bad Request',
        'statusCode': 400,
      });

      expect(error.type, ApiErrorType.badRequest);
      expect(error.statusCode, 400);
      expect(
        error.message,
        'name must be shorter than or equal to 20 characters. '
        'password must be longer than or equal to 6 characters',
      );
    });

    test('pesan string dari server dipakai apa adanya', () {
      final error = ApiException.fromResponse(409, {
        'message': 'Email sudah terdaftar',
        'error': 'Conflict',
        'statusCode': 409,
      });

      expect(error.type, ApiErrorType.conflict);
      expect(error.message, 'Email sudah terdaftar');
    });

    test('401 pada request bertoken menjadi sesi berakhir', () {
      final error = ApiException.fromResponse(
        401,
        {'message': 'Unauthorized', 'statusCode': 401},
        hadToken: true,
      );

      expect(error.type, ApiErrorType.sessionExpired);
      expect(error.isSessionExpired, isTrue);
      expect(error.message, ApiException.sessionExpiredMessage);
    });

    test('401 tanpa token, misal login gagal, memakai pesan server', () {
      final error = ApiException.fromResponse(401, {
        'message': 'Email atau password salah',
        'statusCode': 401,
      });

      expect(error.type, ApiErrorType.unauthorized);
      expect(error.isSessionExpired, isFalse);
      expect(error.message, 'Email atau password salah');
    });

    test('kode status dipetakan ke tipe error', () {
      expect(ApiException.fromResponse(403, null).type, ApiErrorType.forbidden);
      expect(ApiException.fromResponse(404, null).type, ApiErrorType.notFound);
      expect(ApiException.fromResponse(500, null).type, ApiErrorType.server);
      expect(ApiException.fromResponse(502, null).type, ApiErrorType.server);
      expect(ApiException.fromResponse(418, null).type, ApiErrorType.unknown);
    });

    test('body kosong memakai pesan bawaan bahasa Indonesia', () {
      expect(ApiException.fromResponse(404, null).message, 'Data tidak ditemukan.');
      expect(ApiException.fromResponse(403, '').message, 'Anda tidak memiliki akses ke fitur ini.');
    });

    test('error 500 selalu memakai pesan bawaan, bukan pesan teknis server', () {
      final error = ApiException.fromResponse(500, {
        'message': 'Internal server error',
        'statusCode': 500,
      });

      expect(error.message, 'Terjadi kesalahan pada server. Coba lagi nanti.');
    });
  });

  test('kegagalan jaringan tidak punya status code', () {
    final error = ApiException.network();

    expect(error.type, ApiErrorType.network);
    expect(error.statusCode, isNull);
    expect(error.message, contains('koneksi'));
  });
}
