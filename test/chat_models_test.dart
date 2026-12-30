import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/data/models.dart';

void main() {
  test('source ref memetakan id, judul, halaman dari backend', () {
    final ref = SourceRef.fromJson({
      'id': 'doc-2',
      'judul': 'Autentikasi',
      'halaman': 3,
    });

    expect(ref.title, 'Autentikasi');
    expect(ref.excerpt, '3');
    expect(ref.moduleId, 'doc-2');
  });

  test('source ref dengan halaman null punya excerpt kosong', () {
    final ref = SourceRef.fromJson({'id': 'doc-9', 'judul': 'MFA', 'halaman': null});

    expect(ref.excerpt, '');
    expect(ref.moduleId, 'doc-9');
  });

  test('chat message memetakan field server', () {
    final message = ChatMessage.fromJson({
      'id': 12,
      'role': 'assistant',
      'message': 'Jawaban.',
      'source_refs': [
        {'id': 'doc-1', 'judul': 'Phishing', 'halaman': 2},
      ],
      'feedback': -1,
      'created_at': '2026-12-07T06:00:10+00:00',
    }, status: 'ok');

    expect(message.id, 12);
    expect(message.fromUser, isFalse);
    expect(message.text, 'Jawaban.');
    expect(message.sources.single.title, 'Phishing');
    expect(message.feedback, -1);
    expect(message.fallback, isFalse);
    expect(message.status, 'ok');
  });

  test('status error menandai message sebagai fallback', () {
    final message = ChatMessage.fromJson({
      'id': 13,
      'role': 'assistant',
      'message': 'AI sedang tidak tersedia.',
      'source_refs': [],
      'feedback': null,
    }, status: 'error');

    expect(message.fallback, isTrue);
    expect(message.feedback, 0);
  });

  test('withFeedback mempertahankan id dan isi pesan', () {
    final message = ChatMessage(
      id: 7,
      role: 'assistant',
      text: 'Halo',
      time: DateTime(2026, 12, 7),
    );

    final liked = message.withFeedback(1);

    expect(liked.id, 7);
    expect(liked.text, 'Halo');
    expect(liked.feedback, 1);
    expect(message.feedback, 0);
  });

  test('chat session membaca messages_count dan updated_at', () {
    final session = ChatSession.fromJson({
      'id': 15,
      'title': 'Apa itu phishing?',
      'messages_count': 2,
      'updated_at': '2026-12-07T05:55:44+00:00',
    });

    expect(session.id, 15);
    expect(session.title, 'Apa itu phishing?');
    expect(session.messagesCount, 2);
  });

  test('chat turn memetakan dua pesan dan status', () {
    final turn = ChatTurn.fromJson({
      'status': 'unsafe',
      'distance': null,
      'session': {'id': 15, 'title': 'Sesi', 'messages_count': 2},
      'user_message': {
        'id': 21,
        'role': 'user',
        'message': 'Pertanyaan.',
        'source_refs': [],
      },
      'assistant_message': {
        'id': 22,
        'role': 'assistant',
        'message': 'Maaf, hanya topik keamanan siber.',
        'source_refs': [],
      },
    });

    expect(turn.status, 'unsafe');
    expect(turn.userMessage.id, 21);
    expect(turn.userMessage.fromUser, isTrue);
    expect(turn.assistantMessage.id, 22);
    expect(turn.assistantMessage.status, 'unsafe');
    expect(turn.assistantMessage.fallback, isFalse);
  });
}
