import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/core/api/api_exception.dart';
import 'package:security_cat_mobile/src/core/theme/clay.dart';
import 'package:security_cat_mobile/src/data/controllers/auth_controller.dart';
import 'package:security_cat_mobile/src/data/controllers/chat_controllers.dart';
import 'package:security_cat_mobile/src/data/models.dart';
import 'package:security_cat_mobile/src/data/repositories/chat_repository.dart';
import 'package:security_cat_mobile/src/ui/screens/chat_room_page.dart';

class FakeChatRepository implements ChatRepository {
  final List<ChatSession> sessionList = [
    ChatSession(
      id: 7,
      title: 'Tanya phishing',
      messagesCount: 2,
      updatedAt: DateTime(2026, 12, 7, 6, 30),
    ),
  ];
  final List<ChatMessage> messageList = [];
  ApiException? sendFailure;
  ApiException? feedbackFailure;
  final List<String> sentQuestions = [];
  final List<(int, int)> feedbackCalls = [];
  int _nextId = 100;

  @override
  Future<List<ChatSession>> sessions() async => List.of(sessionList);

  @override
  Future<ChatSession> createSession() async => sessionList.first;

  @override
  Future<List<ChatMessage>> messages(int sessionId) async =>
      List.of(messageList);

  @override
  Future<ChatTurn> send(int sessionId, String question) async {
    sentQuestions.add(question);
    if (sendFailure != null) throw sendFailure!;
    final now = DateTime(2026, 12, 7, 7);
    final user = ChatMessage(
      id: _nextId++,
      role: 'user',
      text: question,
      time: now,
    );
    final assistant = ChatMessage(
      id: _nextId++,
      role: 'assistant',
      text: 'Jawaban server untuk: $question',
      time: now,
    );
    messageList.addAll([user, assistant]);
    return ChatTurn(
      status: 'ok',
      session: ChatSession(
        id: sessionId,
        title: question,
        messagesCount: messageList.length,
        updatedAt: now,
      ),
      userMessage: user,
      assistantMessage: assistant,
    );
  }

  @override
  Future<ChatMessage> feedback(int messageId, int value) async {
    feedbackCalls.add((messageId, value));
    if (feedbackFailure != null) throw feedbackFailure!;
    final i = messageList.indexWhere((m) => m.id == messageId);
    if (i >= 0) messageList[i] = messageList[i].withFeedback(value);
    return ChatMessage(
      id: messageId,
      role: 'assistant',
      text: i >= 0 ? messageList[i].text : '',
      time: DateTime(2026, 12, 7),
      feedback: value,
    );
  }

  @override
  Future<void> deleteSession(int sessionId) async {}
}

/// Session 99 sudah tidak ada di server: list kosong, messages → 404.
class _MissingSessionRepo extends FakeChatRepository {
  @override
  Future<List<ChatSession>> sessions() async => const [];

  @override
  Future<List<ChatMessage>> messages(int sessionId) async => throw const ApiException(
    'No query results for model.',
    statusCode: 404,
  );
}

