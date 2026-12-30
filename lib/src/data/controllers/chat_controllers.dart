import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/auth_controller.dart';
import '../models.dart';
import '../repositories/chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(apiClientProvider)),
);

/// Daftar sesi chat mobile dari server (PRD-05). Tidak dicache offline
/// (PRD-06 §4); `watch` user aktif memaksa refresh saat akun berganti.
final chatSessionsProvider = FutureProvider<List<ChatSession>>((ref) {
  if (ref.watch(activeUserIdProvider) == null) return Future.value(const []);
  return ref.watch(chatRepositoryProvider).sessions();
});

/// Pesan satu sesi chat dari server (tanpa cache offline).
final chatMessagesProvider = FutureProvider.family<List<ChatMessage>, int>((
  ref,
  sessionId,
) {
  if (ref.watch(activeUserIdProvider) == null) return Future.value(const []);
  return ref.watch(chatRepositoryProvider).messages(sessionId);
});
