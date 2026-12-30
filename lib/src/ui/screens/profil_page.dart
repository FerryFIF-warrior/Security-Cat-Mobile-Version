import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/controllers/chat_controllers.dart';
import '../../data/models.dart';
import '../widgets/clay_widgets.dart';

class ProfilPage extends ConsumerWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final profile = state.profile;
    final c = Clay.of(context);
    final materiPercent = (state.modulesDone / state.modules.length * 100).round();
    final simPercent =
        (state.sims.fold<int>(0, (sum, s) => sum + s.progress) / state.sims.length).round();
    final chatCount = ref.watch(chatSessionsProvider).value?.length ?? 0;
    final previewModules = state.modules.take(2).toList();
    final previewSims = state.sims.take(2).toList();
    final earned = state.badges.where((b) => b.earned).take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
      children: [
        ScreenHead(
          chip: 'FR-02 · PROFIL',
          title: 'Profil',
          subtitle: 'Hanya baca — perubahan akun lewat versi web',
          trailing: Mascot(Mascots.proud, width: 52, height: 48),
        ),
        const SizedBox(height: S.md),
        ClayCard(
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.inset,
                  border: Border.all(color: c.line, width: 2),
                  borderRadius: BorderRadius.circular(R.inset),
                ),
                child: const Mascot(Mascots.neutral, width: 52, height: 50),
              ),
              const SizedBox(width: S.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name, style: AppText.head(20, c.ink)),
                    const SizedBox(height: 2),
                    Text(profile.email, style: AppText.body(12, c.muted)),
                    const SizedBox(height: S.xs),
                    ClayChip(profile.rank),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: S.md),
        ClayCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('PLAYER STATUS', style: AppText.label(10, c.muted))),
                  ClayChip('RANK ${profile.rankIndex.toString().padLeft(2, '0')}'),
                ],
              ),
              const SizedBox(height: S.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('LEVEL', style: AppText.label(9, c.muted)),
                      Text(profile.level.toString().padLeft(2, '0'), style: AppText.display(18, c.ink)),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(profile.totalXp.toString(), style: AppText.label(15, c.ink)),
                      Text('XP TOTAL', style: AppText.label(8, c.muted)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: S.xs),
              SegmentedBar(value: profile.xpInLevel / profile.xpForNext, color: Clay.accent3),
              const SizedBox(height: S.xs),
              Row(
                children: [
                  Text(
                    '${profile.xpInLevel.toString().padLeft(4, '0')}/${profile.xpForNext.toString().padLeft(4, '0')}',
                    style: AppText.label(11, c.ink),
                  ),
                  const Spacer(),
                  Text(
                    'KE LEVEL ${(profile.level + 1).toString().padLeft(2, '0')}',
                    style: AppText.label(9, c.muted),
                  ),
                ],
              ),
              const SizedBox(height: S.sm),
              ClayDivider(),
              const SizedBox(height: S.xs),
              Text('JALUR RANK', style: AppText.label(9, c.muted)),
              const SizedBox(height: 4),
              Text(
                'Novice › Apprentice › Adept › Expert › Master',
                style: AppText.label(
                  9,
                  c.muted,
                ).copyWith(color: c.ink),
              ),
              const SizedBox(height: 2),
              Text('Posisi saat ini: ${profile.rank}', style: AppText.label(9, c.signal)),
            ],
          ),
        ),
        const SizedBox(height: S.md),
        Row(
          children: [
            Expanded(child: StatTile(value: '$materiPercent%', label: 'Materi')),
            const SizedBox(width: S.xs),
            Expanded(child: StatTile(value: '$simPercent%', label: 'Simulator')),
            const SizedBox(width: S.xs),
            Expanded(child: StatTile(value: state.badgeCount.toString().padLeft(2, '0'), label: 'Badge')),
            const SizedBox(width: S.xs),
            Expanded(child: StatTile(value: chatCount.toString().padLeft(2, '0'), label: 'Chat')),
          ],
        ),
        const SizedBox(height: S.lg),
        SectionHead(
          'Progres',
          trailingWidget: GestureDetector(
            onTap: () => context.push('/profil/progress'),
            child: Text('LIHAT SEMUA >', style: AppText.label(9, c.signal)),
          ),
        ),
        const SizedBox(height: S.xs),
        for (final m in previewModules)
          Padding(
            padding: const EdgeInsets.only(bottom: S.sm),
            child: _ProgressRow(
              title: m.title,
              difficulty: m.difficulty,
              percent: m.percent,
              note: m.done ? 'Selesai' : (m.readProgress > 0 ? 'Sedang dibaca' : 'Belum dibuka'),
            ),
          ),
        for (final s in previewSims)
          Padding(
            padding: const EdgeInsets.only(bottom: S.sm),
            child: _ProgressRow(
              title: s.title,
              difficulty: s.difficulty,
              percent: s.progress,
              note: s.best != null ? 'Best ${s.best}' : (s.progress > 0 ? 'Sedang dimainkan' : 'Belum dimainkan'),
            ),
          ),
        const SizedBox(height: S.sm),
        SectionHead('Badge terbaru', trailing: '${state.badgeCount}/${state.badges.length}'),
        const SizedBox(height: S.xs),
        Row(
          children: [
            for (var i = 0; i < earned.length; i++) ...[
              if (i > 0) const SizedBox(width: S.xs),
              Expanded(
                child: ClayBadgeTile(
                  badge: earned[i],
                  onTap: () => context.push('/profil/badges'),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: S.sm),
        ClayButton(
          'SEMUA BADGE',
          variant: ClayButtonVariant.ghost,
          block: true,
          onPressed: () => context.push('/profil/badges'),
        ),
        const SizedBox(height: S.lg),
        const SectionHead('Aktivitas terakhir'),
        const SizedBox(height: S.xs),
        ClayCard(
          padding: const EdgeInsets.symmetric(vertical: S.xs),
          child: Column(
            children: [
              for (var i = 0; i < state.activities.take(3).length; i++) ...[
                if (i > 0) Divider(height: 1, color: c.line.withValues(alpha: .5)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: S.sm, horizontal: S.md),
                  child: Row(
                    children: [
                      PixelIcon(
                        switch (state.activities[i].kind) {
                          ActivityKind.simulation => PixelSprites.simulasi,
                          ActivityKind.material => PixelSprites.materi,
                          ActivityKind.chat => PixelSprites.ai,
                        },
                        size: 18,
                        color: c.muted,
                      ),
                      const SizedBox(width: S.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(state.activities[i].text, style: AppText.body(12.5, c.ink)),
                            Text(
                              relativeTime(state.activities[i].time),
                              style: AppText.label(8, c.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: S.md),
        Text('Nama, email, dan foto profil hanya bisa diubah dari versi web.', style: AppText.label(9, c.muted)),
      ],
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final String title;
  final Difficulty difficulty;
  final int percent;
  final String note;
  const _ProgressRow({
    required this.title,
    required this.difficulty,
    required this.percent,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: AppText.label(13, c.ink, spacing: .3))),
            Text('$percent%', style: AppText.label(11, c.ink)),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            DifficultyTag(difficulty),
            const SizedBox(width: S.xs),
            Text(note.toUpperCase(), style: AppText.label(8, c.muted)),
          ],
        ),
        const SizedBox(height: S.xxs),
        SegmentedBar(value: percent / 100, color: Clay.accent3),
      ],
    );
  }
}
