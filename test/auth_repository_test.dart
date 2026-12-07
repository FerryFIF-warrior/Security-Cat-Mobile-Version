import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/core/api/api_client.dart';
import 'package:security_cat_mobile/src/core/api/api_exception.dart';
import 'package:security_cat_mobile/src/data/repositories/auth_repository.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.onFetch);

  final ResponseBody Function(RequestOptions options) onFetch;
  final List<RequestOptions> calls = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    return onFetch(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, int status) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

AuthRepository _repo(
  _FakeAdapter adapter, {
  String? token,
  void Function()? onClear,
}) {
  final dio = Dio()..httpClientAdapter = adapter;
  return AuthRepository(
    ApiClient(
      baseUrl: 'http://test/api/mobile/v1',
      readToken: () async => token,
      clearToken: onClear == null ? null : () async => onClear(),
      dio: dio,
    ),
  );
}

void main() {
  test('login sukses mengembalikan token dan user', () async {
    final adapter = _FakeAdapter(
      (_) => _json({
        'token': 'tok-123',
        'user': {
          'id': 1,
          'callsign': 'NAMA01',
          'email': 'a@b.c',
          'role': 'user',
        },
      }, 200),
    );

    final result = await _repo(adapter)
        .login(identifier: 'a@b.c', password: 'rahasia123');

    expect(result.token, 'tok-123');
    expect(result.user.callsign, 'NAMA01');
    expect(adapter.calls.single.path, '/auth/login');
    expect(adapter.calls.single.data, containsPair('identifier', 'a@b.c'));
    expect(adapter.calls.single.data, containsPair('device_name', 'mobile'));
  });

  test('register mengirim callsign dan ethics_pact', () async {
    final adapter = _FakeAdapter(
      (_) => _json({
        'token': 'tok-456',
        'user': {'id': 2},
      }, 201),
    );

    final result = await _repo(adapter).register(
      callsign: 'NAMA02',
      email: 'b@c.d',
      password: 'rahasia123',
      passwordConfirmation: 'rahasia123',
    );

    expect(result.token, 'tok-456');
    final body = adapter.calls.single.data as Map;
    expect(body['callsign'], 'NAMA02');
    expect(body['ethics_pact'], isTrue);
    expect(body['password_confirmation'], 'rahasia123');
  });

  test('422 menjadi ApiException dengan field error', () async {
    final adapter = _FakeAdapter(
      (_) => _json({
        'message': 'Email atau password salah.',
        'errors': {
          'identifier': ['Email atau password salah.'],
        },
      }, 422),
    );

    await expectLater(
      _repo(adapter).login(identifier: 'x', password: 'rahasia123'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.sessionExpired, 'sessionExpired', isFalse)
            .having(
              (e) => e.fieldErrors['identifier'],
              'fieldErrors[identifier]',
              'Email atau password salah.',
            ),
      ),
    );
  });

  test('401 menghapus token dan menandai sesi berakhir', () async {
    var cleared = false;
    final adapter = _FakeAdapter(
      (_) => _json({'message': 'Unauthenticated.'}, 401),
    );

    await expectLater(
      _repo(adapter, token: 'stale', onClear: () => cleared = true).me(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.sessionExpired,
          'sessionExpired',
          isTrue,
        ),
      ),
    );
    expect(cleared, isTrue);
  });

  test('timeout dan server error menjadi pesan jaringan', () async {
    final adapter = _FakeAdapter((_) => _json({'message': 'boom'}, 500));

    await expectLater(
      _repo(adapter).me(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Server tidak bisa dihubungi. Coba lagi.',
        ),
      ),
    );
  });

  test('header Bearer dipasang dari token tersimpan', () async {
    final adapter = _FakeAdapter(
      (_) => _json({
        'user': {'id': 1},
        'progression': {'level': 1},
      }, 200),
    );

    await _repo(adapter, token: 'tok-abc').me();

    expect(adapter.calls.single.headers['Authorization'], 'Bearer tok-abc');
  });
}
