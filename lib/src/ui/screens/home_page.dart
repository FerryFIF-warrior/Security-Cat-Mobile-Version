import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/controllers/chat_controllers.dart';
import '../../data/models.dart';
import '../widgets/clay_widgets.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final chatCount = ref.watch(chatSessionsProvider).value?.length ?? 0;
    final profile = state.profile;
    final c = Clay.of(context);
    final now = DateTime.now();
    final earned = state.badges.where((b) => b.earned).take(3).toList();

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
                  Text(profile.name, style: AppText.head(24, c.ink)),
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
        ClayCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('PLAYER STATUS', style: AppText.label(10, c.muted))),
                  ClayChip(profile.rank),
                ],
              ),
              const SizedBox(height: S.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('Level ', style: AppText.label(11, c.muted)),
                  Text(profile.level.toString().padLeft(2, '0'), style: AppText.display(18, c.ink)),
                  const Spacer(),
                  Text('${profile.totalXp} XP', style: AppText.label(11, c.muted)),
                ],
              ),
              const SizedBox(height: S.sm),
              SegmentedBar(value: profile.xpInLevel / profile.xpForNext, color: Clay.accent3),
              const SizedBox(height: S.xs),
              Row(
                children: [
                  Text(
                    '${profile.xpInLevel.toString().padLeft(4, '0')}/${profile.xpForNext.toString().padLeft(4, '0')}',
                    style: AppText.label(12, c.ink),
                  ),
                  const Spacer(),
                  Text('KE LEVEL ${(profile.level + 1).toString().padLeft(2, '0')}', style: AppText.label(9, c.muted)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: S.md),
        ClayCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PROGRESS', style: AppText.label(10, c.muted)),
              const SizedBox(height: S.md),
              ProgressLine(
                label: 'Materi selesai',
                valueText: '${state.modulesDone}/${state.modules.length}',
                value: state.modulesDone / state.modules.length,
              ),
              const SizedBox(height: S.md),
              ProgressLine(
                label: 'Simulasi selesai',
                valueText: '${state.simsDone}/${state.sims.length}',
                value: state.simsDone / state.sims.length,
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
        const SectionHead('Aktivitas terakhir'),
        const SizedBox(height: S.xs),
        if (state.activities.isEmpty)
          const EmptyState(body: 'Belum ada aktivitas. Mulai dari aksi cepat di atas.')
        else
          ClayCard(
            padding: const EdgeInsets.symmetric(vertical: S.xs),
            child: Column(
              children: [
                for (var i = 0; i < state.activities.take(3).length; i++) ...[
                  if (i > 0) Divider(height: 1, color: c.line.withValues(alpha: .5)),
                  _FeedRow(item: state.activities[i]),
                ],
              ],
            ),
          ),
        const SizedBox(height: S.lg),
        SectionHead('Badge terbaru', trailing: '${state.badgeCount} EARNED'),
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
      ],
    );
  }
}

class _FeedRow extends StatelessWidget {
  final ActivityItem item;
  const _FeedRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final icon = switch (item.kind) {
      ActivityKind.simulation => PixelSprites.simulasi,
      ActivityKind.material => PixelSprites.materi,
      ActivityKind.chat => PixelSprites.ai,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: S.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelIcon(icon, size: 20, color: c.muted),
          const SizedBox(width: S.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.text, style: AppText.body(13, c.ink)),
                const SizedBox(height: 2),
                Text(relativeTime(item.time), style: AppText.label(9, c.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
