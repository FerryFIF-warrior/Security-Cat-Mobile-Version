import '../../core/api/api_client.dart';

class DeviceTokenRepository {
  DeviceTokenRepository(this._api);

  final ApiClient _api;

  Future<void> register({
    required String token,
    String platform = 'android',
  }) async {
    await _api.postJson('/device-token', {
      'token': token,
      'platform': platform,
    });
  }

  Future<void> unregister(String token) async {
    await _api.deleteJson('/device-token/${Uri.encodeComponent(token)}');
  }
}
