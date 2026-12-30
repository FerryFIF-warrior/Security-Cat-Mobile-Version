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

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).value;
    final user = auth is AuthAuthenticated ? auth.user : null;
    final progression = auth is AuthAuthenticated ? auth.progression : null;
    final modulesAsync = ref.watch(modulesProvider(null));
    final simsAsync = ref.watch(simulationProgressProvider);
    final badgesAsync = ref.watch(badgesProvider);
    final chatAsync = ref.watch(chatSessionsProvider);

    final modules = modulesAsync.value?.data ?? const <LearningModule>[];
    final simsProgress =
        simsAsync.value?.data ?? const <String, SimulationProgress>{};
    final badges = badgesAsync.value?.data ?? const <BadgeItem>[];
    final chatCount = chatAsync.value?.length ?? 0;
    final simCatalog = Seed.sims();

    final staleAt = _staleAt([
      auth is AuthAuthenticated && auth.stale ? auth.cachedAt : null,
      modulesAsync.value?.stale == true ? modulesAsync.value!.cachedAt : null,
      simsAsync.value?.stale == true ? simsAsync.value!.cachedAt : null,
      badgesAsync.value?.stale == true ? badgesAsync.value!.cachedAt : null,
    ]);

    final modulesDone = modules.where((m) => m.done).length;
    final simsDone = simCatalog.where((s) {
      final p = simsProgress[SimulationRepository.canonicalKey(s.key)];
      return (p?.percent ?? 0) >= 100;
    }).length;
    final earned = badges.where((b) => b.earned).take(3).toList();
    final badgeCount = badges.where((b) => b.earned).length;

    final c = Clay.of(context);
    final now = DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ClayChip('WELCOME, HERO.'),
                  const SizedBox(height: S.sm),
                  Text(user?.callsign ?? '—', style: AppText.head(24, c.ink)),
                  const SizedBox(height: 2),
                  Text(
                    '${formatDateId(now).toUpperCase()} · ${clock(now)}',
                    style: AppText.label(10, c.muted),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => context.push('/settings'),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(S.xs),
                child: PixelIcon(PixelSprites.gear, size: 24, color: c.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: S.lg),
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
        _StatusCard(progression: progression),
        const SizedBox(height: S.md),
        ClayCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PROGRESS', style: AppText.label(10, c.muted)),
              const SizedBox(height: S.md),
              ProgressLine(
                label: 'Materi selesai',
                valueText: modules.isEmpty
                    ? '—'
                    : '$modulesDone/${modules.length}',
                value: modules.isEmpty ? 0 : modulesDone / modules.length,
              ),
              const SizedBox(height: S.md),
              ProgressLine(
                label: 'Simulasi selesai',
                valueText: '$simsDone/${simCatalog.length}',
                value: simCatalog.isEmpty ? 0 : simsDone / simCatalog.length,
              ),
              const SizedBox(height: S.md),
              ProgressLine(
                label: 'Sesi chat',
                valueText: '$chatCount/30',
                value: chatCount / 30,
              ),
            ],
          ),
        ),
        const SizedBox(height: S.lg),
        ClayButton(
          'MULAI SIMULASI',
          block: true,
          onPressed: () => context.go('/simulasi'),
        ),
        const SizedBox(height: S.sm),
        ClayButton(
          'BACA MATERI',
          variant: ClayButtonVariant.secondary,
          block: true,
          onPressed: () => context.go('/materi'),
        ),
        const SizedBox(height: S.sm),
        ClayButton(
          'TANYA AI',
          variant: ClayButtonVariant.cta,
          block: true,
          onPressed: () => context.go('/ai'),
        ),
        const SizedBox(height: S.xs),
        Text('AI Tutor membalas berdasarkan modul materi, maksimal 200 kata.', style: AppText.label(9, c.muted)),
        const SizedBox(height: S.lg),
        SectionHead('Badge terbaru', trailing: '$badgeCount EARNED'),
        const SizedBox(height: S.xs),
        if (earned.isEmpty)
          EmptyState(
            body: badges.isEmpty
                ? 'Belum ada badge dari server. Coba muat ulang sebentar lagi.'
                : 'Belum ada badge yang diraih. Selesaikan simulator web untuk membukanya.',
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
      ],
    );
  }
}

/// Waktu cache basi paling awal; null bila semua data segar.
DateTime? _staleAt(List<DateTime?> values) {
  final present = values.whereType<DateTime>().toList();
  if (present.isEmpty) return null;
  present.sort();
  return present.first;
}

class _StatusCard extends StatelessWidget {
  final Progression? progression;
  const _StatusCard({required this.progression});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final p = progression;
    final maxLevel = p != null && p.xpNextLevel <= p.xpForLevel;
    final inLevel = p == null ? 0 : (p.xp - p.xpForLevel).clamp(0, 1 << 30);
    final range = p == null
        ? 1
        : (p.xpNextLevel - p.xpForLevel).clamp(1, 1 << 30);

    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('PLAYER STATUS', style: AppText.label(10, c.muted))),
              ClayChip(p?.rank ?? '—'),
            ],
          ),
          const SizedBox(height: S.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('Level ', style: AppText.label(11, c.muted)),
              Text(
                (p?.level ?? 0).toString().padLeft(2, '0'),
                style: AppText.display(18, c.ink),
              ),
              const Spacer(),
              Text('${p?.xp ?? 0} XP', style: AppText.label(11, c.muted)),
            ],
          ),
          const SizedBox(height: S.sm),
          SegmentedBar(
            value: (p?.percentToNext ?? 0) / 100,
            color: Clay.accent3,
          ),
          const SizedBox(height: S.xs),
          Row(
            children: [
              Text(
                '${inLevel.toString().padLeft(4, '0')}/${range.toString().padLeft(4, '0')}',
                style: AppText.label(12, c.ink),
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
        ],
      ),
    );
  }
}