Widget _app(FakeChatRepository repo, {String sessionId = '7'}) => ProviderScope(
  overrides: [
    chatRepositoryProvider.overrideWithValue(repo),
    // Chat hanya tersedia untuk user yang login (PRD-06).
    activeUserIdProvider.overrideWithValue(1),
  ],
  child: MaterialApp(
    theme: buildClayTheme(Brightness.light),
    home: ChatRoomPage(sessionId: sessionId),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Finder _sendButton() => find.text('>');

Color? _feedbackColor(WidgetTester tester, String glyph) {
  final box = tester.widget<Container>(
    find
        .ancestor(of: find.text(glyph), matching: find.byType(Container))
        .first,
  );
  return (box.decoration as BoxDecoration?)?.color;
}

void main() {
  testWidgets('memuat pesan tersimpan dan menampilkan jawaban assistant', (
    tester,
  ) async {
    final repo = FakeChatRepository()
      ..messageList.addAll([
        ChatMessage(
          id: 1,
          role: 'user',
          text: 'Apa itu phishing?',
          time: DateTime(2026, 12, 7, 6, 30),
        ),
        ChatMessage(
          id: 2,
          role: 'assistant',
          text: 'Penipuan lewat pesan palsu.',
          time: DateTime(2026, 12, 7, 6, 31),
        ),
      ]);

    await tester.pumpWidget(_app(repo));
    await _settle(tester);

    expect(find.text('Tanya phishing'), findsOneWidget);
    expect(find.text('Apa itu phishing?'), findsOneWidget);
    expect(find.text('Penipuan lewat pesan palsu.'), findsOneWidget);
    expect(find.text('2 PESAN'), findsOneWidget);
  });

  testWidgets('kirim memanggil repo.send dengan teks trim dan mengosongkan input', (
    tester,
  ) async {
    final repo = FakeChatRepository();

    await tester.pumpWidget(_app(repo));
    await _settle(tester);

    await tester.enterText(
      find.byType(TextField),
      '  Kenapa prepared statement aman?  ',
    );
    await tester.pump();
    await tester.tap(_sendButton());
    await _settle(tester);

    expect(repo.sentQuestions, ['Kenapa prepared statement aman?']);
    expect(find.text('Kenapa prepared statement aman?'), findsOneWidget);
    expect(
      find.text('Jawaban server untuk: Kenapa prepared statement aman?'),
      findsOneWidget,
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
    expect(find.text('0/200'), findsOneWidget);
  });

  testWidgets('lebih dari 200 kata tidak mengirim dan counter melewati batas', (
    tester,
  ) async {
    final repo = FakeChatRepository();
    final longText = List.filled(201, 'kata').join(' ');

    await tester.pumpWidget(_app(repo));
    await _settle(tester);

    await tester.enterText(find.byType(TextField), longText);
    await tester.pump();

    expect(find.text('201/200'), findsOneWidget);
    await tester.tap(_sendButton(), warnIfMissed: false);
    await _settle(tester);

    expect(repo.sentQuestions, isEmpty);
    expect(find.text('201/200'), findsOneWidget);
  });

  testWidgets('gagal offline menampilkan fallback lokal berlabel OFFLINE', (
    tester,
  ) async {
    final repo = FakeChatRepository()
      ..sendFailure = const ApiException(
        'Server tidak bisa dihubungi. Coba lagi.',
        offline: true,
      );

    await tester.pumpWidget(_app(repo));
    await _settle(tester);

    await tester.enterText(find.byType(TextField), 'Apa itu phishing?');
    await tester.pump();
    await tester.tap(_sendButton());
    await _settle(tester);

    expect(repo.sentQuestions, ['Apa itu phishing?']);
    expect(find.text('OFFLINE'), findsOneWidget);
    expect(find.textContaining('mode offline'), findsOneWidget);
    expect(find.text('Apa itu phishing?'), findsOneWidget);
    // Pesan lokal tidak boleh punya tombol feedback.
    expect(find.text('▲'), findsNothing);
  });

  testWidgets('error 404 menampilkan state sesi sudah dihapus', (tester) async {
    final repo = _MissingSessionRepo();

    await tester.pumpWidget(_app(repo, sessionId: '99'));
    await _settle(tester);

    expect(find.textContaining('sudah dihapus'), findsOneWidget);
    expect(find.text('KE AI TUTOR'), findsOneWidget);
  });

  testWidgets('feedback like toggle dan revert saat gagal', (tester) async {
    final repo = FakeChatRepository()
      ..messageList.add(
        ChatMessage(
          id: 2,
          role: 'assistant',
          text: 'Penipuan lewat pesan palsu.',
          time: DateTime(2026, 12, 7, 6, 31),
        ),
      );

    await tester.pumpWidget(_app(repo));
    await _settle(tester);

    await tester.tap(find.text('▲'));
    await _settle(tester);
    expect(repo.feedbackCalls, [(2, 1)]);
    expect(_feedbackColor(tester, '▲'), Clay.accent3);

    await tester.tap(find.text('▲'));
    await _settle(tester);
    expect(repo.feedbackCalls, [(2, 1), (2, 0)]);
    expect(_feedbackColor(tester, '▲'), isNot(Clay.accent3));

    repo.feedbackFailure = const ApiException('Gagal menyimpan.');
    await tester.tap(find.text('▲'));
    await _settle(tester);
    expect(repo.feedbackCalls, [(2, 1), (2, 0), (2, 1)]);
    expect(_feedbackColor(tester, '▲'), isNot(Clay.accent3));
    expect(find.textContaining('Gagal menyimpan'), findsOneWidget);
  });
}
