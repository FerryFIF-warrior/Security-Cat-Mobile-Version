import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/core/api/api_client.dart';
import 'package:security_cat_mobile/src/data/repositories/simulation_repository.dart';

import 'support/fake_adapter.dart';

SimulationRepository _repo(FakeAdapter adapter) => SimulationRepository(
  ApiClient(
    baseUrl: 'http://test/api/mobile/v1',
    readToken: () async => 'tok',
    dio: Dio()..httpClientAdapter = adapter,
  ),
);

void main() {
  test('key UI authattack dipetakan ke auth sebelum request', () {
    expect(SimulationRepository.canonicalKey('authattack'), 'auth');
    expect(SimulationRepository.canonicalKey('phishing'), 'phishing');
    expect(SimulationRepository.canonicalKey('bruteforce'), 'bruteforce');
    expect(SimulationRepository.canonicalKey('sqli'), 'sqli');
  });

  test('finish mengirim jawaban, bukan skor', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'attempt_id': 'mob-1',
        'simulation_key': 'auth',
        'result': 'correct',
        'correct': true,
        'score': 80,
        'max_score': 80,
        'duration_seconds': 12,
      }, 200),
    );

    final saved = await _repo(adapter).finish(
      key: 'authattack',
      attemptId: 'mob-1',
      answers: {'steps_completed': 5},
      durationSeconds: 12,
    );

    final call = adapter.calls.single;
    expect(call.path, '/simulations/auth/finish');
    expect(call.data, {
      'attempt_id': 'mob-1',
      'answers': {'steps_completed': 5},
      'duration_seconds': 12,
    });
    expect(call.data, isNot(contains('score')));
    expect(saved.simulationKey, 'auth');
    expect(saved.score, 80);
    expect(saved.correct, isTrue);
  });

  test('finish tanpa durasi tidak mengirim duration_seconds', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'simulation_key': 'sqli',
        'result': 'correct',
        'correct': true,
        'score': 100,
        'max_score': 100,
      }, 200),
    );

    await _repo(adapter).finish(
      key: 'sqli',
      attemptId: 'mob-2',
      answers: {'compared': true},
    );

    expect(
      (adapter.calls.single.data as Map).containsKey('duration_seconds'),
      isFalse,
    );
  });

  test('progress memetakan mobile dan mengabaikan web', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'mobile': {
          'phishing': {
            'attempts': 2,
            'best_score': 90,
            'max_score': 90,
            'last_result': 'incorrect',
            'last_played_at': '2026-12-07T05:15:14+00:00',
          },
          'auth': {
            'attempts': 0,
            'best_score': 0,
            'max_score': 80,
            'last_result': null,
            'last_played_at': null,
          },
        },
        'web': {
          'phishing': {'completed_floor_count': 5},
        },
      }, 200),
    );

    final progress = await _repo(adapter).progress();

    expect(adapter.calls.single.path, '/simulations/progress');
    expect(progress.keys, ['phishing', 'auth']);
    expect(progress['phishing']!.attempts, 2);
    expect(progress['phishing']!.percent, 100);
    expect(progress['auth']!.percent, 0);
  });

  test('progress tanpa mobile mengembalikan map kosong', () async {
    final adapter = FakeAdapter((_) => jsonBody({'web': <String, dynamic>{}}, 200));

    expect(await _repo(adapter).progress(), isEmpty);
  });

  test('percent tidak membagi nol saat max_score belum diketahui', () {
    const progress = SimulationProgress();

    expect(progress.percent, 0);
  });
}
