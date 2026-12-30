import '../../core/api/api_client.dart';
import '../models.dart';

/// `GET /badges` (PRD-02B): hanya badge web `beginner` dan `suhu`.
class BadgeRepository {
  BadgeRepository(this._api);

  final ApiClient _api;

  Future<List<BadgeItem>> list() async {
    final json = await _api.getJson('/badges');
    return [
      for (final b in (json['badges'] as List? ?? const []))
        if (b is Map) BadgeItem.fromJson(Map<String, dynamic>.from(b)),
    ];
  }
}
