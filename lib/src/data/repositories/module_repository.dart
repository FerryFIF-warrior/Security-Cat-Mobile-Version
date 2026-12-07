import '../../core/api/api_client.dart';
import '../models.dart';

/// Hasil `POST /modules/{id}/progress` dan `/complete` (PRD-02E).
class ModuleReadState {
  final int moduleId;
  final int progress;
  final bool completed;

  const ModuleReadState({
    required this.moduleId,
    required this.progress,
    required this.completed,
  });

  factory ModuleReadState.fromJson(Map<String, dynamic> json) => ModuleReadState(
    moduleId: (json['module_id'] as num?)?.toInt() ?? 0,
    progress: (json['read_progress'] as num?)?.toInt() ?? 0,
    completed: json['completed'] as bool? ?? false,
  );
}

/// Kontrak `/api/mobile/v1/modules*` (PRD-02A + PRD-02E).
class ModuleRepository {
  ModuleRepository(this._api);

  final ApiClient _api;

  Future<List<LearningModule>> list({Difficulty? difficulty}) async {
    final rows = await _api.getList(
      '/modules',
      query: difficulty == null ? null : {'difficulty': difficulty.key},
    );

    return [
      for (final row in rows)
        if (row is Map) _module(Map<String, dynamic>.from(row)),
    ];
  }

  Future<LearningModule> detail(int id) async =>
      _module(await _api.getJson('/modules/$id'));

  Future<ModuleReadState> saveProgress(int id, int progress) async =>
      ModuleReadState.fromJson(
        await _api.postJson('/modules/$id/progress', {'progress': progress}),
      );

  Future<ModuleReadState> complete(int id) async =>
      ModuleReadState.fromJson(await _api.postJson('/modules/$id/complete'));

  /// `sections` API sudah berbentuk blok `{heading, paragraphs, code, steps}`,
  /// jadi dipetakan langsung ke `ModuleSection` tanpa model perantara.
  LearningModule _module(Map<String, dynamic> json) => LearningModule(
    id: '${json['id']}',
    number: (json['sort_order'] as num?)?.toInt() ?? 0,
    title: json['title'] as String? ?? 'Materi',
    summary: json['summary'] as String? ?? '',
    difficulty: DifficultyX.parse(json['difficulty'] as String?),
    // Tabel `learning_modules` tidak punya durasi; jangan mengarang angka.
    minutes: null,
    sections: [
      for (final block in (json['sections'] as List? ?? const []))
        if (block is Map) _section(Map<String, dynamic>.from(block)),
    ],
    readProgress: (json['read_progress'] as num?)?.toInt() ?? 0,
    markedDone: json['completed'] as bool? ?? false,
  );

  ModuleSection _section(Map<String, dynamic> json) => ModuleSection(
    heading: json['heading'] as String?,
    paragraphs: [
      for (final p in (json['paragraphs'] as List? ?? const [])) '$p',
    ],
    code: _code(json['code']),
    steps: [
      for (final step in (json['steps'] as List? ?? const []))
        if (step is Map)
          ModuleStep(
            '${step['title'] ?? ''}',
            '${step['body'] ?? ''}',
          ),
    ],
  );

  /// v1 belum mengirim blok kode; null berarti tidak ada.
  CodeBlock? _code(Object? raw) {
    if (raw is! Map) return null;
    return CodeBlock(
      title: '${raw['title'] ?? 'Kode'}',
      code: '${raw['code'] ?? ''}',
      safe: raw['safe'] == true,
    );
  }
}
