import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/core/api/api_client.dart';
import 'package:security_cat_mobile/src/core/api/api_exception.dart';
import 'package:security_cat_mobile/src/data/repositories/chat_repository.dart';

import 'support/fake_adapter.dart';

ChatRepository _repo(FakeAdapter adapter) => ChatRepository(
  ApiClient(
    baseUrl: 'http://test/api/mobile/v1',
    readToken: () async => 'tok',
    dio: Dio()..httpClientAdapter = adapter,
  ),
);

void main() {
  test('sessions memetakan envelope sessions dan GET /chat/sessions', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'sessions': [
          {
            'id': 7,
            'title': 'Tanya phishing',
            'messages_count': 4,
            'updated_at': '2026-12-07T06:30:00+00:00',
          },
        ],
      }, 200),
    );

    final sessions = await _repo(adapter).sessions();

    expect(adapter.calls.single.method, 'GET');
    expect(adapter.calls.single.path, '/chat/sessions');
    expect(sessions, hasLength(1));
    expect(sessions.single.id, 7);
    expect(sessions.single.title, 'Tanya phishing');
    expect(sessions.single.messagesCount, 4);
    expect(sessions.single.updatedAt.isUtc, isFalse);
  });

  test('createSession memetakan session dan POST /chat/sessions', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'session': {
          'id': 12,
          'title': 'Sesi Baru',
          'messages_count': 0,
          'updated_at': '2026-12-07T06:30:00+00:00',
        },
      }, 201),
    );

    final session = await _repo(adapter).createSession();

    expect(adapter.calls.single.method, 'POST');
    expect(adapter.calls.single.path, '/chat/sessions');
    expect(session.id, 12);
    expect(session.title, 'Sesi Baru');
    expect(session.messagesCount, 0);
  });

  test('messages memetakan source_refs dan halaman null', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'messages': [
          {
            'id': 1,
            'role': 'user',
            'message': 'Apa itu phishing?',
            'created_at': '2026-12-07T06:30:00+00:00',
            'feedback': 0,
          },
          {
            'id': 2,
            'role': 'assistant',
            'message': 'Penipuan via pesan.',
            'created_at': '2026-12-07T06:31:00+00:00',
            'feedback': 1,
            'source_refs': [
              {'id': 3, 'judul': 'Phishing', 'halaman': 4},
              {'id': 5, 'judul': 'Materi', 'halaman': null},
            ],
          },
        ],
      }, 200),
    );

    final messages = await _repo(adapter).messages(7);

    expect(adapter.calls.single.method, 'GET');
    expect(adapter.calls.single.path, '/chat/sessions/7/messages');
    expect(messages, hasLength(2));
    expect(messages.first.fromUser, isTrue);
    expect(messages.first.text, 'Apa itu phishing?');
    final assistant = messages.last;
    expect(assistant.id, 2);
    expect(assistant.feedback, 1);
    expect(assistant.sources, hasLength(2));
    expect(assistant.sources.first.title, 'Phishing');
    expect(assistant.sources.first.excerpt, '4');
    expect(assistant.sources.first.moduleId, '3');
    expect(assistant.sources.last.title, 'Materi');
    expect(assistant.sources.last.excerpt, '');
    expect(assistant.sources.last.moduleId, '5');
  });

  test('send mem-post question dan memetakan ChatTurn', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'status': 'ok',
        'distance': 0.12,
        'session': {
          'id': 7,
          'title': 'Tanya phishing',
          'messages_count': 2,
          'updated_at': '2026-12-07T06:30:00+00:00',
        },
        'user_message': {
          'id': 10,
          'role': 'user',
          'message': 'Apa itu phishing?',
          'created_at': '2026-12-07T06:30:00+00:00',
        },
        'assistant_message': {
          'id': 11,
          'role': 'assistant',
          'message': 'Penipuan via pesan.',
          'created_at': '2026-12-07T06:31:00+00:00',
        },
      }, 200),
    );

    final turn = await _repo(adapter).send(7, 'Apa itu phishing?');

    expect(adapter.calls.single.method, 'POST');
    expect(adapter.calls.single.path, '/chat/sessions/7/messages');
    expect(adapter.calls.single.data, {'question': 'Apa itu phishing?'});
    expect(turn.status, 'ok');
    expect(turn.distance, 0.12);
    expect(turn.session.id, 7);
    expect(turn.session.messagesCount, 2);
    expect(turn.userMessage.text, 'Apa itu phishing?');
    expect(turn.assistantMessage.text, 'Penipuan via pesan.');
    expect(turn.assistantMessage.fallback, isFalse);
  });

  test('send status error menandai assistantMessage fallback', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'status': 'error',
        'session': {'id': 7, 'title': 'Sesi', 'updated_at': '2026-12-07T06:30:00+00:00'},
        'user_message': {'id': 10, 'role': 'user', 'message': 'Halo'},
        'assistant_message': {'id': 11, 'role': 'assistant', 'message': 'Gagal.'},
      }, 200),
    );

    final turn = await _repo(adapter).send(7, 'Halo');

    expect(turn.status, 'error');
    expect(turn.assistantMessage.fallback, isTrue);
    expect(turn.assistantMessage.status, 'error');
  });

  test('feedback PATCH /chat/messages/{id}/feedback dan memetakan message', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'message': {
          'id': 11,
          'role': 'assistant',
          'message': 'Penipuan via pesan.',
          'created_at': '2026-12-07T06:31:00+00:00',
          'feedback': 1,
        },
      }, 200),
    );

    final message = await _repo(adapter).feedback(11, 1);

    expect(adapter.calls.single.method, 'PATCH');
    expect(adapter.calls.single.path, '/chat/messages/11/feedback');
    expect(adapter.calls.single.data, {'feedback': 1});
    expect(message.id, 11);
    expect(message.feedback, 1);
  });

  test('deleteSession DELETE /chat/sessions/{id}', () async {
    final adapter = FakeAdapter((_) => jsonBody({'deleted': true}, 200));

    await _repo(adapter).deleteSession(7);

    expect(adapter.calls.single.method, 'DELETE');
    expect(adapter.calls.single.path, '/chat/sessions/7');
  });

  test('422 menjadi ApiException dengan fieldErrors', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({
        'message': 'Data belum valid.',
        'errors': {
          'question': ['The question field is required.'],
        },
      }, 422),
    );

    await expectLater(
      _repo(adapter).send(7, ''),
      throwsA(
        isA<ApiException>()
            .having((e) => e.fieldErrors['question'], 'fieldErrors.question',
                'The question field is required.')
            .having((e) => e.sessionExpired, 'sessionExpired', isFalse)
            .having((e) => e.offline, 'offline', isFalse),
      ),
    );
  });

  test('401 menjadi ApiException dengan sessionExpired', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({'message': 'Unauthenticated.'}, 401),
    );

    await expectLater(
      _repo(adapter).sessions(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.sessionExpired,
          'sessionExpired',
          isTrue,
        ),
      ),
    );
  });

  test('500 menjadi ApiException dengan offline', () async {
    final adapter = FakeAdapter(
      (_) => jsonBody({'message': 'Server error'}, 500),
    );

    await expectLater(
      _repo(adapter).sessions(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.offline, 'offline', isTrue)
            .having((e) => e.sessionExpired, 'sessionExpired', isFalse),
      ),
    );
  });
}
