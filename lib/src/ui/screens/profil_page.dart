import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/controllers/auth_controller.dart';
import '../../data/controllers/chat_controllers.dart';
import '../../data/controllers/content_controllers.dart';
import '../../data/models.dart';
import '../../data/models/progression.dart';
import '../../data/repositories/simulation_repository.dart';
import '../../data/seed.dart';
import '../widgets/api_states.dart';
import '../widgets/clay_widgets.dart';

class ProfilPage extends ConsumerWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).value;
    final user = auth is AuthAuthenticated ? auth.user : null;
    final progression = auth is AuthAuthenticated ? auth.progression : null;
    final modulesAsync = ref.watch(modulesProvider(null));
    final simsAsync = ref.watch(simulationProgressProvider);
    final badgesAsync = ref.watch(badgesProvider);
    final chatCount = ref.watch(chatSessionsProvider).value?.length ?? 0;

    final modules = modulesAsync.value?.data ?? const <LearningModule>[];
    final simsProgress =
        simsAsync.value?.data ?? const <String, SimulationProgress>{};
    final badges = badgesAsync.value?.data ?? const <BadgeItem>[];
    final simCatalog = Seed.sims();

    final c = Clay.of(context);
    final modulesDone = modules.where((m) => m.done).length;
    final materiPercent = modules.isEmpty
        ? 0
        : (modulesDone / modules.length * 100).round();
    final simPercents = [
      for (final s in simCatalog)
        simsProgress[SimulationRepository.canonicalKey(s.key)]?.percent ?? 0,
    ];
    final simPercent = simPercents.isEmpty
        ? 0
        : (simPercents.reduce((a, b) => a + b) / simPercents.length).round();
    final earned = badges.where((b) => b.earned).take(3).toList();
    final badgeCount = badges.where((b) => b.earned).length;
    final previewModules = modules.take(2).toList();
    final previewSims = simCatalog.take(2).toList();

    final staleAt = _staleAt([
      auth is AuthAuthenticated && auth.stale ? auth.cachedAt : null,
      modulesAsync.value?.stale == true ? modulesAsync.value!.cachedAt : null,
      simsAsync.value?.stale == true ? simsAsync.value!.cachedAt : null,
      badgesAsync.value?.stale == true ? badgesAsync.value!.cachedAt : null,
    ]);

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
        if (staleAt != null)
          StaleBanner(
            cachedAt: staleAt,
            onRetry: () {
              ref.invalidate(modulesProvider(null));
              ref.invalidate(simulationProgressProvider);
              ref.invalidate(badgesProvider);
              ref.read(authControllerProvider.notifier).refreshProgression();
            },
          ),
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
                    Text(user?.callsign ?? '—', style: AppText.head(20, c.ink)),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? '',
                      style: AppText.body(12, c.muted),
                    ),
                    const SizedBox(height: S.xs),
                    ClayChip(progression?.rank ?? '—'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: S.md),
        _StatusCard(progression: progression),
        const SizedBox(height: S.md),
        Row(
          children: [
            Expanded(child: StatTile(value: '$materiPercent%', label: 'Materi')),
            const SizedBox(width: S.xs),
            Expanded(child: StatTile(value: '$simPercent%', label: 'Simulator')),
            const SizedBox(width: S.xs),
            Expanded(
              child: StatTile(
                value: badgeCount.toString().padLeft(2, '0'),
                label: 'Badge',
              ),
            ),
            const SizedBox(width: S.xs),
            Expanded(
              child: StatTile(
                value: chatCount.toString().padLeft(2, '0'),
                label: 'Chat',
              ),
            ),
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
              note: m.done
                  ? 'Selesai'
                  : (m.readProgress > 0 ? 'Sedang dibaca' : 'Belum dibuka'),
            ),
          ),
        for (final s in previewSims)
          Padding(
            padding: const EdgeInsets.only(bottom: S.sm),
            child: _ProgressRow(
              title: s.title,
              difficulty: s.difficulty,
              percent:
                  simsProgress[SimulationRepository.canonicalKey(s.key)]
                      ?.percent ??
                  0,
              note: _simNote(
                simsProgress[SimulationRepository.canonicalKey(s.key)],
              ),
            ),
          ),
        const SizedBox(height: S.sm),
        SectionHead('Badge terbaru', trailing: '$badgeCount/${badges.length}'),
        const SizedBox(height: S.xs),
        if (earned.isEmpty)
          const EmptyState(
            body: 'Belum ada badge yang diraih. Badge berasal dari progres simulator web.',
          )
        else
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
        const SizedBox(height: S.md),
        Text(
          'Nama, email, dan foto profil hanya bisa diubah dari versi web.',
          style: AppText.label(9, c.muted),
        ),
      ],
    );
  }
}

String _simNote(SimulationProgress? p) {
  if (p == null || p.attempts == 0) return 'Belum dimainkan';
  if (p.percent >= 100) return 'Selesai';
  return 'Best ${p.bestScore}';
}

DateTime? _staleAt(List<DateTime?> values) {
  final present = values.whereType<DateTime>().toList();
  if (present.isEmpty) return null;
  present.sort();
  return present.first;
}

class _StatusCard extends StatelessWidget {
  final Progression? progression;
  const _StatusCard({required this.progression});

  static const _ranks =
      'Agen Pemula › Analis Junior › Detektif Siber › Spesialis Pertahanan › '
      'White-Hat Operative › Elite Defender › Master White-Hat';

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final p = progression;
    final maxLevel = p != null && p.xpNextLevel <= p.xpForLevel;
    final inLevel = p == null ? 0 : (p.xp - p.xpForLevel).clamp(0, 1 << 30);
    final range = maxLevel
        ? 1
        : (p == null ? 1 : (p.xpNextLevel - p.xpForLevel).clamp(1, 1 << 30));

    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('PLAYER STATUS', style: AppText.label(10, c.muted))),
              ClayChip('RANK ${(p?.level ?? 0).toString().padLeft(2, '0')}'),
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
                  Text(
                    (p?.level ?? 0).toString().padLeft(2, '0'),
                    style: AppText.display(18, c.ink),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${p?.xp ?? 0}', style: AppText.label(15, c.ink)),
                  Text('XP TOTAL', style: AppText.label(8, c.muted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: S.xs),
          SegmentedBar(
            value: maxLevel ? 1 : (p?.percentToNext ?? 0) / 100,
            color: Clay.accent3,
          ),
          const SizedBox(height: S.xs),
          Row(
            children: [
              Text(
                maxLevel
                    ? 'MAX'
                    : '${inLevel.toString().padLeft(4, '0')}/${range.toString().padLeft(4, '0')}',
                style: AppText.label(11, c.ink),
              ),
              const Spacer(),
              Text(
                maxLevel
                    ? 'LEVEL MAKSIMUM'
                    : 'KE LEVEL ${((p?.level ?? 0) + 1).toString().padLeft(2, '0')}',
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
            _ranks,
            style: AppText.label(9, c.muted).copyWith(color: c.ink),
          ),
          const SizedBox(height: 2),
          Text(
            'Posisi saat ini: ${p?.rank ?? '—'}',
            style: AppText.label(9, c.signal),
          ),
        ],
      ),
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
