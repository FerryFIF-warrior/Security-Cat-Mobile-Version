import '../../core/api/api_client.dart';

/// Hasil `POST /simulations/{key}/finish` (PRD-02C).
class SimulationAttemptResult {
  final String simulationKey;
  final String result;
  final bool correct;
  final int score;
  final int maxScore;
  final int? durationSeconds;

  const SimulationAttemptResult({
    required this.simulationKey,
    required this.result,
    required this.correct,
    required this.score,
    required this.maxScore,
    this.durationSeconds,
  });

  factory SimulationAttemptResult.fromJson(Map<String, dynamic> json) =>
      SimulationAttemptResult(
        simulationKey: '${json['simulation_key'] ?? ''}',
        result: '${json['result'] ?? 'incorrect'}',
        correct: json['correct'] as bool? ?? false,
        score: (json['score'] as num?)?.toInt() ?? 0,
        maxScore: (json['max_score'] as num?)?.toInt() ?? 0,
        durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
      );
}

/// Satu entri `mobile` dari `GET /simulations/progress`.
class SimulationProgress {
  final int attempts;
  final int bestScore;
  final int maxScore;
  final String? lastResult;

  const SimulationProgress({
    this.attempts = 0,
    this.bestScore = 0,
    this.maxScore = 0,
    this.lastResult,
  });

  factory SimulationProgress.fromJson(Map<String, dynamic> json) =>
      SimulationProgress(
        attempts: (json['attempts'] as num?)?.toInt() ?? 0,
        bestScore: (json['best_score'] as num?)?.toInt() ?? 0,
        maxScore: (json['max_score'] as num?)?.toInt() ?? 0,
        lastResult: json['last_result'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'attempts': attempts,
    'best_score': bestScore,
    'max_score': maxScore,
    'last_result': lastResult,
  };

  /// Server tidak menyimpan persentase; progres mobile ditampilkan sebagai
  /// rasio skor terbaik, bukan penyelesaian floor web.
  int get percent =>
      maxScore <= 0 ? 0 : ((bestScore / maxScore) * 100).round().clamp(0, 100);
}

/// Kontrak simulator mobile (PRD-02C).
class SimulationRepository {
  SimulationRepository(this._api);

  final ApiClient _api;

  /// UI masih memakai key lama `authattack`; backend hanya menerima `auth`.
  static String canonicalKey(String key) => key == 'authattack' ? 'auth' : key;

  Future<SimulationAttemptResult> finish({
    required String key,
    required String attemptId,
    required Map<String, dynamic> answers,
    int? durationSeconds,
  }) async {
    final json = await _api.postJson(
      '/simulations/${canonicalKey(key)}/finish',
      {
        'attempt_id': attemptId,
        'answers': answers,
        'duration_seconds': ?durationSeconds,
      },
    );
    return SimulationAttemptResult.fromJson(json);
  }

  /// Key hasil sudah kanonik (`auth`), bukan key UI.
  Future<Map<String, SimulationProgress>> progress() async {
    final json = await _api.getJson('/simulations/progress');
    final mobile = json['mobile'];

    if (mobile is! Map) return const {};

    final result = <String, SimulationProgress>{};

    for (final entry in mobile.entries) {
      final value = entry.value;
      if (value is! Map) continue;
      result['${entry.key}'] = SimulationProgress.fromJson(
        Map<String, dynamic>.from(value),
      );
    }

    return result;
  }
}
