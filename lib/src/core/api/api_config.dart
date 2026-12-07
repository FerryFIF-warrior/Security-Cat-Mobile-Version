/// Base URL API mobile. Ubah lewat `--dart-define`, jangan hardcode di repo:
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/mobile/v1`
class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/mobile/v1',
  );
}
