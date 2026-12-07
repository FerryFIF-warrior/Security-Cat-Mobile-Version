import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/core/api/api_client.dart';
import 'package:security_cat_mobile/src/core/api/api_exception.dart';
import 'package:security_cat_mobile/src/data/models.dart';
import 'package:security_cat_mobile/src/data/repositories/module_repository.dart';

import 'support/fake_adapter.dart';

ModuleRepository _repo(FakeAdapter adapter, {String? token}) => ModuleRepository(
  ApiClient(
    baseUrl: 'http://test/api/mobile/v1',
    readToken: () async => token,
    dio: Dio()..httpClientAdapter = adapter,
  ),
);

void main() {
  test('detail memetakan blok sections ke ModuleSection', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'id': 3,
        'title': 'SQL Injection',
        'summary': 'Input tidak dipercaya.',
        'attack_type': 'sqli',
        'difficulty': 'advanced',
        'sort_order': 3,
        'read_progress': 42,
        'completed': true,
        'content': 'Teks panjang.',
        'sections': [
          {
            'key': 'intro',
            'heading': null,
            'paragraphs': ['Paragraf satu.', 'Paragraf dua.'],
            'code': null,
            'steps': <Map<String, dynamic>>[],
          },
          {
            'key': 'howItWorks',
            'heading': 'Cara kerja',
            'paragraphs': <String>[],
            'code': null,
            'steps': [
              {'title': 'Input masuk', 'body': 'Query disusun.'},
            ],
          },
        ],
      }, 200),
    );

    final module = await _repo(adapter).detail(3);

    expect(module.id, '3');
    expect(module.number, 3);
    expect(module.title, 'SQL Injection');
    expect(module.difficulty, Difficulty.advanced);
    expect(module.minutes, isNull);
    expect(module.readProgress, 42);
    expect(module.markedDone, isTrue);
    expect(module.sections, hasLength(2));
    expect(module.sections.first.heading, isNull);
    expect(module.sections.first.paragraphs, ['Paragraf satu.', 'Paragraf dua.']);
    expect(module.sections.first.code, isNull);
    expect(module.sections.last.steps.single.title, 'Input masuk');
    expect(module.sections.last.steps.single.body, 'Query disusun.');
  });

  test('field yang hilang tidak melempar exception', () async {
    final adapter = FakeAdapter((_) => jsonBody({'id': 9}, 200));

    final module = await _repo(adapter).detail(9);

    expect(module.id, '9');
    expect(module.title, 'Materi');
    expect(module.summary, '');
    expect(module.sections, isEmpty);
    expect(module.readProgress, 0);
    expect(module.markedDone, isFalse);
  });

  test('difficulty tidak dikenal jatuh ke beginner', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'id': 1,
        'difficulty': 'expert',
      }, 200),
    );

    expect((await _repo(adapter).detail(1)).difficulty, Difficulty.beginner);
  });

  test('list mengirim difficulty sebagai query parameter', () async {
    final adapter = FakeAdapter((_) => jsonBody([], 200));

    await _repo(adapter).list(difficulty: Difficulty.intermediate);

    expect(adapter.calls.single.path, '/modules');
    expect(adapter.calls.single.queryParameters, {'difficulty': 'intermediate'});
  });

  test('list tanpa filter tidak mengirim query', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody([
        {'id': 1, 'title': 'Phishing', 'sort_order': 1},
        {'id': 2, 'title': 'MFA', 'sort_order': 2},
      ], 200),
    );

    final modules = await _repo(adapter).list();

    expect(adapter.calls.single.queryParameters, isEmpty);
    expect(modules.map((m) => m.id), ['1', '2']);
  });

  test('saveProgress mengirim angka dan membaca respons', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'module_id': 3,
        'read_progress': 55,
        'completed': false,
        'completed_at': null,
      }, 200),
    );

    final read = await _repo(adapter).saveProgress(3, 55);

    expect(adapter.calls.single.path, '/modules/3/progress');
    expect(adapter.calls.single.data, {'progress': 55});
    expect(read.progress, 55);
    expect(read.completed, isFalse);
  });

  test('complete menandai selesai', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'module_id': 3,
        'read_progress': 100,
        'completed': true,
        'completed_at': '2026-12-07T06:30:00+00:00',
      }, 200),
    );

    final read = await _repo(adapter).complete(3);

    expect(adapter.calls.single.path, '/modules/3/complete');
    expect(read.progress, 100);
    expect(read.completed, isTrue);
  });

  test('401 menjadi sesi berakhir dan menghapus token', () async {
    var cleared = false;
    final adapter = FakeAdapter(
      (_) => jsonBody({'message': 'Unauthenticated.'}, 401),
    );
    final repo = ModuleRepository(
      ApiClient(
        baseUrl: 'http://test/api/mobile/v1',
        readToken: () async => 'tok',
        clearToken: () async => cleared = true,
        dio: Dio()..httpClientAdapter = adapter,
      ),
    );

    await expectLater(
      repo.list(),
      throwsA(
        isA<ApiException>().having((e) => e.sessionExpired, 'sessionExpired', isTrue),
      ),
    );
    expect(cleared, isTrue);
  });

  test('422 menjadi ApiException dengan field error', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'message': 'Data belum valid.',
        'errors': {
          'progress': ['The progress field is required.'],
        },
      }, 422),
    );

    await expectLater(
      _repo(adapter).saveProgress(3, 0),
      throwsA(
        isA<ApiException>().having(
          (e) => e.fieldErrors['progress'],
          'fieldErrors.progress',
          'The progress field is required.',
        ),
      ),
    );
  });
}
