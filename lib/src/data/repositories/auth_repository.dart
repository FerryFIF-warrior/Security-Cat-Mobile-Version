import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../models/auth_result.dart';

/// Kontrak `/api/mobile/v1/auth/*` dan `/me` (PRD-01).
class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    final json = await _api.postJson('/auth/login', {
      'identifier': identifier,
      'password': password,
      'device_name': 'mobile',
    });
    return AuthResult.fromJson(json);
  }

  Future<AuthResult> register({
    required String callsign,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final json = await _api.postJson('/auth/register', {
      'callsign': callsign,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'ethics_pact': true,
      'device_name': 'mobile',
    });
    return AuthResult.fromJson(json);
  }

  Future<MeResult> me() async => MeResult.fromJson(await _api.getJson('/me'));

  /// Logout tetap membersihkan sesi lokal walau server tidak terjangkau.
  Future<void> logout() async {
    try {
      await _api.postJson('/auth/logout');
    } on ApiException {
      // Token sudah tidak berlaku / jaringan mati: abaikan.
    }
  }
}
