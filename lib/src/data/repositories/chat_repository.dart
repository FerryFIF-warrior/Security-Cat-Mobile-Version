import '../../core/api/api_client.dart';
import '../models.dart';

/// Kontrak `/api/mobile/v1/chat/*` (PRD-02D + PRD-05).
class ChatRepository {
  ChatRepository(this._api);

  final ApiClient _api;

  Future<List<ChatSession>> sessions() async {
    final json = await _api.getJson('/chat/sessions');
    return [
      for (final s in (json['sessions'] as List? ?? const []))
        if (s is Map) ChatSession.fromJson(Map<String, dynamic>.from(s)),
    ];
  }

  Future<ChatSession> createSession() async {
    final json = await _api.postJson('/chat/sessions');
    return ChatSession.fromJson(
      Map<String, dynamic>.from(json['session'] as Map? ?? const {}),
    );
  }

  Future<List<ChatMessage>> messages(int sessionId) async {
    final json = await _api.getJson('/chat/sessions/$sessionId/messages');
    return [
      for (final m in (json['messages'] as List? ?? const []))
        if (m is Map) ChatMessage.fromJson(Map<String, dynamic>.from(m)),
    ];
  }

  Future<ChatTurn> send(int sessionId, String question) async => ChatTurn.fromJson(
    await _api.postJson('/chat/sessions/$sessionId/messages', {
      'question': question,
    }),
  );

  Future<ChatMessage> feedback(int messageId, int value) async {
    final json = await _api.patchJson('/chat/messages/$messageId/feedback', {
      'feedback': value,
    });
    return ChatMessage.fromJson(
      Map<String, dynamic>.from(json['message'] as Map? ?? const {}),
    );
  }

  Future<void> deleteSession(int sessionId) async {
    await _api.deleteJson('/chat/sessions/$sessionId');
  }
}
