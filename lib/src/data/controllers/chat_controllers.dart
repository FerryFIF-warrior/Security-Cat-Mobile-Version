import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/auth_controller.dart';
import '../models.dart';
import '../repositories/chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(apiClientProvider)),
);

/// Daftar sesi chat mobile dari server (PRD-05).
final chatSessionsProvider = FutureProvider<List<ChatSession>>(
  (ref) => ref.watch(chatRepositoryProvider).sessions(),
);

/// Pesan satu sesi chat dari server.
final chatMessagesProvider = FutureProvider.family<List<ChatMessage>, int>(
  (ref, sessionId) => ref.watch(chatRepositoryProvider).messages(sessionId),
);
