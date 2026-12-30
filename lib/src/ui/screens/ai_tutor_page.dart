import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/clay.dart';
import '../../data/controllers/chat_controllers.dart';
import '../../data/models.dart';
import '../widgets/api_states.dart';
import '../widgets/clay_widgets.dart';

class AiTutorPage extends ConsumerStatefulWidget {
  const AiTutorPage({super.key});

  @override
  ConsumerState<AiTutorPage> createState() => _AiTutorPageState();
}

class _AiTutorPageState extends ConsumerState<AiTutorPage> {
  bool _creating = false;
  final Set<int> _deleting = {};
  String? _error;

  Future<void> _newChat() async {
    if (_creating) return;
    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      final session = await ref.read(chatRepositoryProvider).createSession();
      if (!mounted) return;
      setState(() => _creating = false);
      ref.invalidate(chatSessionsProvider);
      context.push('/ai/session/${session.id}');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _creating = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _creating = false;
        _error = 'Server tidak bisa dihubungi. Coba lagi.';
      });
    }
  }

  Future<void> _delete(ChatSession session) async {
    if (_deleting.contains(session.id)) return;
    final ok = await showClayDialog(
      context,
      eyebrow: 'D-02 · HAPUS SESI',
      title: 'Hapus sesi ini?',
      body:
          'Tindakan tidak bisa dibatalkan. Sesi "${session.title}" akan hilang dari riwayat.',
      confirmLabel: 'HAPUS',
    );
    if (!ok || !mounted) return;
    setState(() {
      _deleting.add(session.id);
      _error = null;
    });
    try {
      await ref.read(chatRepositoryProvider).deleteSession(session.id);
      if (!mounted) return;
      setState(() => _deleting.remove(session.id));
      ref.invalidate(chatSessionsProvider);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _deleting.remove(session.id);
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deleting.remove(session.id);
        _error = 'Server tidak bisa dihubungi. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final sessions = ref.watch(chatSessionsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
      children: [
        ScreenHead(
          chip: 'FR-15 · AI TUTOR',
          title: 'AI Tutor',
          subtitle: 'Tanya materi, jawaban selalu menyertakan sumber',
          trailing: Mascot(Mascots.curious, width: 52, height: 48),
        ),
        const SizedBox(height: S.lg),
        ClayButton(
          'NEW CHAT',
          prefix: '+',
          block: true,
          loading: _creating,
          onPressed: _creating ? null : _newChat,
        ),
        if (_error != null) ...[
          const SizedBox(height: S.xs),
          Text(_error!, style: AppText.label(10, c.dangerText)),
        ],
        const SizedBox(height: S.lg),
        SectionHead(
          'Riwayat sesi',
          trailing: sessions.value == null
              ? null
              : '${sessions.value!.length} SESI',
        ),
        const SizedBox(height: S.xs),
        sessions.when(
          loading: () => const ApiLoading(label: 'Memuat sesi'),
          error: (error, _) => ApiError(
            message: error is ApiException
                ? error.message
                : 'Server tidak bisa dihubungi. Coba lagi.',
            onRetry: () => ref.invalidate(chatSessionsProvider),
          ),
          data: (list) => list.isEmpty
              ? EmptyState(
                  title: 'No chat yet, Hero!',
                  body:
                      'Tekan New Chat untuk bertanya soal materi yang sedang kamu baca.',
                  mascot: Mascots.lookingBack,
                )
              : Column(
                  children: [
                    for (final session in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: S.xs),
                        child: GestureDetector(
                          onTap: () =>
                              context.push('/ai/session/${session.id}'),
                          child: ClayCard(
                            padding: const EdgeInsets.fromLTRB(
                              S.sm + 2,
                              S.sm,
                              S.xs,
                              S.sm,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        session.title,
                                        style: AppText.label(
                                          16,
                                          c.ink,
                                          spacing: .2,
                                        ),
                                      ),
                                      const SizedBox(height: S.xs),
                                      Row(
                                        children: [
                                          Text(
                                            relativeTime(session.updatedAt),
                                            style: AppText.label(9, c.muted),
                                          ),
                                          const SizedBox(width: S.xs),
                                          const ClayChip('mobile'),
                                          const SizedBox(width: S.xs),
                                          Text(
                                            '${session.messagesCount} PESAN',
                                            style: AppText.label(9, c.muted),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _deleting.contains(session.id)
                                      ? null
                                      : () => _delete(session),
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: const EdgeInsets.all(S.xs),
                                    child: _deleting.contains(session.id)
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : PixelIcon(
                                            PixelSprites.trash,
                                            size: 20,
                                            color: c.muted,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: S.sm),
        Text(
          'Chat otomatis dihapus setelah 30 hari.',
          style: AppText.label(9, c.muted),
        ),
        const SizedBox(height: S.md),
        Text(
          'Jawaban dibatasi 200 kata dan hanya untuk topik keamanan siber. Sesi mobile terpisah dari web.',
          style: AppText.label(9, c.muted),
        ),
      ],
    );
  }
}
