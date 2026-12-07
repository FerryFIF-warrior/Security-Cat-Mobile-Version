import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../widgets/clay_widgets.dart';

class AiTutorPage extends ConsumerWidget {
  const AiTutorPage({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String title,
  ) async {
    final ok = await showClayDialog(
      context,
      eyebrow: 'D-02 · HAPUS SESI',
      title: 'Hapus sesi ini?',
      body: 'Tindakan tidak bisa dibatalkan. Sesi "$title" akan hilang dari riwayat.',
      confirmLabel: 'HAPUS',
    );
    if (ok) ref.read(appStateProvider.notifier).deleteSession(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final c = Clay.of(context);
    final sessions = state.sessions;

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
          onPressed: () {
            final session = ref.read(appStateProvider.notifier).newSession();
            context.push('/ai/session/${session.id}');
          },
        ),
        const SizedBox(height: S.lg),
        SectionHead('Riwayat sesi', trailing: '${sessions.length} SESI'),
        const SizedBox(height: S.xs),
        if (sessions.isEmpty)
          EmptyState(
            title: 'No chat yet, Hero!',
            body: 'Tekan New Chat untuk bertanya soal materi yang sedang kamu baca.',
            mascot: Mascots.lookingBack,
          )
        else
          for (final session in sessions)
            Padding(
              padding: const EdgeInsets.only(bottom: S.xs),
              child: GestureDetector(
                onTap: () => context.push('/ai/session/${session.id}'),
                child: ClayCard(
                  padding: const EdgeInsets.fromLTRB(S.sm + 2, S.sm, S.xs, S.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(session.title, style: AppText.label(16, c.ink, spacing: .2)),
                            const SizedBox(height: 2),
                            Text(
                              session.lastMessagePreview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(12.5, c.muted),
                            ),
                            const SizedBox(height: S.xs),
                            Row(
                              children: [
                                Text(
                                  relativeTime(session.updatedAt),
                                  style: AppText.label(9, c.muted),
                                ),
                                const SizedBox(width: S.xs),
                                ClayChip(session.platform),
                                if (session.messages.length > 4) ...[
                                  const SizedBox(width: S.xs),
                                  Text(
                                    '${session.messages.length} PESAN',
                                    style: AppText.label(9, c.muted),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _delete(context, ref, session.id, session.title),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.all(S.xs),
                          child: PixelIcon(PixelSprites.trash, size: 20, color: c.muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        const SizedBox(height: S.sm),
        Text('Chat otomatis dihapus setelah 30 hari.', style: AppText.label(9, c.muted)),
        const SizedBox(height: S.md),
        Text(
          'Jawaban dibatasi 200 kata dan hanya untuk topik keamanan siber. Sesi mobile terpisah dari web.',
          style: AppText.label(9, c.muted),
        ),
      ],
    );
  }
}
