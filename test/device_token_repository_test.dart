import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/core/api/api_client.dart';
import 'package:security_cat_mobile/src/data/repositories/device_token_repository.dart';

import 'support/fake_adapter.dart';

DeviceTokenRepository _repo(FakeAdapter adapter) => DeviceTokenRepository(
  ApiClient(
    baseUrl: 'http://test/api/mobile/v1',
    readToken: () async => 'tok',
    dio: Dio()..httpClientAdapter = adapter,
  ),
);

void main() {
  test('register mengirim token dan platform ke /device-token', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'device_token': {'id': 1, 'platform': 'android'},
      }, 201),
    );

    await _repo(adapter).register(token: 'fcm:abc', platform: 'android');

    final call = adapter.calls.single;
    expect(call.path, '/device-token');
    expect(call.data, {'token': 'fcm:abc', 'platform': 'android'});
  });

  test('unregister memanggil DELETE /device-token/{token} ter-encode', () async {
    final adapter = FakeAdapter((_) => jsonBody({'revoked': true}, 200));

    await _repo(adapter).unregister('fcm:abc');

    expect(adapter.calls.single.method, 'DELETE');
    expect(adapter.calls.single.path, '/device-token/fcm%3Aabc');
  });
}
